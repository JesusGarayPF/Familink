// node --test relevo/prueba
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { codificar, decodificar, TROZO } from '../src/protocolo.js';

const hex = (b) => Buffer.from(b).toString('hex');

test('mismo formato que la app (vector compartido con relay_protocol_test.dart)', () => {
  const t = codificar(7, { m: 'GET', p: '/x' }, new Uint8Array([1, 2, 3]));
  assert.equal(t.length, 1);
  assert.equal(hex(t[0]), '00000007030014' + Buffer.from('{"m":"GET","p":"/x"}').toString('hex') + '010203');
});

test('cuerpo vacío: un solo trozo', () => {
  const [t] = codificar(1, { s: 200 }, new Uint8Array());
  const d = decodificar(t);
  assert.deepEqual([d.id, d.primero, d.ultimo, d.cabecera.s, d.datos.length], [1, true, true, 200, 0]);
});

test('cuerpo grande: se trocea y se recompone', () => {
  const datos = new Uint8Array(TROZO * 2 + 10).map((_, i) => i % 251);
  const trozos = codificar(42, { s: 200 }, datos);
  assert.equal(trozos.length, 3);
  const partes = trozos.map((t) => decodificar(t));
  assert.deepEqual(partes.map((p) => [p.primero, p.ultimo]), [[true, false], [false, false], [false, true]]);
  const junto = Buffer.concat(partes.map((p) => p.datos));
  assert.ok(junto.equals(Buffer.from(datos)));
});
