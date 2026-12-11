// Sistema visual del diseño de Figma de Familink (archivo «Familink», páginas
// «Temas» y «Componentes»): colores de los tres temas (Claro, Oscuro y
// Colorido), letras y las piezas comunes de Inicio (cristal, fondo con
// manchas de color, botón redondo de la cabecera, RSVP y fila de avatares).
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import 'icons.dart';

import '../data/database.dart';
import 'common.dart';

/// Letras del diseño: Instrument Sans para todo y Geist Mono para fechas,
/// contadores y datos.
const sansFamily = 'InstrumentSans';
const monoFamily = 'GeistMono';

/// Texto «de datos» (fechas, horas, «8 van · 2 quizá»…), en Geist Mono.
TextStyle mono(double size, Color color, {FontWeight weight = FontWeight.w400, double? letterSpacing}) =>
    TextStyle(fontFamily: monoFamily, fontSize: size, color: color, fontWeight: weight, letterSpacing: letterSpacing);

/// Aspecto elegido en Ajustes. «Automático» sigue al sistema (claro u oscuro).
enum Look {
  auto('Automático'),
  light('Claro'),
  dark('Oscuro'),
  colorful('Colorido');

  const Look(this.label);
  final String label;

  static Look parse(String? value) => Look.values.firstWhere((l) => l.name == value, orElse: () => Look.auto);
}

/// Mancha de color difuminada del fondo de Inicio («orb» en Figma): un
/// círculo de color con desenfoque gaussiano y algo de transparencia.
class Orb {
  const Orb(
    this.color,
    this.opacity, {
    required this.radius,
    required this.blur,
    required this.left,
    required this.top,
  });
  final Color color;
  final double opacity;
  final double radius;
  final double blur;

  /// Posición del círculo (sin el desenfoque) en un fondo de 390 de ancho.
  final double left;
  final double top;
}

/// Colores de cada tema, tal como están en las pantallas de «Temas».
@immutable
class Palette extends ThemeExtension<Palette> {
  const Palette({
    required this.backdrop,
    required this.backdropStops,
    required this.orbs,
    required this.tint,
    required this.onBackdrop,
    required this.headerButton,
    required this.headerButtonBorder,
    required this.headerIcon,
    required this.glass,
    required this.glassBorder,
    required this.questionGlass,
    required this.glassText,
    required this.glassTextSoft,
    required this.rsvpTrack,
    required this.rsvpSelected,
    required this.onRsvpSelected,
    required this.onRsvp,
    required this.sheet,
    required this.card,
    required this.cardText,
    required this.authorFade,
    required this.authorText,
    required this.authorMeta,
    required this.actions,
    required this.actionIcon,
    required this.actionLabel,
    required this.actionCount,
    required this.nav,
    required this.navText,
    required this.navCenter,
  });

  /// Fondo de la parte de arriba de Inicio (degradado vertical).
  final List<Color> backdrop;
  final List<double>? backdropStops;
  final List<Orb> orbs;

  /// Velo encima del fondo (degradado vertical, de arriba a abajo).
  final List<Color> tint;

  /// Texto sobre el fondo: «Familink» y los nombres de las historias.
  final Color onBackdrop;
  final Color headerButton;
  final Color headerButtonBorder;
  final Color headerIcon;

  /// Tarjetas de cristal de la zona de arriba (plan y pregunta).
  final Color glass;
  final Color glassBorder;
  final Color questionGlass;
  final Color glassText;
  final Color glassTextSoft;

  /// Voy / Quizá / No voy.
  final Color rsvpTrack;
  final Color rsvpSelected;
  final Color onRsvpSelected;
  final Color onRsvp;

  /// Hoja de las publicaciones y sus tarjetas.
  final Color sheet;
  final Color card;
  final Color cardText;
  final Color authorFade;
  final Color authorText;
  final Color authorMeta;
  final Color actions;
  final Color actionIcon;
  final Color actionLabel;
  final Color actionCount;

  /// Barra de navegación flotante.
  final Color nav;
  final Color navText;
  final Color navCenter;

  static const _orbsWarm = [
    Orb(Color(0xFFF2873A), 0.3, radius: 170, blur: 55, left: 170, top: 132),
    Orb(Color(0xFFF6B98C), 0.3, radius: 150, blur: 60, left: -120, top: 472),
  ];

