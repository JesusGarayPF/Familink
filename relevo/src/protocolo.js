// Formato de los mensajes entre el relevo y el PC de la familia.
//
// Cada petición o respuesta viaja en uno o varios mensajes binarios
// (trozos de 256 KiB como mucho):
//   [id: 4 bytes][marcas: 1 byte][si es el primero: largo de la cabecera,
//   2 bytes, y la cabecera en JSON][datos]
// Marcas: 1 = primer trozo (lleva cabecera), 2 = último trozo.
// Cabecera de una petición: {"m": método, "p": ruta}; de una respuesta: {"s": estado}.
// El mismo formato está en app/lib/sync/relay_protocol.dart.

export const TROZO = 256 * 1024;
const enc = new TextEncoder();
const dec = new TextDecoder();

export function codificar(id, cabecera, datos) {
  const cab = enc.encode(JSON.stringify(cabecera));
  const trozos = [];
  let pos = 0;
  do {
    const primero = pos === 0;
    const fin = Math.min(datos.length, pos + TROZO);
    const ultimo = fin === datos.length;
    const extra = primero ? 2 + cab.length : 0;
    const out = new Uint8Array(5 + extra + (fin - pos));
    const v = new DataView(out.buffer);
    v.setUint32(0, id);
    out[4] = (primero ? 1 : 0) | (ultimo ? 2 : 0);
    if (primero) {
      v.setUint16(5, cab.length);
      out.set(cab, 7);
    }
    out.set(datos.subarray(pos, fin), 5 + extra);
    trozos.push(out);
    pos = fin;
  } while (pos < datos.length);
  return trozos;
}

export function decodificar(bytes) {
  const v = new DataView(bytes.buffer, bytes.byteOffset, bytes.byteLength);
  const id = v.getUint32(0);
  const marcas = bytes[4];
  let pos = 5;
  let cabecera = null;
  if (marcas & 1) {
    const n = v.getUint16(5);
    cabecera = JSON.parse(dec.decode(bytes.subarray(7, 7 + n)));
    pos = 7 + n;
  }
  return { id, primero: !!(marcas & 1), ultimo: !!(marcas & 2), cabecera, datos: bytes.subarray(pos) };
}
