import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../data/database.dart';
import 'design.dart';

String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

String fmtDay(DateTime d) => DateFormat("d 'de' MMMM 'de' y", 'es').format(d);
String fmtDayMonth(DateTime d) => DateFormat("d 'de' MMMM", 'es').format(d);
String fmtShort(DateTime d) => DateFormat('d MMM y', 'es').format(d);
String fmtTime(DateTime d) => DateFormat('HH:mm', 'es').format(d);
String fmtWeekday(DateTime d) => _cap(DateFormat('EEEE', 'es').format(d));
String fmtMonthYear(DateTime d) => _cap(DateFormat('MMMM y', 'es').format(d));
String fmtMonthShort(DateTime d) => DateFormat('MMM', 'es').format(d).toUpperCase();

String displayName(Person p) => (p.nickname?.isNotEmpty ?? false) ? p.nickname! : p.name;

const _accents = {
  'á': 'a',
  'à': 'a',
  'ä': 'a',
  'â': 'a',
  'é': 'e',
  'è': 'e',
  'ë': 'e',
  'ê': 'e',
  'í': 'i',
  'ì': 'i',
  'ï': 'i',
  'î': 'i',
  'ó': 'o',
  'ò': 'o',
  'ö': 'o',
  'ô': 'o',
  'ú': 'u',
  'ù': 'u',
  'ü': 'u',
  'û': 'u',
  'ç': 'c',
};

/// Texto para buscar y ordenar sin mayúsculas ni acentos: «jose» encuentra
/// a «José» (la ñ se queda, que es otra letra).
String searchKey(String s) => s.toLowerCase().split('').map((c) => _accents[c] ?? c).join();

/// ¿Encaja la persona con lo escrito en un buscador? Por nombre o por cómo
/// le llamáis; cada palabra puede ir en cualquier orden («garcia ana»).
bool personMatches(Person p, String query) {
  final words = searchKey(query).split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  final text = searchKey('${p.name} ${p.nickname ?? ''}');
  return words.every(text.contains);
}

int? ageOf(Person p, [DateTime? at]) {
  final b = p.birthDate;
  if (b == null) return null;
  final now = at ?? DateTime.now();
  var age = now.year - b.year;
  if (now.month < b.month || (now.month == b.month && now.day < b.day)) age--;
  return age;
}

Future<DateTime?> pickDate(BuildContext context, DateTime initial, {String? help}) => showDatePicker(
  context: context,
  initialDate: initial,
  firstDate: DateTime(1850),
  lastDate: DateTime(DateTime.now().year + 10),
  helpText: help,
);

class MediaThumb extends StatelessWidget {
  const MediaThumb(this.media, {super.key, this.original = false});
  final MediaFile media;
  final bool original;