  static const light = Palette(
    backdrop: [Color(0xFFEDEDED), Color(0xFFEDE9E5)],
    backdropStops: null,
    orbs: _orbsWarm,
    tint: [Color(0x0F20282B), Color(0x0A20242B), Color(0x0F20222B)],
    onBackdrop: Color(0xFF1C1C1A),
    headerButton: Color(0x8CFFFFFF),
    headerButtonBorder: Color(0xCCFFFFFF),
    headerIcon: Color(0xFF1C1C1A),
    glass: Color(0x99FFFFFF),
    glassBorder: Color(0x47FFFFFF),
    questionGlass: Color(0x99FFFFFF),
    glassText: Color(0xFF1C1C1A),
    glassTextSoft: Color(0xFF6B6B66),
    rsvpTrack: Colors.white,
    rsvpSelected: Color(0xFF1E1E1C),
    onRsvpSelected: Colors.white,
    onRsvp: Color(0xFF1E1E1C),
    sheet: Color(0xFFF6F6F4),
    card: Colors.white,
    cardText: Color(0xFF1C1C1A),
    authorFade: Color(0xA8FFFFFF),
    authorText: Color(0xFF1A1A1A),
    authorMeta: Color(0xFF40403E),
    actions: Color(0xFFF6F6F4),
    actionIcon: Color(0xFF1C1C1A),
    actionLabel: Color(0xFF6E6E69),
    actionCount: Color(0xFF6E6E69),
    nav: Color(0x80FFFFFF),
    navText: Color(0xFF363634),
    navCenter: Colors.white,
  );

  static const dark = Palette(
    backdrop: [Color(0xFFEDEDED), Color(0xFFEDE9E5)],
    backdropStops: null,
    orbs: [
      Orb(Color(0xFF833C08), 0.5, radius: 170, blur: 55, left: 170, top: 132),
      Orb(Color(0xFFB24D03), 0.5, radius: 150, blur: 60, left: -120, top: 472),
    ],
    tint: [Color(0xD927292A), Color(0xA6202225), Color(0x73202124)],
    onBackdrop: Colors.white,
    headerButton: Color(0xFF373737),
    headerButtonBorder: Color(0x471C1C1C),
    headerIcon: Colors.white,
    glass: Color(0xFF373737),
    glassBorder: Color(0x471C1C1C),
    questionGlass: Color(0x993A3D3D),
    glassText: Colors.white,
    glassTextSoft: Color(0xFFB7B7B3),
    rsvpTrack: Color(0xFF2B2B2B),
    rsvpSelected: Colors.white,
    onRsvpSelected: Color(0xFF1C1C1A),
    onRsvp: Colors.white,
    sheet: Color(0xFF373737),
    card: Color(0xFF2B2B2B),
    cardText: Colors.white,
    authorFade: Color(0xA8373737),
    authorText: Colors.white,
    authorMeta: Colors.white,
    actions: Color(0xFF373737),
    actionIcon: Colors.white,
    actionLabel: Color(0xFF9A9A94),
    actionCount: Colors.white,
    nav: Color(0x80FFFFFF),
    navText: Color(0xFF363634),
    navCenter: Colors.white,
  );

  static final colorful = light.copyWith(
    backdrop: const [Color(0xFF3F5A44), Color(0xFF6E7F5C), Color(0xFFA98A66)],
    backdropStops: const [0, 0.55, 1],
    onBackdrop: Colors.white,
    sheet: const Color(0x99F7F7F3),
  );

  static Palette of(BuildContext context) => Theme.of(context).extension<Palette>() ?? light;

  @override
  Palette copyWith({List<Color>? backdrop, List<double>? backdropStops, Color? onBackdrop, Color? sheet}) => Palette(
    backdrop: backdrop ?? this.backdrop,
    backdropStops: backdropStops ?? this.backdropStops,
    orbs: orbs,
    tint: tint,
    onBackdrop: onBackdrop ?? this.onBackdrop,
    headerButton: headerButton,
    headerButtonBorder: headerButtonBorder,
    headerIcon: headerIcon,
    glass: glass,
    glassBorder: glassBorder,
    questionGlass: questionGlass,
    glassText: glassText,
    glassTextSoft: glassTextSoft,
    rsvpTrack: rsvpTrack,
    rsvpSelected: rsvpSelected,
    onRsvpSelected: onRsvpSelected,
    onRsvp: onRsvp,
    sheet: sheet ?? this.sheet,
    card: card,
    cardText: cardText,
    authorFade: authorFade,
    authorText: authorText,
    authorMeta: authorMeta,
    actions: actions,
    actionIcon: actionIcon,
    actionLabel: actionLabel,
    actionCount: actionCount,
    nav: nav,
    navText: navText,
    navCenter: navCenter,
  );

