// Formato de los mensajes entre el PC y el relevo (relevo/src/protocolo.js).
//
// Cada petición o respuesta viaja en uno o varios mensajes binarios de
// 256 KiB como mucho:
//   [id: 4 bytes][marcas: 1 byte][si es el primero: largo de la cabecera,
//   2 bytes, y la cabecera en JSON][datos]
// Marcas: 1 = primer trozo (lleva cabecera), 2 = último trozo.
import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

const relayChunk = 256 * 1024;

class RelayFrame {
  RelayFrame(this.id, this.first, this.last, this.head, this.data);
  final int id;
  final bool first;
  final bool last;
  final Map<String, dynamic>? head;
  final Uint8List data;
}

List<Uint8List> encodeRelayFrames(int id, Map<String, Object?> head, List<int> body) {
  final h = utf8.encode(jsonEncode(head));
  final out = <Uint8List>[];
  var pos = 0;
  do {
    final first = pos == 0;
    final end = (pos + relayChunk).clamp(0, body.length);
    final last = end == body.length;
    final extra = first ? 2 + h.length : 0;
    final b = Uint8List(5 + extra + (end - pos));
    final v = ByteData.sublistView(b);
    v.setUint32(0, id);
    b[4] = (first ? 1 : 0) | (last ? 2 : 0);
    if (first) {
      v.setUint16(5, h.length);
      b.setRange(7, 7 + h.length, h);
    }
    b.setRange(5 + extra, b.length, body, pos);
    out.add(b);
    pos = end;
  } while (pos < body.length);
  return out;
}

RelayFrame decodeRelayFrame(Uint8List b) {
  final v = ByteData.sublistView(b);
  final id = v.getUint32(0);
  final flags = b[4];
  var pos = 5;
  Map<String, dynamic>? head;
  if (flags & 1 != 0) {
    final n = v.getUint16(5);
    head = jsonDecode(utf8.decode(b.sublist(7, 7 + n))) as Map<String, dynamic>;
    pos = 7 + n;
  }
  return RelayFrame(id, flags & 1 != 0, flags & 2 != 0, head, Uint8List.sublistView(b, pos));
}

/// Contraseña con la que el PC ocupa su hueco en el relevo. Sale de la clave
/// de la familia, así que no hay que guardarla aparte, y el relevo no puede
/// deducir la clave a partir de ella.
String relayToken(List<int> familyKey, String nodeId) =>
    base64Url.encode(Hmac(sha256, familyKey).convert(utf8.encode('relevo:$nodeId')).bytes).replaceAll('=', '');