  @override
  Widget build(BuildContext context) {
    final image = _image(context);
    if (original || !media.mimeType.startsWith('video/')) return image;
    // Un vídeo: su miniatura con el botón de reproducir encima.
    return Stack(
      fit: StackFit.passthrough,
      children: [
        image,
        Positioned.fill(
          child: Center(
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(color: Color(0x99000000), shape: BoxShape.circle),
              child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 32, semanticLabel: 'Vídeo'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _image(BuildContext context) {
    return Image.file(
      File(original ? media.originalPath : media.thumbPath),
      fit: original ? BoxFit.contain : BoxFit.cover,
      cacheWidth: original ? null : 480,
      errorBuilder: (_, __, ___) => Container(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        alignment: Alignment.center,
        child: const Icon(Icons.broken_image_outlined),
      ),
    );
  }
}

/// Logotipo «Familink»: la «Fa» sobre un círculo salvia. Es una marca, así
/// que no crece con la letra del móvil (no se descuadraría el círculo).
class FamilinkLogo extends StatelessWidget {
  const FamilinkLogo({super.key, this.size = 24});
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final circle = size * 1.75;
    return Semantics(
      label: 'Familink',
      excludeSemantics: true,
      child: SizedBox(
        height: circle,
        child: Stack(
          alignment: Alignment.centerLeft,
          children: [
            Container(
              width: circle,
              height: circle,
              decoration: BoxDecoration(color: scheme.primary, shape: BoxShape.circle),
            ),
            Padding(
              padding: EdgeInsets.only(left: size * 0.32),
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'Fa',
                      style: TextStyle(color: scheme.onPrimary),
                    ),
                    TextSpan(
                      text: 'milink',
                      style: TextStyle(color: scheme.onSurface),
                    ),
                  ],
                ),
                textScaler: TextScaler.noScaling,
                style: TextStyle(fontSize: size, fontWeight: FontWeight.w700, letterSpacing: -0.3),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Botón redondo de la cabecera (campana, chat): icono sobre un círculo
/// claro de 48 px, con su número de avisos.
class HeaderButton extends StatelessWidget {
  const HeaderButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.count,
    required this.onPressed,
  });
  final String tooltip;
  final IconData icon;
  final int count;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: IconButton(
        tooltip: tooltip,
        style: IconButton.styleFrom(backgroundColor: scheme.surfaceContainerLow, fixedSize: const Size(48, 48)),
        icon: Badge(isLabelVisible: count > 0, label: Text(count > 99 ? '99+' : '$count'), child: Icon(icon)),
        onPressed: onPressed,
      ),
    );
  }
}

/// Colores de degradado estables por persona, para que cada miembro
/// tenga «su» color en tarjetas y portadas. Tonos apagados, a juego con el
/// salvia y el pizarra del diseño; el texto blanco encima sigue leyéndose.
const _palettes = [
  [Color(0xFF4A6657), Color(0xFF7E9A8B)],
  [Color(0xFF9A5A3C), Color(0xFFC98E6B)],
  [Color(0xFF5E5A8A), Color(0xFF8F8BB8)],
  [Color(0xFF8A4E62), Color(0xFFB98597)],
  [Color(0xFF4F6C8C), Color(0xFF86A0BE)],
  [Color(0xFF7A6A3A), Color(0xFFAE9D6A)],
];

List<Color> personColors(Person p) => _palettes[p.id.codeUnits.fold(0, (a, b) => a + b) % _palettes.length];

LinearGradient personGradient(Person p) =>
    LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: personColors(p));

class PersonAvatar extends StatelessWidget {
  const PersonAvatar(this.person, {super.key, this.radius = 22, this.ring = false});
  final Person person;
  final double radius;

  /// Anillo de color alrededor, como en las historias.
  final bool ring;

  @override
  Widget build(BuildContext context) {
    final words = displayName(person).trim().split(RegExp(r'\s+'));
    final initials = words.take(2).map((w) => w.isEmpty ? '' : w[0].toUpperCase()).join();
    final photo = person.photoPath;
    final avatar = Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: photo == null ? personGradient(person) : null,
        image: photo == null ? null : DecorationImage(image: FileImage(File(photo)), fit: BoxFit.cover),
      ),
      alignment: Alignment.center,
      child: photo != null
          ? null
          : Text(
              initials,
              style: TextStyle(color: Colors.white, fontSize: radius * 0.75, fontWeight: FontWeight.w700),
            ),
    );
    final shown = person.deceased ? ColorFiltered(colorFilter: _grey, child: avatar) : avatar;
    if (!ring) return shown;
    return Container(
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(shape: BoxShape.circle, gradient: personGradient(person)),
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(shape: BoxShape.circle, color: Theme.of(context).colorScheme.surface),
        child: shown,
      ),
    );
  }
}

const _grey = ColorFilter.matrix([
  0.33, 0.33, 0.33, 0, 0, //
  0.33, 0.33, 0.33, 0, 0,
  0.33, 0.33, 0.33, 0, 0,
  0, 0, 0, 1, 0,
]);

/// «Hace 5 min», «ayer», «12 de marzo»…
/// «las 18:30», «mañana a las 9:00» o «el 18 de diciembre a las 9:00».
String fmtMutedUntil(DateTime d, {DateTime? now}) {
  final n = now ?? DateTime.now();
  final days = DateUtils.dateOnly(d).difference(DateUtils.dateOnly(n)).inDays;
  final h = DateFormat('H:mm', 'es').format(d);
  if (days == 0) return 'las $h';
  if (days == 1) return 'mañana a las $h';
  return 'el ${fmtDayMonth(d)} a las $h';
}

String fmtRelative(DateTime d) {
  final diff = DateTime.now().difference(d);
  if (diff.inMinutes < 1) return 'ahora mismo';
  if (diff.inMinutes < 60) return 'hace ${diff.inMinutes} min';
  if (diff.inHours < 24) return diff.inHours == 1 ? 'hace 1 hora' : 'hace ${diff.inHours} horas';
  if (diff.inDays == 1) return 'ayer';
  if (diff.inDays < 7) return 'hace ${diff.inDays} días';
  return DateTime.now().year == d.year ? DateFormat("d 'de' MMMM", 'es').format(d) : fmtShort(d);
}

/// Envuelve un contenido para que el doble toque dé «me gusta» con un
/// corazón que aparece y se desvanece en el centro.
class DoubleTapLike extends StatefulWidget {
  const DoubleTapLike({super.key, required this.child, required this.onLike});
  final Widget child;
  final VoidCallback onLike;

  @override
  State<DoubleTapLike> createState() => _DoubleTapLikeState();
}

