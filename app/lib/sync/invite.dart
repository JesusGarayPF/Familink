import 'dart:convert';

/// Código de invitación: lleva todo lo necesario para unirse.
///
/// Contiene la clave de la familia, así que se comparte como una llave:
/// en persona (QR) o por un canal privado.
class Invite {
  const Invite({
    required this.familyId,
    required this.familyName,
    required this.key,
    required this.personId,
    required this.urls,
    this.hello,
    this.expiresAt,
  });

  /// Cuánto dura un enlace general de invitación.
  static const generalLifetime = Duration(days: 7);

  final String familyId;
  final String familyName;
  final List<int> key;

  /// Ficha de la persona que se une con este código. Vacía en el enlace
  /// general: quien entra elige su ficha del árbol o crea una.
  final String personId;

  /// Nombre con el que se saluda («¡Hola, Rosa!»), en las invitaciones a
  /// una persona.
  final String? hello;

  /// Hasta cuándo vale (solo el enlace general).
  final DateTime? expiresAt;

  bool get isGeneral => personId.isEmpty;
  bool get expired => expiresAt != null && DateTime.now().isAfter(expiresAt!);

  /// Servidores (nodos) a los que conectarse. Puede ir vacía: entonces el
  /// dispositivo espera a que un admin le envíe los datos.
  final List<String> urls;

  static const _prefix = 'FAMILIA1-';

  /// Lo que lleva el QR: si hay relevo, un enlace a su página de bienvenida
  /// (con la cámara del móvil abre la página de descarga; desde la app se
  /// lee igual). El código va tras «#», que el navegador nunca envía.
  static String qrFor(String code, String? relayBase) => relayBase == null ? code : '$relayBase/unirse#$code';

  String encode() {
    final json = jsonEncode({
      'f': familyId,
      'n': familyName,
      'k': base64Url.encode(key),
      'p': personId,
      'u': urls,
      if (hello != null) 'h': hello,
      if (expiresAt != null) 'x': expiresAt!.millisecondsSinceEpoch,
    });
    return _prefix + base64Url.encode(utf8.encode(json)).replaceAll('=', '');
  }

  static Invite? tryParse(String text) {
    var t = text.trim().replaceAll(RegExp(r'\s'), '');
    // El QR puede ser un enlace a la página del relevo: https://…/unirse#FAMILIA1-…
    final hash = t.indexOf('#');
    if (hash >= 0) t = Uri.decodeComponent(t.substring(hash + 1));
    if (!t.startsWith(_prefix)) return null;
    t = t.substring(_prefix.length);
    try {
      final padded = t.padRight((t.length + 3) ~/ 4 * 4, '=');
      final m = jsonDecode(utf8.decode(base64Url.decode(padded))) as Map<String, dynamic>;
      return Invite(
        familyId: m['f'] as String,
        familyName: m['n'] as String,
        key: base64Url.decode(m['k'] as String),
        personId: m['p'] as String,
        urls: (m['u'] as List).cast<String>(),
        hello: m['h'] as String?,
        expiresAt: m['x'] == null ? null : DateTime.fromMillisecondsSinceEpoch(m['x'] as int),
      );
    } catch (_) {
      return null;
    }
  }
}