  /// Los temas no se mezclan: se cambia de uno a otro de golpe.
  @override
  Palette lerp(Palette? other, double t) => t < 0.5 || other == null ? this : other;
}

/// Fondo de la parte de arriba de Inicio: degradado, dos manchas de color
/// difuminadas y un velo encima. Mide 900 de alto, como en el diseño.
class Backdrop extends StatelessWidget {
  const Backdrop({super.key});

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return IgnorePointer(
      child: SizedBox(
        height: 900,
        child: LayoutBuilder(
          builder: (context, box) {
            // Las posiciones del diseño son para 390 de ancho: se escalan.
            final k = box.maxWidth / 390;
            return Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: p.backdrop,
                        stops: p.backdropStops,
                      ),
                    ),
                  ),
                ),
                for (final o in p.orbs)
                  Positioned(
                    left: o.left * k,
                    top: o.top,
                    child: ImageFiltered(
                      imageFilter: ImageFilter.blur(sigmaX: o.blur, sigmaY: o.blur, tileMode: TileMode.decal),
                      child: Container(
                        width: o.radius * 2,
                        height: o.radius * 2,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: o.color.withValues(alpha: o.opacity),
                        ),
                      ),
                    ),
                  ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: p.tint,
                        stops: const [0, 0.6, 1],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Tarjeta de cristal: desenfoca lo que hay detrás y lo tiñe.
class Glass extends StatelessWidget {
  const Glass({
    super.key,
    required this.child,
    required this.color,
    this.border,
    this.radius = 28,
    this.blur = 15,
    this.padding = const EdgeInsets.all(20),
    this.onTap,
  });
  final Widget child;
  final Color color;
  final Color? border;
  final double radius;
  final double blur;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: border == null ? BorderSide.none : BorderSide(color: border!),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Material(
          color: color,
          shape: shape,
          child: InkWell(
            onTap: onTap,
            customBorder: shape,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}

/// Colores de los componentes de Figma («Componentes»), en claro y oscuro.
@immutable
class Tokens extends ThemeExtension<Tokens> {
  const Tokens({
    required this.text,
    required this.textSoft,
    required this.textMuted,
    required this.amber,
    required this.amberSoft,
    required this.onAmberSoft,
    required this.voting,
    required this.chip,
    required this.onChip,
    required this.note,
    required this.error,
    required this.neutral,
    required this.storyBorder,
    required this.storyEmpty,
    required this.pressed,
    required this.focus,
    required this.page,
    required this.surface,
    required this.elevated,
    required this.primaryButton,
    required this.onPrimaryButton,
  });

  /// text/primary, text/secondary y text/muted.
  final Color text;
  final Color textSoft;
  final Color textMuted;

  /// Ámbar de «nuevo»: punto de avisos, anillo de historia, «Fecha por decidir».
  final Color amber;

  /// Etiqueta «NUEVA FECHA».
  final Color amberSoft;
  final Color onAmberSoft;

  /// «● Fecha por decidir».
  final Color voting;

  /// Etiqueta «CANCELADO» y otras etiquetas grises.
  final Color chip;
  final Color onChip;

  /// Recuadro de la nota de quien cancela un plan.
  final Color note;
  final Color error;

  /// Opciones de RSVP sin responder.
  final Color neutral;
  final Color storyBorder;
  final Color storyEmpty;

  /// Botón de la cabecera pulsado, y el anillo de foco del teclado.
  final Color pressed;
  final Color focus;

  /// bg/page, bg/surface y bg/elevated.
  final Color page;
  final Color surface;
  final Color elevated;

  /// Botón principal («Votar fecha», «Guardar»…): casi negro en claro.
  final Color primaryButton;
  final Color onPrimaryButton;

  static const light = Tokens(
    text: Color(0xFF1C1C1A),
    textSoft: Color(0xFF6B6B66),
    textMuted: Color(0xFF9A9A94),
    amber: Color(0xFFCF7210),
    amberSoft: Color(0xFFFBE7CC),
    onAmberSoft: Color(0xFF7A4308),
    voting: Color(0xFF9A5A0E),
    chip: Color(0xFFE9E8E3),
    onChip: Color(0xFF4A4A46),
    note: Color(0xFFF1F0EC),
    error: Color(0xFFB3261E),
    neutral: Color(0xFFF1F0EC),
    storyBorder: Color(0xFFCFCFCA),
    storyEmpty: Colors.white,
    pressed: Color(0xE6E6E4DF),
    focus: Color(0xFF1C1C1A),
    page: Color(0xFFF7F7F3),
    surface: Color(0xFFF6F6F4),
    elevated: Colors.white,
    primaryButton: Color(0xFF1E1E1C),
    onPrimaryButton: Colors.white,
  );

  static const dark = Tokens(
    text: Colors.white,
    textSoft: Color(0xFFB7B7B3),
    textMuted: Color(0xFF8A8A85),
    amber: Color(0xFFE08A2E),
    amberSoft: Color(0xFF4A3418),
    onAmberSoft: Color(0xFFF6C58C),
    voting: Color(0xFFF2A65A),
    chip: Color(0xFF4A4A46),
    onChip: Color(0xFFE9E8E3),
    note: Color(0xFF2B2B2B),
    error: Color(0xFFF2B8B5),
    neutral: Color(0xFF444442),
    storyBorder: Color(0xFF5A5A56),
    storyEmpty: Colors.white,
    pressed: Color(0xFF4A4A48),
    focus: Colors.white,
    page: Color(0xFF262626),
    surface: Color(0xFF373737),
    elevated: Color(0xFF2B2B2B),
    primaryButton: Colors.white,
    onPrimaryButton: Color(0xFF1C1C1A),
  );

  static Tokens of(BuildContext context) => Theme.of(context).extension<Tokens>() ?? light;

  @override
  Tokens copyWith() => this;

  @override
  Tokens lerp(Tokens? other, double t) => t < 0.5 || other == null ? this : other;
}

/// Botón redondo de 44 de la cabecera (componente «Botón de notificaciones»).
/// Estados: normal, pulsado (gris) y con foco de teclado (anillo de 2 px).
/// Con avisos nuevos lleva un punto ámbar con un anillo de 2 px.
class RoundHeaderButton extends StatefulWidget {
  const RoundHeaderButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.alert = false,
  });
  final IconData icon;

