// Relevo de Familink: un único punto de encuentro en internet para todas las
// familias.
//
// El PC de cada familia abre desde casa una conexión (WebSocket) a
// /n/<id del PC>/conectar. Los móviles que están fuera de casa hacen sus
// peticiones normales a /n/<id del PC>/v1/... y el relevo se las pasa al
// PC por esa conexión. Todo va cifrado con la clave de la familia, que el
// relevo no conoce: solo mueve bytes y no guarda nada.
//
// Cada PC tiene su propio objeto duradero (Nodo). La primera vez que un PC
// se conecta deja la huella de su contraseña; a partir de ahí solo ese PC
// puede ocupar ese hueco.
//
// También sirve la página /unirse, a la que lleva el QR de invitación
// cuando el móvil no tiene la app.
import { DurableObject } from 'cloudflare:workers';
import { codificar, decodificar } from './protocolo.js';
import { paginaUnirse } from './pagina.js';

const MAX_CUERPO = 60 * 1024 * 1024;
const ESPERA_MS = 120_000;
const ID_VALIDO = /^[0-9a-f]{32}$/;

export default {
  async fetch(req, env) {
    const url = new URL(req.url);
    const partes = url.pathname.split('/').filter(Boolean);
    if (partes.length === 0 || partes[0] === 'unirse') {
      return new Response(paginaUnirse(Boolean(env.GITHUB_REPO)), {
        headers: {
          'content-type': 'text/html; charset=utf-8',
          // La página no carga nada de fuera ni envía el código a ningún sitio.
          'content-security-policy': "default-src 'none'; style-src 'unsafe-inline'; script-src 'unsafe-inline'; img-src data:",
          'referrer-policy': 'no-referrer',
        },
      });
    }
    if (partes[0] === 'hola') return new Response('familia-relevo');
    // /descargar (o /descargar/movil): el APK. /descargar/pc: el instalador de Windows.
    if (partes[0] === 'descargar' && env.GITHUB_REPO) {
      return descargar(env.GITHUB_REPO, partes[1] === 'pc' ? '.exe' : '.apk');
    }
    if (partes[0] === 'n' && partes.length >= 3 && ID_VALIDO.test(partes[1])) {
      return env.NODOS.get(env.NODOS.idFromName(partes[1])).fetch(req);
    }
    return new Response('', { status: 404 });
  },
};

export class Nodo extends DurableObject {
  constructor(ctx, env) {
    super(ctx, env);
    this.pendientes = new Map();
    this.siguiente = 0;
    // El PC manda «ping» cada poco; se contesta sin despertar al objeto.
    ctx.setWebSocketAutoResponse(new WebSocketRequestResponsePair('ping', 'pong'));
  }

  async fetch(req) {
    const url = new URL(req.url);
    const partes = url.pathname.split('/').filter(Boolean);
    if (partes[2] === 'conectar') return this.conectar(req);
    if (partes[2] !== 'v1') return new Response('', { status: 404 });
    return this.reenviar(req, '/' + partes.slice(2).join('/') + url.search);
  }

  async conectar(req) {
    if (req.headers.get('Upgrade') !== 'websocket') return new Response('', { status: 426 });
    const clave = req.headers.get('x-familia-token') || '';
    if (clave.length < 32) return new Response('', { status: 403 });
    const huella = await sha256(clave);
    const guardada = await this.ctx.storage.get('huella');
    if (guardada && guardada !== huella) return new Response('', { status: 403 });
    if (!guardada) await this.ctx.storage.put('huella', huella);
    // Una sola conexión por PC: la nueva sustituye a la anterior.
    for (const ws of this.ctx.getWebSockets()) ws.close(1000, 'sustituida');
    this.fallarPendientes(503);
    const par = new WebSocketPair();
    this.ctx.acceptWebSocket(par[1]);
    return new Response(null, { status: 101, webSocket: par[0] });
  }

  async reenviar(req, ruta) {
    const ws = this.ctx.getWebSockets()[0];
    if (!ws) return new Response('El PC de la familia no está conectado', { status: 503 });
    if (Number(req.headers.get('content-length') || 0) > MAX_CUERPO) return new Response('', { status: 413 });
    const cuerpo = new Uint8Array(await req.arrayBuffer());
    if (cuerpo.length > MAX_CUERPO) return new Response('', { status: 413 });

    this.siguiente = (this.siguiente % 0xfffffff0) + 1;
    const id = this.siguiente;
    const respuesta = new Promise((resolve) => {
      const reloj = setTimeout(() => {
        if (this.pendientes.delete(id)) resolve(new Response('', { status: 504 }));
      }, ESPERA_MS);
      this.pendientes.set(id, { resolve, reloj, trozos: [], tam: 0, estado: 502 });
    });
    try {
      for (const t of codificar(id, { m: req.method, p: ruta }, cuerpo)) ws.send(t);
    } catch (_) {
      this.terminar(id, new Response('', { status: 503 }));
    }
    return respuesta;
  }

  webSocketMessage(_ws, msg) {
    if (typeof msg === 'string') return;
    const t = decodificar(new Uint8Array(msg));
    const p = this.pendientes.get(t.id);
    if (!p) return;
    if (t.primero) p.estado = t.cabecera?.s ?? 502;
    p.trozos.push(t.datos.slice());
    p.tam += t.datos.length;
    if (p.tam > MAX_CUERPO) return this.terminar(t.id, new Response('', { status: 502 }));
    if (!t.ultimo) return;
    const cuerpo = new Uint8Array(p.tam);
    let pos = 0;
    for (const c of p.trozos) {
      cuerpo.set(c, pos);
      pos += c.length;
    }
    this.terminar(t.id, new Response(cuerpo, {
      status: p.estado,
      headers: { 'content-type': 'application/octet-stream' },
    }));
  }

  webSocketClose(ws, code) {
    this.fallarPendientes(503);
    try { ws.close(code, 'cerrada'); } catch (_) {}
  }

  webSocketError() {
    this.fallarPendientes(503);
  }

  terminar(id, respuesta) {
    const p = this.pendientes.get(id);
    if (!p) return;
    this.pendientes.delete(id);
    clearTimeout(p.reloj);
    p.resolve(respuesta);
  }

  fallarPendientes(estado) {
    for (const id of [...this.pendientes.keys()]) this.terminar(id, new Response('', { status: estado }));
  }
}

// Lleva al APK (o al instalador de PC) de la versión más reciente publicada
// en GitHub, aunque esté marcada como «pre-release» (el enlace «latest» de
// GitHub se las salta).
async function descargar(repo, tipo) {
  try {
    const r = await fetch(`https://api.github.com/repos/${repo}/releases?per_page=10`, {
      headers: { 'user-agent': 'familink-relevo', accept: 'application/vnd.github+json' },
      cf: { cacheTtl: 600, cacheEverything: true },
    });
    if (r.ok) {
      for (const rel of await r.json()) {
        if (rel.draft) continue;
        const archivo = (rel.assets || []).find((a) => a.name.toLowerCase().endsWith(tipo));
        if (archivo) return Response.redirect(archivo.browser_download_url, 302);
      }
    }
  } catch (_) {}
  return Response.redirect(`https://github.com/${repo}/releases`, 302);
}

async function sha256(texto) {
  const h = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(texto));
  return [...new Uint8Array(h)].map((b) => b.toString(16).padStart(2, '0')).join('');
}
