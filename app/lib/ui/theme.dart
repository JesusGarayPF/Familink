import 'package:flutter/material.dart';

import 'design.dart';

/// Colores de la app. Desde el 9 de diciembre siguen el diseño de Figma
/// («Temas»): grises cálidos, texto casi negro y el verde salvia de acción.
abstract final class Brand {
  static const sage = Color(0xFF557564);
  static const sageLight = Color(0xFF7E9A8B);
  static const sageContainer = Color(0xFFD9E4DC);
  static const slate = Color(0xFF5A7898);
  static const slateContainer = Color(0xFFDBE3ED);

  /// Punto de aviso de la campana y poco más: llama la atención.
  static const accent = Color(0xFFE0832F);

  /// Fondo de la app (bg/page), bloques (bg/surface) y tarjetas (bg/elevated).
  static const background = Color(0xFFF7F7F3);
  static const block = Color(0xFFF6F6F4);
  static const card = Colors.white;
  static const border = Color(0xFFCFCFCA);

  /// text/primary.
  static const ink = Color(0xFF1C1C1A);

  /// text/secondary (contraste de unos 5:1 sobre blanco).
  static const inkSoft = Color(0xFF6E6E69);

  /// text/muted: solo para detalles, nunca para texto importante.
  static const muted = Color(0xFF9A9A94);
}