  /// Etiqueta accesible: «Notificaciones» o «Notificaciones, tienes avisos nuevos».
  final String tooltip;
  final VoidCallback onPressed;
  final bool alert;

  static const amber = Color(0xFFCF7210);

  @override
  State<RoundHeaderButton> createState() => _RoundHeaderButtonState();
}

class _RoundHeaderButtonState extends State<RoundHeaderButton> {
  bool _pressed = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final k = Tokens.of(context);
    return Semantics(
      button: true,
      label: widget.tooltip,
      excludeSemantics: true,
      child: Tooltip(
        message: widget.tooltip,
        child: FocusableActionDetector(
          onShowFocusHighlight: (v) => setState(() => _focused = v),
          actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onPressed())},
          child: GestureDetector(
            onTapDown: (_) => setState(() => _pressed = true),
            onTapCancel: () => setState(() => _pressed = false),
            onTapUp: (_) => setState(() => _pressed = false),
            onTap: widget.onPressed,
            child: SizedBox(
              width: 48,
              height: 48,
              child: Center(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    ClipOval(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 120),
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _pressed ? k.pressed : p.headerButton,
                            border: _focused
                                ? Border.all(color: k.focus, width: 2)
                                : Border.all(color: p.headerButtonBorder),
                          ),
                          child: Icon(widget.icon, size: 22, color: p.headerIcon),
                        ),
                      ),
                    ),
                    if (widget.alert)
                      Positioned(
                        // Centro en (31, 13) de 44: radio 6 y anillo de 2.
                        left: 25 - 2,
                        top: 7 - 2,
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: RoundHeaderButton.amber,
                            shape: BoxShape.circle,
                            border: Border.all(color: k.page, width: 2),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Avatares pequeños solapados (24 px, borde blanco de 2 px).
class AvatarStack extends StatelessWidget {
  const AvatarStack(this.people, {super.key, this.max = 4});
  final List<Person> people;
  final int max;

  @override
  Widget build(BuildContext context) {
    final shown = people.take(max).toList();
    if (shown.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 24,
      width: 24 + 16.0 * (shown.length - 1),
      child: Stack(
        children: [
          for (final (i, person) in shown.indexed)
            Positioned(
              left: 16.0 * i,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: ClipOval(child: PersonAvatar(person, radius: 10)),
              ),
            ),
        ],
      ),
    );
  }
}

/// Voy / Quizá / No voy. Sin responder no hay nada marcado; la elegida va
/// en oscuro con ✓ y las otras siguen ahí para cambiar con un toque.
class RsvpSelector extends StatelessWidget {
  const RsvpSelector({super.key, required this.value, required this.onChanged});

