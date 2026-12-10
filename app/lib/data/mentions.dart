// Menciones con @ en el chat y en los comentarios. El nombre se escribe con
// espacios duros («@María Luisa» sin cortes) para que sea una sola pieza.
import 'package:flutter/painting.dart';

const _nbsp = ' ';

/// Lo que se inserta al elegir a alguien: «@María Luisa ».
String mentionToken(String name) => '@${name.trim().replaceAll(' ', _nbsp)}';

final mentionPattern = RegExp(r"@[\p{L}\p{M} '’.\-]+", unicode: true);

String _norm(String s) => s.replaceAll(_nbsp, ' ').trim().toLowerCase();

/// ¿Menciona el texto a esta persona? Vale el nombre completo, el apodo o
/// solo el nombre de pila («@María»).
bool mentionsName(String text, List<String> names) {
  final wanted = <String>{
    for (final n in names)
      if (n.trim().isNotEmpty) ...[_norm(n), _norm(n).split(' ').first],
  };
  for (final m in mentionPattern.allMatches(text)) {
    final token = _norm(m[0]!.substring(1)).replaceAll(RegExp(r"[.’'\-]+$"), '');
    if (wanted.contains(token)) return true;
  }
  return false;
}

/// El texto con las menciones en negrita.
TextSpan mentionSpans(String text, TextStyle style) {
  final spans = <TextSpan>[];
  var at = 0;
  for (final m in mentionPattern.allMatches(text)) {
    if (m.start > at) spans.add(TextSpan(text: text.substring(at, m.start)));
    spans.add(TextSpan(text: m[0], style: const TextStyle(fontWeight: FontWeight.w700)));
    at = m.end;
  }
  if (at < text.length) spans.add(TextSpan(text: text.substring(at)));
  return TextSpan(style: style, children: spans);
}

/// La palabra que se está escribiendo justo antes del cursor, si empieza
/// por «@» (sin el «@»). Null si no se está mencionando a nadie.
String? mentionQuery(String text, int cursor) {
  if (cursor < 0 || cursor > text.length) return null;
  final before = text.substring(0, cursor);
  final m = RegExp(r"(?:^|\s)@([\p{L}\p{M} ]*)$", unicode: true).firstMatch(before);
  return m?[1];
}

/// Sustituye la «@palabra» que se está escribiendo por la mención completa.
(String, int) insertMention(String text, int cursor, String name) {
  final before = text.substring(0, cursor);
  final start = before.lastIndexOf('@');
  final token = '${mentionToken(name)} ';
  final out = text.substring(0, start) + token + text.substring(cursor);
  return (out, start + token.length);
}
