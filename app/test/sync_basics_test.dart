import 'package:flutter_test/flutter_test.dart';
import 'package:red_familiar/sync/family_cipher.dart';
import 'package:red_familiar/sync/invite.dart';
import 'package:red_familiar/sync/sync_store.dart';

void main() {
  test('un código de invitación se lee igual que se escribió', () {
    final key = FamilyCipher.newKey();
    final code = Invite(
      familyId: 'fam-1',
      familyName: 'Robles Prieto',
      key: key,
      personId: 'p-9',
      urls: ['http://192.168.1.20:47800'],
    ).encode();
    final back = Invite.tryParse('  $code\n')!;
    expect(back.familyName, 'Robles Prieto');
    expect(back.key, key);
    expect(back.personId, 'p-9');
    expect(back.urls, ['http://192.168.1.20:47800']);
    expect(Invite.tryParse('hola'), isNull);
    expect(back.hello, isNull);
    expect(back.isGeneral, isFalse);

    // Con saludo y caducidad (el enlace general), y dentro del enlace del relevo.
    final general = Invite(
      familyId: 'fam-1',
      familyName: 'Robles',
      key: key,
      personId: '',
      urls: const [],
      hello: 'Rosa',
      expiresAt: DateTime.now().subtract(const Duration(minutes: 1)),
    ).encode();
    final g = Invite.tryParse(Invite.qrFor(general, 'https://relevo.example'))!;
    expect(g.hello, 'Rosa');
    expect(g.isGeneral, isTrue);
    expect(g.expired, isTrue);
  });

  test('solo la clave de la familia abre lo cifrado', () async {
    final a = FamilyCipher(FamilyCipher.newKey());
    final sealed = await a.seal([1, 2, 3]);
    expect(await a.open(sealed), [1, 2, 3]);
    final other = FamilyCipher(FamilyCipher.newKey());
    expect(() => other.open(sealed), throwsA(anything));
  });

  test('las direcciones de servidor se completan', () {
    expect(normalizeUrl('192.168.1.20'), 'http://192.168.1.20:47800');
    expect(normalizeUrl('http://pc.local:9000/'), 'http://pc.local:9000');
    // La del relevo se queda como está (antes se le añadía «:47800» y no
    // funcionaba); las guardadas así se arreglan al leerlas.
    const relay = 'https://familia-relevo.example.dev/n/b23ee593f55cc31631c5fbf382a1d6ac';
    expect(normalizeUrl(relay), relay);
    expect(normalizeUrl('$relay/'), relay);
    expect(repairUrl('$relay:47800'), relay);
    expect(repairUrl('http://192.168.1.30:47800'), 'http://192.168.1.30:47800');
  });
}