class _DoubleTapLikeState extends State<DoubleTapLike> with SingleTickerProviderStateMixin {
  late final _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 750));

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTap: () {
        widget.onLike();
        _anim.forward(from: 0);
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          widget.child,
          IgnorePointer(
            child: AnimatedBuilder(
              animation: _anim,
              builder: (_, __) {
                final t = _anim.value;
                if (t == 0 || t == 1) return const SizedBox.shrink();
                final scale = Curves.elasticOut.transform((t * 1.6).clamp(0, 1));
                final opacity = t < 0.7 ? 1.0 : (1 - (t - 0.7) / 0.3);
                return Opacity(
                  opacity: opacity,
                  child: Transform.scale(
                    scale: 0.4 + scale * 0.8,
                    child: const Icon(
                      Icons.favorite,
                      color: Colors.white,
                      size: 110,
                      shadows: [Shadow(blurRadius: 24, color: Colors.black38)],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Al salir de un formulario con algo escrito, pregunta «¿Descartar?»
/// para no perderlo sin querer.
class DiscardGuard extends StatelessWidget {
  const DiscardGuard({
    super.key,
    required this.dirty,
    required this.child,
    this.title = '¿Descartar lo escrito?',
    this.check,
  });
  final bool dirty;
  final Widget child;
  final String title;

  /// Si se da, se mira en el momento de salir (no en el último dibujo): la
  /// pantalla nunca sale sola y, sin cambios, se cierra sin preguntar.
  final bool Function()? check;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: check == null && !dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (check != null && !check!()) {
          Navigator.pop(context);
          return;
        }
        final ok = await confirmAction(
          context,
          title: title,
          message: 'Si sales ahora, se perderán los cambios que no has guardado.',
          action: 'Descartar',
          cancel: 'Seguir',
        );
        if (ok && context.mounted) Navigator.pop(context);
      },
      child: child,
    );
  }
}

/// Huella de lo que hay en un formulario, para saber si ha cambiado algo
/// desde que se abrió: textos (sin espacios de los lados), fechas, casillas,
/// conjuntos (sin importar el orden)…
String formSnapshot(List<Object?> values) => [
  for (final v in values)
    switch (v) {
      TextEditingController c => c.text.trim(),
      Set s => (s.map((e) => '$e').toList()..sort()).join(','),
      _ => '$v',
    },
].join('|');

/// Para pantallas con formulario: recuerda cómo estaba al abrirse y dice
/// si ahora es distinto. Se llama en cada `build`; la primera vez guarda
/// el estado de partida.
class FormChanges {
  String? _initial;
  bool _saved = false;

  bool dirty(List<Object?> values) {
    final now = formSnapshot(values);
    _initial ??= now;
    return !_saved && now != _initial;
  }

  /// Tras guardar ya no hay nada que perder.
  void saved() => _saved = true;
}

/// [DiscardGuard] para ventanas o pantallas que solo tienen textos: pregunta
/// «¿Descartar?» si alguno ha cambiado desde que se abrió.
class TextDiscardGuard extends StatefulWidget {
  const TextDiscardGuard({
    super.key,
    required this.controllers,
    required this.child,
    this.title = '¿Descartar los cambios?',
  });
  final List<TextEditingController> controllers;
  final Widget child;
  final String title;

  @override
  State<TextDiscardGuard> createState() => _TextDiscardGuardState();
}

class _TextDiscardGuardState extends State<TextDiscardGuard> {
  late final List<String> _initial = [for (final c in widget.controllers) c.text.trim()];
  var _dirty = false;

  @override
  void initState() {
    super.initState();
    for (final c in widget.controllers) {
      c.addListener(_check);
    }
  }

  void _check() {
    final dirty = [for (final c in widget.controllers) c.text.trim()].join('\u0000') != _initial.join('\u0000');
    if (dirty != _dirty && mounted) setState(() => _dirty = dirty);
  }

  @override
  void dispose() {
    for (final c in widget.controllers) {
      c.removeListener(_check);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => DiscardGuard(dirty: _dirty, title: widget.title, child: widget.child);
}

Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String message,
  String action = 'Borrar',
  String cancel = 'Cancelar',
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(cancel)),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(action)),
      ],
    ),
  );
  return ok ?? false;
}

void showMessage(BuildContext context, String text, {String? undoLabel, VoidCallback? onUndo}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(text),
        // Flotante, para no tapar la barra inferior; se cierra solo a los
        // 5 segundos aunque tenga botón (si no, Flutter lo deja fijo) y la X
        // lo confirma al momento.
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 5),
        persist: false,
        showCloseIcon: onUndo != null,
        action: onUndo == null ? null : SnackBarAction(label: undoLabel ?? 'Deshacer', onPressed: onUndo),
      ),
    );
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, required this.message, this.action});
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final body = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 16),
          Text(title, style: t.titleLarge, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(message, style: t.bodyLarge, textAlign: TextAlign.center),
          if (action != null) ...[const SizedBox(height: 24), action!],
        ],
      ),
    );
    // Con la letra al máximo el texto no cabe: si el hueco tiene alto fijo,
    // se deja desplazar en vez de desbordar.
    return LayoutBuilder(
      builder: (context, c) => c.hasBoundedHeight ? SingleChildScrollView(child: Center(child: body)) : body,
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 8, 8),
      child: Row(
        children: [
          // Como las etiquetas del diseño: Geist Mono, en gris.
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                text,
                style: mono(14, Tokens.of(context).textSoft, weight: FontWeight.w500, letterSpacing: 0.3),
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Muestra un AsyncValue con estados de carga y error comprensibles.
extension AsyncUi<T> on AsyncValue<T> {
  Widget ui(Widget Function(T data) data) => when(
    data: data,
    loading: () => const Center(
      child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()),
    ),
    error: (e, _) => Center(
      child: Padding(padding: const EdgeInsets.all(24), child: Text('Algo ha fallado: $e')),
    ),
  );
}