  /// 'yes' | 'maybe' | 'no', o null si aún no ha respondido.
  final String? value;
  final ValueChanged<String> onChanged;

  static const options = [('yes', 'Voy'), ('maybe', 'Quizá'), ('no', 'No voy')];

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final k = Tokens.of(context);
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: p.rsvpTrack, borderRadius: BorderRadius.circular(999)),
      child: Row(
        children: [
          for (final (i, (key, label)) in options.indexed) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: Semantics(
                selected: value == key,
                button: true,
                child: Material(
                  // Sin responder, las tres en gris neutro; al responder, la
                  // elegida en oscuro y las otras sin fondo.
                  color: value == key ? p.rsvpSelected : (value == null ? k.neutral : Colors.transparent),
                  shape: const StadiumBorder(),
                  child: InkWell(
                    customBorder: const StadiumBorder(),
                    onTap: () => onChanged(key),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 44),
                      child: Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (value == key) ...[
                              Icon(PhosphorIconsRegular.check, size: 16, color: p.onRsvpSelected),
                              const SizedBox(width: 6),
                            ],
                            Flexible(
                              child: Text(
                                label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: sansFamily,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                  color: value == key ? p.onRsvpSelected : p.onRsvp,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Barra de navegación flotante del diseño: una píldora de cristal con las
/// cuatro pantallas y, en medio, el botón redondo «Crear», más alto.
class FloatingNav extends StatelessWidget {
  const FloatingNav({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelect,
    required this.onCreate,
  });

  /// (icono, icono marcado, nombre) de cada pantalla, sin el «Subir».
  final List<(IconData, IconData, String)> items;
  final int selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    Widget tab(int i) {
      final (icon, iconOn, label) = items[i];
      final on = i == selected;
      return Expanded(
        child: Semantics(
          button: true,
          selected: on,
          label: label,
          excludeSemantics: true,
          child: InkResponse(
            onTap: () => onSelect(i),
            radius: 36,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // La pastilla de la pantalla activa va solo detrás del icono.
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                    decoration: BoxDecoration(
                      color: on ? p.navText.withValues(alpha: 0.1) : Colors.transparent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Icon(on ? iconOn : icon, size: 24, color: p.navText),
                  ),
                  const SizedBox(height: 2),
                  // 14 px, como en Figma; si no cabe («Recuerdos» con la letra
                  // grande), se encoge un poco en vez de pisar a la de al lado.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                        fontSize: 14,
                        color: p.navText,
                        fontWeight: on ? FontWeight.w500 : FontWeight.w400,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final create = Expanded(
      child: Semantics(
        button: true,
        label: 'Subir fotos o crear algo',
        excludeSemantics: true,
        child: GestureDetector(
          onTap: onCreate,
          behavior: HitTestBehavior.opaque,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Transform.translate(
                offset: const Offset(0, -14),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: p.navCenter,
                    shape: BoxShape.circle,
                    boxShadow: const [BoxShadow(color: Color(0x26000000), blurRadius: 12, offset: Offset(0, 4))],
                  ),
                  child: const Icon(PhosphorIconsBold.plus, size: 24, color: Color(0xFF1C1C1A)),
                ),
              ),
              Transform.translate(
                offset: const Offset(0, -12),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('Crear', maxLines: 1, softWrap: false, style: TextStyle(fontSize: 14, color: p.navText)),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.1,
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 8),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 0),
          child: ClipRRect(
            clipBehavior: Clip.none,
            borderRadius: BorderRadius.circular(999),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: p.nav,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: const Color(0x66FFFFFF)),
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [tab(0), tab(1), create, tab(2), tab(3)],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Lo que mide la barra flotante de abajo, para que los botones de cada
/// pantalla («Nuevo plan», «Añadir persona»…) queden encima y no debajo.
/// Solo existe en el móvil; en pantallas anchas la navegación va al lado.
class NavClearance extends InheritedWidget {
  const NavClearance({super.key, required this.height, required super.child});
  final double height;

  static double of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<NavClearance>()?.height ?? 0;

  /// Hueco al final de una lista con botón flotante: que lo último no
  /// quede tapado ni por el botón ni por la barra.
  static double listBottom(BuildContext context) => of(context) + 96;

  @override
  bool updateShouldNotify(NavClearance old) => old.height != height;
}

/// Sube un botón flotante por encima de la barra de navegación flotante.
class AboveNav extends StatelessWidget {
  const AboveNav({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: NavClearance.of(context)),
    child: child,
  );
}
