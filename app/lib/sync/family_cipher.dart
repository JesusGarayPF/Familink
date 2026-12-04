// Cifrado con la clave de la familia (AES-256-GCM).
//
// Todo lo que viaja entre dispositivos va cifrado con esta clave: cambios,
// fotos y miniaturas. Quien no tiene la clave (un relevo, alguien en la
// misma red) solo ve bytes sin sentido. Tener la clave = ser de la familia.
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

class FamilyCipher {
  FamilyCipher(List<int> key) : _key = SecretKey(key);

  final SecretKey _key;
  static final _algo = AesGcm.with256bits();

  static List<int> newKey() => SecretKeyData.random(length: 32).bytes;

  Future<Uint8List> seal(List<int> plain) async {
    final box = await _algo.encrypt(plain, secretKey: _key);
    return box.concatenation();
  }

  /// Lanza [SecretBoxAuthenticationError] si la clave no es la de la familia
  /// o el contenido se ha manipulado.
  Future<List<int>> open(List<int> sealed) {
    final box = SecretBox.fromConcatenation(sealed, nonceLength: 12, macLength: 16);
    return _algo.decrypt(box, secretKey: _key);
  }
}
