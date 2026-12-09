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
  final scheme = dark
      ? seeded.copyWith(
          primary: const Color(0xFFA9C7B6),
          secondary: const Color(0xFFA9BED6),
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
          primary: Brand.sage,
          onPrimary: Colors.white,
          primaryContainer: Brand.sageContainer,
          onPrimaryContainer: const Color(0xFF1F3329),
          secondary: Brand.slate,
          onSecondary: Colors.white,
          secondaryContainer: Brand.slateContainer,
          onSecondaryContainer: const Color(0xFF1F3248),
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

  final base = ThemeData(colorScheme: scheme, useMaterial3: true, fontFamily: sansFamily);
  final text = base.textTheme;
  final textTheme = text.copyWith(
    headlineMedium: text.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
    headlineSmall: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
    titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
    titleMedium: text.titleMedium?.copyWith(fontSize: 17, fontWeight: FontWeight.w600),
    titleSmall: text.titleSmall?.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
    bodyLarge: text.bodyLarge?.copyWith(fontSize: 17),
    bodyMedium: text.bodyMedium?.copyWith(fontSize: 16),
    bodySmall: text.bodySmall?.copyWith(fontSize: 14, color: scheme.onSurfaceVariant),
    labelLarge: text.labelLarge?.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
    labelMedium: text.labelMedium?.copyWith(fontSize: 14),
    labelSmall: text.labelSmall?.copyWith(fontSize: 13),
  );

  const buttonSize = Size(64, 56);
  const buttonText = TextStyle(fontFamily: sansFamily, fontSize: 17, fontWeight: FontWeight.w600);
  final rounded = RoundedRectangleBorder(borderRadius: BorderRadius.circular(20));
  return base.copyWith(
    extensions: [dark ? Palette.dark : (colorful ? Palette.colorful : Palette.light)],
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
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: buttonSize, textStyle: buttonText),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: buttonSize,
        textStyle: buttonText,
        backgroundColor: cardColor,
        side: BorderSide(color: border, width: 1.5),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: const Size(48, 48), textStyle: textTheme.labelLarge),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
      elevation: 2,
      extendedTextStyle: buttonText,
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
      backgroundColor: cardColor,
      indicatorColor: scheme.primaryContainer,
      selectedLabelTextStyle: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: scheme.onSurface),
      unselectedLabelTextStyle: TextStyle(fontSize: 15, color: scheme.onSurface),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      filled: true,
      fillColor: cardColor,
    ),
    // Tarjetas blancas, planas y con un borde fino, como en el diseño.
    cardTheme: CardThemeData(
      clipBehavior: Clip.antiAlias,
      color: cardColor,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: rounded.copyWith(side: BorderSide(color: border)),
    ),
    listTileTheme: ListTileThemeData(
      minVerticalPadding: 12,
      titleTextStyle: textTheme.bodyLarge?.copyWith(color: scheme.onSurface),
      subtitleTextStyle: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
    ),
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(),
      side: BorderSide(color: border),
      labelStyle: textTheme.bodyMedium,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        minimumSize: const Size(48, 52),
        textStyle: buttonText,
        backgroundColor: cardColor,
        selectedBackgroundColor: scheme.primary,
        selectedForegroundColor: scheme.onPrimary,
        side: BorderSide(color: border, width: 1.5),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: dark ? scheme.surfaceContainerHigh : Brand.block,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: dark ? scheme.surfaceContainerHigh : Brand.block,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    ),
    tabBarTheme: TabBarThemeData(
      labelStyle: textTheme.titleSmall,
      unselectedLabelStyle: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w500),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      contentTextStyle: textTheme.bodyLarge?.copyWith(color: scheme.onInverseSurface),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    badgeTheme: const BadgeThemeData(backgroundColor: Brand.accent, textColor: Colors.white),
    dividerTheme: DividerThemeData(color: border, space: 1),
  );
}
