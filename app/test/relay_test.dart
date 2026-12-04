import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:red_familiar/sync/invite.dart';
import 'package:red_familiar/sync/relay_protocol.dart';
import 'package:red_familiar/sync/sync_store.dart';

String _hex(List<int> b) => b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();

void main() {
  test('mismo formato que el relevo (vector compartido con relevo/prueba)', () {
    final f = encodeRelayFrames(7, {'m': 'GET', 'p': '/x'}, [1, 2, 3]);
    expect(f, hasLength(1));
    expect(_hex(f.single), '00000007030014${_hex(utf8.encode('{"m":"GET","p":"/x"}'))}010203');
  });

  test('cuerpo grande: se trocea y se recompone', () {
    final body = Uint8List.fromList(List.generate(relayChunk * 2 + 10, (i) => i % 251));
    final frames = encodeRelayFrames(42, {'s': 200}, body).map(decodeRelayFrame).toList();
    expect(frames.map((f) => [f.first, f.last]), [
      [true, false],
      [false, false],
      [false, true],
    ]);
    expect(frames.first.head, {'s': 200});
    expect(frames.expand((f) => f.data).toList(), body);
  });

  test('cuerpo vacío: un solo trozo', () {
    final f = decodeRelayFrame(encodeRelayFrames(1, {'s': 404}, const []).single);
    expect([f.id, f.first, f.last, f.head?['s'], f.data.length], [1, true, true, 404, 0]);
  });

  test('la contraseña del relevo depende de la clave y del PC', () {
    final key = List.generate(32, (i) => i);
    final a = relayToken(key, 'a' * 32);
    expect(a.length, greaterThanOrEqualTo(32));
    expect(relayToken(key, 'a' * 32), a);
    expect(relayToken(key, 'b' * 32), isNot(a));
    expect(relayToken(List.generate(32, (i) => i + 1), 'a' * 32), isNot(a));
  });

  test('el QR con enlace al relevo se lee igual que el código', () {
    final code = Invite(familyId: 'f1', familyName: 'Los Robles', key: List.filled(32, 7), personId: 'p1', urls: const [])
        .encode();
    final qr = Invite.qrFor(code, 'https://relevo.ejemplo.dev');
    expect(qr, startsWith('https://relevo.ejemplo.dev/unirse#FAMILIA1-'));
    final inv = Invite.tryParse(qr)!;
    expect([inv.familyId, inv.familyName, inv.personId], ['f1', 'Los Robles', 'p1']);
    expect(Invite.qrFor(code, null), code);
  });

  test('reconoce las direcciones que pasan por el relevo', () {
    expect(relayBaseOf('https://relevo.ejemplo.dev/n/${'0' * 32}'), 'https://relevo.ejemplo.dev');
    expect(relayBaseOf('http://192.168.1.20:47800'), isNull);
  });
}