/// Tema pensado para todas las edades: letra de 16 px como mínimo en el
/// texto principal, botones altos, zonas táctiles de 48 px y etiquetas
/// siempre visibles en la navegación.
ThemeData buildTheme(Brightness brightness, {bool colorful = false}) {
  final dark = brightness == Brightness.dark;
  final seeded = ColorScheme.fromSeed(seedColor: Brand.sage, brightness: brightness);
  // Acción principal casi negra (blanca en oscuro), como los botones
  // «Votar fecha» o el «Voy» elegido del diseño; el salvia queda de acento.
  final scheme = dark
      ? seeded.copyWith(
          primary: Colors.white,
          onPrimary: Brand.ink,
          primaryContainer: const Color(0xFF4A4A46),
          onPrimaryContainer: Colors.white,
          secondary: const Color(0xFFA9C7B6),
          onSecondary: Brand.ink,
          secondaryContainer: const Color(0xFF3B4A41),
          onSecondaryContainer: const Color(0xFFD9E4DC),
          tertiary: const Color(0xFF8FB09F),
          // Grises neutros del tema Oscuro del diseño (#2B2B2B y #373737).
          surface: const Color(0xFF2B2B2B),
          onSurface: Colors.white,
          onSurfaceVariant: const Color(0xFFB7B7B3),
          surfaceContainerLowest: const Color(0xFF222222),
          surfaceContainerLow: const Color(0xFF373737),
          surfaceContainer: const Color(0xFF333333),
          surfaceContainerHigh: const Color(0xFF3D3D3D),
          surfaceContainerHighest: const Color(0xFF454545),
          outlineVariant: const Color(0xFF4A4A47),
        )
      : seeded.copyWith(
          primary: const Color(0xFF1E1E1C),
          onPrimary: Colors.white,
          primaryContainer: const Color(0xFFE9E8E3),
          onPrimaryContainer: Brand.ink,
          secondary: Brand.sage,
          onSecondary: Colors.white,
          secondaryContainer: Brand.sageContainer,
          onSecondaryContainer: const Color(0xFF1F3329),
          // Los degradados de la app van de primary a tertiary: con un
          // salvia más claro quedan suaves, como en el diseño.
          tertiary: Brand.sageLight,
          onTertiary: Colors.white,
          surface: Brand.card,
          onSurface: Brand.ink,
          onSurfaceVariant: Brand.inkSoft,
          surfaceContainerLowest: Colors.white,
          surfaceContainerLow: Brand.block,
          surfaceContainer: const Color(0xFFF0F0ED),
          surfaceContainerHigh: const Color(0xFFEAEAE7),
          surfaceContainerHighest: Brand.background,
          outline: const Color(0xFF8A8F94),
          outlineVariant: Brand.border,
        );
  final background = dark ? const Color(0xFF262626) : Brand.background;
  final cardColor = dark ? const Color(0xFF2B2B2B) : Brand.card;
  final border = dark ? const Color(0xFF4A4A47) : Brand.border;
  final cardBorder = dark ? const Color(0xFF3A3A38) : const Color(0xFFE9E8E3);
  final field = dark ? const Color(0xFF373737) : Brand.block;
  final ink = dark ? Colors.white : Brand.ink;

  final base = ThemeData(colorScheme: scheme, useMaterial3: true, fontFamily: sansFamily);
  final text = base.textTheme;
  final textTheme = text.copyWith(
    // Títulos en Instrument Sans SemiBold, algo apretados, como en Figma.
    headlineLarge: text.headlineLarge?.copyWith(fontWeight: FontWeight.w600, letterSpacing: -0.4),
    headlineMedium: text.headlineMedium?.copyWith(fontWeight: FontWeight.w600, letterSpacing: -0.3),
    headlineSmall: text.headlineSmall?.copyWith(fontWeight: FontWeight.w600, letterSpacing: -0.24),
    titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w600, letterSpacing: -0.2),
    titleMedium: text.titleMedium?.copyWith(fontSize: 17, fontWeight: FontWeight.w600),
    titleSmall: text.titleSmall?.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
    bodyLarge: text.bodyLarge?.copyWith(fontSize: 17),
    bodyMedium: text.bodyMedium?.copyWith(fontSize: 16),
    bodySmall: text.bodySmall?.copyWith(fontSize: 14, color: scheme.onSurfaceVariant),
    labelLarge: text.labelLarge?.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
    labelMedium: text.labelMedium?.copyWith(fontSize: 14),
    labelSmall: text.labelSmall?.copyWith(fontSize: 13),
  );

  const buttonSize = Size(64, 52);
  const buttonText = TextStyle(fontFamily: sansFamily, fontSize: 16, fontWeight: FontWeight.w500);
  final rounded = RoundedRectangleBorder(borderRadius: BorderRadius.circular(20));
  const pill = StadiumBorder();
  return base.copyWith(
    extensions: [dark ? Palette.dark : (colorful ? Palette.colorful : Palette.light), dark ? Tokens.dark : Tokens.light],
    scaffoldBackgroundColor: background,
    canvasColor: background,
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      backgroundColor: background,
      foregroundColor: scheme.onSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: textTheme.titleLarge?.copyWith(color: scheme.onSurface, fontSize: 22),
    ),
    // Botones en píldora, como «Votar fecha» y las opciones de RSVP.
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: buttonSize, textStyle: buttonText, shape: pill),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: buttonSize,
        textStyle: buttonText,
        shape: pill,
        elevation: 0,
        backgroundColor: cardColor,
        foregroundColor: ink,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: buttonSize,
        textStyle: buttonText,
        shape: pill,
        foregroundColor: ink,
        backgroundColor: cardColor,
        side: BorderSide(color: border, width: 1.5),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        textStyle: textTheme.labelLarge,
        foregroundColor: ink,
        shape: pill,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
      elevation: 2,
      shape: pill,
      extendedTextStyle: buttonText.copyWith(fontSize: 17),
    ),
    // Barra inferior opaca: en el vídeo era translúcida sobre las fotos y
    // perdía contraste.
    navigationBarTheme: NavigationBarThemeData(
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      height: 80,
      backgroundColor: cardColor,
      surfaceTintColor: Colors.transparent,
      elevation: 3,
      shadowColor: Colors.black26,
      indicatorColor: scheme.primaryContainer,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontSize: 14,
          fontWeight: states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
          color: scheme.onSurface,
        ),
      ),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: background,
      indicatorColor: scheme.primaryContainer,
      selectedLabelTextStyle: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: scheme.onSurface),
      unselectedLabelTextStyle: TextStyle(fontSize: 15, color: scheme.onSurface),
    ),
    // Campos rellenos en gris cálido (bg/surface) con esquinas de 12; al
    // escribir, borde oscuro de 2 para que se vea bien dónde se está.
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: field,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: border)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: border)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: ink, width: 2)),
      labelStyle: TextStyle(color: scheme.onSurfaceVariant),
      floatingLabelStyle: TextStyle(color: ink, fontWeight: FontWeight.w500),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    ),
    // Tarjetas blancas (bg/elevated), planas, de esquinas de 20.
    cardTheme: CardThemeData(
      clipBehavior: Clip.antiAlias,
      color: cardColor,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: rounded.copyWith(side: BorderSide(color: cardBorder)),
    ),
    switchTheme: SwitchThemeData(
      trackOutlineColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Colors.transparent : border),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: ink),
    listTileTheme: ListTileThemeData(
      minVerticalPadding: 12,
      titleTextStyle: textTheme.bodyLarge?.copyWith(color: scheme.onSurface),
      subtitleTextStyle: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
    ),
    chipTheme: ChipThemeData(
      shape: pill,
      side: BorderSide(color: border),
      backgroundColor: cardColor,
      // Elegido: verde salvia claro con la letra normal. Con fondo de tinta
      // la letra de las FilterChip salía negra sobre negro.
      selectedColor: scheme.secondaryContainer,
      secondarySelectedColor: scheme.secondaryContainer,
      checkmarkColor: scheme.onSecondaryContainer,
      labelStyle: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500, color: scheme.onSurface),
      secondaryLabelStyle: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500, color: scheme.onSecondaryContainer),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        minimumSize: const Size(48, 52),
        textStyle: buttonText,
        shape: pill,
        backgroundColor: cardColor,
        selectedBackgroundColor: scheme.primary,
        selectedForegroundColor: scheme.onPrimary,
        side: BorderSide(color: border, width: 1.5),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: dark ? const Color(0xFF2B2B2B) : background,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      titleTextStyle: textTheme.titleLarge?.copyWith(color: scheme.onSurface),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: dark ? const Color(0xFF2B2B2B) : background,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: border,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    ),
    tabBarTheme: TabBarThemeData(
      labelStyle: textTheme.titleSmall,
      unselectedLabelStyle: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w500),
      labelColor: ink,
      unselectedLabelColor: scheme.onSurfaceVariant,
      indicatorColor: ink,
      dividerColor: cardBorder,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      contentTextStyle: textTheme.bodyLarge?.copyWith(color: dark ? Brand.ink : Colors.white),
      backgroundColor: dark ? Colors.white : const Color(0xFF1E1E1C),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    badgeTheme: const BadgeThemeData(backgroundColor: Color(0xFFCF7210), textColor: Colors.white),
    dividerTheme: DividerThemeData(color: border, space: 1),
  );
}
