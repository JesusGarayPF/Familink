// Página a la que lleva el enlace (o el QR) de invitación: descarga de la
// app para móvil y para PC, y la invitación lista para copiar. El código va
// detrás de «#», así que nunca llega al relevo: solo lo lee esta página.

export function paginaUnirse(hayDescarga) {
  const descarga = hayDescarga
    ? `<div id="movil">
         <a class="boton" href="/descargar/movil">📱 Descargar para el móvil (Android)</a>
         <p class="nota">Si el móvil pregunta si permites instalar aplicaciones de este origen, di que sí.
         Es la app de tu familia.</p>
       </div>
       <div id="pc">
         <a class="boton" href="/descargar/pc">💻 Descargar para el ordenador (Windows)</a>
         <p class="nota">Abre el archivo descargado. Si Windows avisa de que «protegió el equipo», pulsa
         «Más información» y luego «Ejecutar de todas formas». Si pregunta por el cortafuegos, pulsa «Permitir».
         El ordenador también guardará una copia de las fotos de la familia.</p>
       </div>
       <p class="nota" id="iphone" style="display:none">En iPhone todavía no está: usa un móvil Android o el ordenador.</p>
       <p class="nota"><a href="#" id="otro">¿Lo quieres para tu PC?</a></p>`
    : `<p class="nota">Pide a quien te ha invitado que te pase la app.</p>`;
  return `<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="robots" content="noindex">
<title>Te han invitado a Familink</title>
<style>
  :root { color-scheme: light dark; --acento: #c2410c; --fondo: #fff7ed; --tarjeta: #ffffff; --texto: #1c1917; }
  @media (prefers-color-scheme: dark) { :root { --fondo: #1c1917; --tarjeta: #292524; --texto: #fafaf9; --acento: #fb923c; } }
  * { box-sizing: border-box; }
  body { margin: 0; font-family: system-ui, sans-serif; font-size: 20px; line-height: 1.5;
         background: radial-gradient(circle at 20% 0%, #fed7aa55, transparent 60%), var(--fondo); color: var(--texto); }
  main { max-width: 560px; margin: 0 auto; padding: 32px 20px 48px; }
  .casa { font-size: 72px; text-align: center; animation: latido 2.4s ease-in-out infinite; }
  @keyframes latido { 50% { transform: scale(1.08); } }
  h1 { font-size: 30px; text-align: center; margin: 8px 0 4px; }
  .familia { text-align: center; font-size: 24px; color: var(--acento); font-weight: 700; margin: 0 0 24px; }
  .paso { background: var(--tarjeta); border-radius: 20px; padding: 20px; margin: 16px 0;
          box-shadow: 0 4px 18px #0000001a; }
  .paso h2 { font-size: 22px; margin: 0 0 12px; display: flex; gap: 12px; align-items: center; }
  .num { flex: none; width: 40px; height: 40px; border-radius: 50%; background: var(--acento); color: #fff;
         display: grid; place-items: center; font-size: 22px; }
  .boton { display: block; width: 100%; text-align: center; padding: 18px; border-radius: 16px; border: 0;
           background: var(--acento); color: #fff; font-size: 22px; font-weight: 700; text-decoration: none; cursor: pointer; }
  .boton.secundario { background: transparent; color: var(--acento); border: 3px solid var(--acento); }
  .nota { font-size: 17px; opacity: .8; margin: 12px 0 0; }
  .ok { color: #15803d; font-weight: 700; min-height: 1.5em; text-align: center; }
  .aviso { font-size: 16px; opacity: .7; text-align: center; margin-top: 28px; }
  #pc, #movil { margin-bottom: 16px; }
  .nota a { color: var(--acento); }
</style>
</head>
<body>
<main>
  <div class="casa">🏡</div>
  <h1 id="titulo">Te han invitado a Familink</h1>
  <p class="familia" id="familia"></p>

  <section class="paso">
    <h2><span class="num">1</span> Instala la app</h2>
    ${descarga}
  </section>

  <section class="paso" id="paso2">
    <h2><span class="num">2</span> Copia tu invitación</h2>
    <button class="boton secundario" id="copiar">📋 Copiar mi invitación</button>
    <p class="ok" id="copiado"></p>
  </section>

  <section class="paso" id="caducado" style="display:none">
    <h2>Este enlace ha caducado</h2>
    <p>Los enlaces para toda la familia valen 7 días. Pide uno nuevo a quien te lo pasó.</p>
  </section>

  <section class="paso" id="sincodigo" style="display:none">
    <h2>¿Ya tienes Familink?</h2>
    <p>Ábrela: lo que te han enseñado está allí. Si aún no estás en la familia, pide una invitación.</p>
  </section>

  <section class="paso" id="paso3">
    <h2><span class="num">3</span> Entra</h2>
    <p>Abre <b>Familink</b> y pulsa <b>«Tengo una invitación»</b>: la encontrará sola y solo tendrás que
    pulsar <b>«Entrar»</b>. La primera vez tarda unos minutos en traer las cosas de la familia.</p>
  </section>

  <p class="aviso">Tu invitación es como una llave de la familia: no la compartas con nadie más.</p>
</main>
<script>
  const codigo = decodeURIComponent(location.hash.slice(1));
  const valido = codigo.startsWith('FAMILIA1-');
  const ocultar = (id) => { const e = document.getElementById(id); if (e) e.style.display = 'none'; };
  const mostrar = (id) => { const e = document.getElementById(id); if (e) e.style.display = ''; };
  // Primero la descarga de este dispositivo; la otra, a un toque.
  const ua = navigator.userAgent;
  const esMovil = /Android|iPhone|iPad|iPod|Mobile/i.test(ua);
  if (/iPhone|iPad|iPod/i.test(ua)) mostrar('iphone');
  ocultar(esMovil ? 'pc' : 'movil');
  const otro = document.getElementById('otro');
  if (otro) otro.textContent = esMovil ? '¿Lo quieres para tu PC?' : '¿Lo quieres para tu móvil?';
  if (otro) otro.onclick = (ev) => { ev.preventDefault(); mostrar('pc'); mostrar('movil'); otro.style.display = 'none'; };
  if (!valido) {
    // Enlace compartido desde la app (una foto, un plan): sin invitación.
    ocultar('paso2'); ocultar('paso3');
    document.getElementById('titulo').textContent = 'Familink, la app de la familia';
    document.getElementById('sincodigo').style.display = '';
  }
  try {
    const t = codigo.slice(9);
    const json = JSON.parse(decodeURIComponent(escape(atob(t.replace(/-/g, '+').replace(/_/g, '/')))));
    if (json.n) document.getElementById('familia').textContent = json.n;
    // Invitación a una persona: «¡Hola, Rosa!».
    if (json.h) document.getElementById('titulo').textContent = '¡Hola, ' + json.h + '! Te han invitado a Familink';
    // Invitación a uno mismo, para otro dispositivo.
    else if (json.p && !json.x) document.getElementById('titulo').textContent = 'Entra en Familink en este dispositivo';
    // Enlace general caducado (valen 7 días).
    if (json.x && Date.now() > json.x) {
      ocultar('paso2'); ocultar('paso3');
      document.getElementById('caducado').style.display = '';
    }
  } catch (_) {}
  document.getElementById('copiar').onclick = async () => {
    const aviso = document.getElementById('copiado');
    try {
      await navigator.clipboard.writeText(codigo);
      aviso.textContent = '✅ Copiada. Ahora abre Familink.';
    } catch (_) {
      prompt('Copia este texto:', codigo);
    }
  };
</script>
</body>
</html>`;
}

function escapar(s) {
  return s.replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[c]);
}
