import 'package:flutter/material.dart';

/// Palette historique de l'application.
///
/// Les noms sont conservés pour ne pas casser le code existant, mais les
/// valeurs suivent désormais la direction « carnet comptable chaleureux » :
/// papier ivoire, encre brune, terracotta, forêt, brique et ocre.
class AppColors {
  static const primary = Color(0xFFB4502A); // terracotta
  static const secondary = Color(0xFF2E6B4F); // forêt
  static const accent = Color(0xFFB07C22); // ocre
  static const success = Color(0xFF2E6B4F);
  static const warning = Color(0xFFB07C22);
  static const danger = Color(0xFFB04434);
  static const background = Color(0xFF17140F);
  static const surface = Color(0xFF211C15);
  static const textLight = Color(0xFFF4ECDD);
  static const onSurfaceLight = Color(0xFF241F18);
  static const backgroundLight = Color(0xFFF7F1E6);
  static const surfaceLight = Color(0xFFFFFBF3);
  static const borderLight = Color(0xFFE2D7C4);
  static const borderDark = Color(0xFF352D22);
}

class AppRadius {
  static const sm = 10.0;
  static const md = 16.0;
  static const lg = 20.0;
  static const xl = 26.0;
}

/// Couleurs sémantiques du carnet, accessibles via `context.palette`.
///
/// Un [ThemeExtension] permet de garder les mêmes noms dans les widgets tout
/// en adaptant finement les teintes au mode clair ou sombre.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.paper,
    required this.paperDeep,
    required this.card,
    required this.ink,
    required this.ink2,
    required this.ink3,
    required this.rule,
    required this.ruleStrong,
    required this.accent,
    required this.accentInk,
    required this.accentSoft,
    required this.onAccent,
    required this.forest,
    required this.forestSoft,
    required this.brick,
    required this.brickSoft,
    required this.ochre,
    required this.ochreSoft,
    required this.shadow,
  });

  final Color paper;
  final Color paperDeep;
  final Color card;
  final Color ink;
  final Color ink2;
  final Color ink3;
  final Color rule;
  final Color ruleStrong;
  final Color accent;
  final Color accentInk;
  final Color accentSoft;
  final Color onAccent;
  final Color forest;
  final Color forestSoft;
  final Color brick;
  final Color brickSoft;
  final Color ochre;
  final Color ochreSoft;
  final Color shadow;

  static const light = AppPalette(
    paper: Color(0xFFF7F1E6),
    paperDeep: Color(0xFFEFE6D5),
    card: Color(0xFFFFFBF3),
    ink: Color(0xFF241F18),
    ink2: Color(0xFF5E5648),
    ink3: Color(0xFF6F6556),
    rule: Color(0xFFE2D7C4),
    ruleStrong: Color(0xFFD2C2A9),
    accent: Color(0xFFB4502A),
    accentInk: Color(0xFF8F3A1B),
    accentSoft: Color(0xFFF4DED2),
    onAccent: Color(0xFFFFF8EF),
    forest: Color(0xFF2E6B4F),
    forestSoft: Color(0xFFE2EDE6),
    brick: Color(0xFFB04434),
    brickSoft: Color(0xFFF7E2DC),
    ochre: Color(0xFFB07C22),
    ochreSoft: Color(0xFFF7ECD4),
    shadow: Color(0x0A241F18),
  );

  static const dark = AppPalette(
    paper: Color(0xFF17140F),
    paperDeep: Color(0xFF201B14),
    card: Color(0xFF211C15),
    ink: Color(0xFFF4ECDD),
    ink2: Color(0xFFBCB19E),
    ink3: Color(0xFF9D937F),
    rule: Color(0xFF352D22),
    ruleStrong: Color(0xFF473B2C),
    accent: Color(0xFFE28B60),
    accentInk: Color(0xFFF2A983),
    accentSoft: Color(0xFF3A2419),
    onAccent: Color(0xFF1B120C),
    forest: Color(0xFF7FBE9B),
    forestSoft: Color(0xFF1E3228),
    brick: Color(0xFFE28B7A),
    brickSoft: Color(0xFF3A211D),
    ochre: Color(0xFFDDB06A),
    ochreSoft: Color(0xFF352914),
    shadow: Color(0x2E000000),
  );

  @override
  AppPalette copyWith({
    Color? paper,
    Color? paperDeep,
    Color? card,
    Color? ink,
    Color? ink2,
    Color? ink3,
    Color? rule,
    Color? ruleStrong,
    Color? accent,
    Color? accentInk,
    Color? accentSoft,
    Color? onAccent,
    Color? forest,
    Color? forestSoft,
    Color? brick,
    Color? brickSoft,
    Color? ochre,
    Color? ochreSoft,
    Color? shadow,
  }) {
    return AppPalette(
      paper: paper ?? this.paper,
      paperDeep: paperDeep ?? this.paperDeep,
      card: card ?? this.card,
      ink: ink ?? this.ink,
      ink2: ink2 ?? this.ink2,
      ink3: ink3 ?? this.ink3,
      rule: rule ?? this.rule,
      ruleStrong: ruleStrong ?? this.ruleStrong,
      accent: accent ?? this.accent,
      accentInk: accentInk ?? this.accentInk,
      accentSoft: accentSoft ?? this.accentSoft,
      onAccent: onAccent ?? this.onAccent,
      forest: forest ?? this.forest,
      forestSoft: forestSoft ?? this.forestSoft,
      brick: brick ?? this.brick,
      brickSoft: brickSoft ?? this.brickSoft,
      ochre: ochre ?? this.ochre,
      ochreSoft: ochreSoft ?? this.ochreSoft,
      shadow: shadow ?? this.shadow,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      paper: Color.lerp(paper, other.paper, t)!,
      paperDeep: Color.lerp(paperDeep, other.paperDeep, t)!,
      card: Color.lerp(card, other.card, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      ink2: Color.lerp(ink2, other.ink2, t)!,
      ink3: Color.lerp(ink3, other.ink3, t)!,
      rule: Color.lerp(rule, other.rule, t)!,
      ruleStrong: Color.lerp(ruleStrong, other.ruleStrong, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentInk: Color.lerp(accentInk, other.accentInk, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      forest: Color.lerp(forest, other.forest, t)!,
      forestSoft: Color.lerp(forestSoft, other.forestSoft, t)!,
      brick: Color.lerp(brick, other.brick, t)!,
      brickSoft: Color.lerp(brickSoft, other.brickSoft, t)!,
      ochre: Color.lerp(ochre, other.ochre, t)!,
      ochreSoft: Color.lerp(ochreSoft, other.ochreSoft, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
    );
  }
}

/// Accès direct à la palette chaude depuis n'importe quel widget.
extension AppPaletteContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}

class AppTheme {
  AppTheme._();

  static TextStyle _serif({
    required double size,
    FontWeight weight = FontWeight.w600,
    Color? color,
    double height = 1.06,
    double letterSpacing = -0.5,
    FontStyle style = FontStyle.normal,
  }) {
    return TextStyle(
      fontFamily: 'Fraunces',
      fontFamilyFallback: const ['Noto Naskh Arabic', 'serif'],
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
      fontStyle: style,
    );
  }

  static TextStyle _sans({
    required double size,
    FontWeight weight = FontWeight.w500,
    Color? color,
    double height = 1.45,
    double letterSpacing = 0,
  }) {
    return TextStyle(
      fontFamily: 'Manrope',
      fontFamilyFallback: const ['Noto Sans Arabic', 'sans-serif'],
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextTheme _textTheme(AppPalette palette) {
    final ink = palette.ink;
    return TextTheme(
      displayLarge: _serif(size: 46, color: ink, letterSpacing: -1.6),
      displayMedium: _serif(size: 38, color: ink, letterSpacing: -1.3),
      displaySmall: _serif(size: 32, color: ink, letterSpacing: -1.0),
      headlineLarge: _serif(size: 33, color: ink, letterSpacing: -0.9),
      headlineMedium: _serif(size: 29, color: ink, letterSpacing: -0.8),
      headlineSmall: _serif(size: 24, color: ink, letterSpacing: -0.6),
      titleLarge: _serif(size: 19, color: ink, letterSpacing: -0.35),
      titleMedium: _sans(
        size: 15,
        weight: FontWeight.w700,
        color: ink,
        height: 1.3,
        letterSpacing: -0.1,
      ),
      titleSmall: _sans(
        size: 13.5,
        weight: FontWeight.w700,
        color: ink,
        height: 1.3,
      ),
      bodyLarge: _sans(size: 15, color: ink, height: 1.5),
      bodyMedium: _sans(size: 13, color: ink, height: 1.45),
      bodySmall: _sans(size: 11.5, color: palette.ink3, height: 1.4),
      labelLarge: _sans(
        size: 13,
        weight: FontWeight.w800,
        color: ink,
        height: 1.2,
        letterSpacing: 0.1,
      ),
      labelMedium: _sans(
        size: 11,
        weight: FontWeight.w800,
        color: palette.ink3,
        height: 1.2,
        letterSpacing: 0.8,
      ),
      labelSmall: _sans(
        size: 10,
        weight: FontWeight.w800,
        color: palette.ink3,
        height: 1.2,
        letterSpacing: 1.1,
      ),
    );
  }

  static ThemeData _base(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final palette = isDark ? AppPalette.dark : AppPalette.light;
    final textTheme = _textTheme(palette);

    final colorScheme = ColorScheme.fromSeed(
      seedColor: palette.accent,
      brightness: brightness,
    ).copyWith(
      primary: palette.accent,
      onPrimary: palette.onAccent,
      primaryContainer: palette.accentSoft,
      onPrimaryContainer: palette.accentInk,
      secondary: palette.forest,
      onSecondary: palette.onAccent,
      secondaryContainer: palette.forestSoft,
      onSecondaryContainer: palette.forest,
      tertiary: palette.ochre,
      onTertiary: palette.onAccent,
      tertiaryContainer: palette.ochreSoft,
      onTertiaryContainer: palette.ochre,
      error: palette.brick,
      onError: palette.onAccent,
      errorContainer: palette.brickSoft,
      onErrorContainer: palette.brick,
      surface: palette.card,
      onSurface: palette.ink,
      surfaceContainerLowest: palette.card,
      surfaceContainerLow: palette.card,
      surfaceContainer: palette.paper,
      surfaceContainerHigh: palette.paperDeep,
      surfaceContainerHighest: palette.paperDeep,
      onSurfaceVariant: palette.ink2,
      outline: palette.ruleStrong,
      outlineVariant: palette.rule,
      shadow: palette.shadow,
      scrim: palette.ink,
      inverseSurface: palette.ink,
      onInverseSurface: palette.paper,
      inversePrimary: palette.accentSoft,
      surfaceTint: Colors.transparent,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.paper,
      canvasColor: palette.paper,
      textTheme: textTheme,
      primaryColor: palette.accent,
      dividerColor: palette.rule,
      disabledColor: palette.ink3.withValues(alpha: 0.4),
      extensions: [palette],
    );

    final primaryButtonStyle = FilledButton.styleFrom(
      backgroundColor: palette.accent,
      foregroundColor: palette.onAccent,
      disabledBackgroundColor: palette.rule,
      disabledForegroundColor: palette.ink3,
      elevation: 0,
      minimumSize: const Size(64, 52),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md - 1),
      ),
      textStyle: _sans(
        size: 13,
        weight: FontWeight.w800,
        color: palette.onAccent,
        height: 1.2,
        letterSpacing: 0.1,
      ),
    );

    return base.copyWith(
      appBarTheme: AppBarTheme(
        backgroundColor: palette.paper,
        surfaceTintColor: Colors.transparent,
        foregroundColor: palette.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        toolbarHeight: 62,
        titleSpacing: 8,
        iconTheme: IconThemeData(color: palette.ink2, size: 21),
        actionsIconTheme: IconThemeData(color: palette.ink2, size: 22),
        titleTextStyle: _serif(
          size: 19,
          color: palette.ink,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: palette.card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg - 2),
          side: BorderSide(color: palette.rule),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          side: BorderSide(color: palette.rule),
        ),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: palette.ink2,
          height: 1.5,
        ),
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.card,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: palette.card,
        elevation: 0,
        modalElevation: 0,
        showDragHandle: true,
        dragHandleColor: palette.ruleStrong,
        dragHandleSize: const Size(36, 4),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
        ),
        modalBarrierColor: palette.ink.withValues(alpha: 0.32),
        clipBehavior: Clip.antiAlias,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: palette.ink,
        contentTextStyle: _sans(
          size: 13,
          weight: FontWeight.w600,
          color: palette.paper,
        ),
        actionTextColor: palette.accentSoft,
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        insetPadding: const EdgeInsets.all(12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md - 2),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.card,
        isDense: false,
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
        hintStyle: _sans(size: 13, color: palette.ink3.withValues(alpha: 0.8)),
        labelStyle: _sans(size: 13, color: palette.ink3),
        floatingLabelStyle: _sans(
          size: 12,
          weight: FontWeight.w700,
          color: palette.accent,
          letterSpacing: 0.2,
        ),
        prefixIconColor: palette.ink3,
        suffixIconColor: palette.ink3,
        iconColor: palette.ink3,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md - 2),
          borderSide: BorderSide(color: palette.rule),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md - 2),
          borderSide: BorderSide(color: palette.rule),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md - 2),
          borderSide: BorderSide(color: palette.accent, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md - 2),
          borderSide: BorderSide(color: palette.brick, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md - 2),
          borderSide: BorderSide(color: palette.brick, width: 1.4),
        ),
        errorStyle: _sans(size: 11.5, color: palette.brick),
      ),
      filledButtonTheme: FilledButtonThemeData(style: primaryButtonStyle),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: palette.accent,
          foregroundColor: palette.onAccent,
          disabledBackgroundColor: palette.rule,
          disabledForegroundColor: palette.ink3,
          elevation: 0,
          shadowColor: Colors.transparent,
          minimumSize: const Size(64, 52),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md - 1),
          ),
          textStyle: _sans(
            size: 13,
            weight: FontWeight.w800,
            color: palette.onAccent,
            height: 1.2,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: palette.ink,
          side: BorderSide(color: palette.ruleStrong),
          minimumSize: const Size(64, 50),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md - 2),
          ),
          textStyle: _sans(
            size: 13,
            weight: FontWeight.w800,
            color: palette.ink,
            height: 1.2,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: palette.accent,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          textStyle: _sans(
            size: 12.5,
            weight: FontWeight.w800,
            color: palette.accent,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStatePropertyAll(palette.ink2),
          overlayColor: WidgetStatePropertyAll(
            palette.accent.withValues(alpha: 0.08),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: palette.card,
        selectedColor: palette.ink,
        disabledColor: palette.paperDeep,
        labelStyle: _sans(
          size: 12,
          weight: FontWeight.w700,
          color: palette.ink2,
        ),
        secondaryLabelStyle: _sans(
          size: 12,
          weight: FontWeight.w800,
          color: palette.paper,
        ),
        side: BorderSide(color: palette.rule),
        shape: const StadiumBorder(),
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return palette.card;
          return palette.card;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return palette.paperDeep;
          }
          if (states.contains(WidgetState.selected)) return palette.accent;
          return palette.ruleStrong;
        }),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
        overlayColor: WidgetStatePropertyAll(
          palette.accent.withValues(alpha: 0.1),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: palette.accent,
        linearTrackColor: palette.paperDeep,
        circularTrackColor: palette.paperDeep,
        linearMinHeight: 5,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: palette.card,
        surfaceTintColor: Colors.transparent,
        elevation: 2,
        shadowColor: palette.shadow,
        textStyle: _sans(size: 13, color: palette.ink),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(color: palette.rule),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: palette.ink2,
        textColor: palette.ink,
        titleTextStyle: _sans(
          size: 14,
          weight: FontWeight.w600,
          color: palette.ink,
        ),
        subtitleTextStyle: _sans(size: 11.5, color: palette.ink3),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
      dividerTheme: DividerThemeData(
        color: palette.rule,
        thickness: 1,
        space: 1,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: palette.accent,
        foregroundColor: palette.onAccent,
        elevation: 2,
        focusElevation: 2,
        hoverElevation: 2,
        highlightElevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        extendedTextStyle: _sans(
          size: 13,
          weight: FontWeight.w800,
          color: palette.onAccent,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: palette.accentSoft,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return _sans(
            size: 11,
            weight: FontWeight.w800,
            color: selected ? palette.accent : palette.ink3,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? palette.accent : palette.ink3,
            size: 22,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: palette.card,
        indicatorColor: palette.accentSoft,
        selectedIconTheme: IconThemeData(color: palette.accent, size: 22),
        unselectedIconTheme: IconThemeData(color: palette.ink3, size: 22),
        selectedLabelTextStyle: _sans(
          size: 11,
          weight: FontWeight.w800,
          color: palette.accent,
        ),
        unselectedLabelTextStyle: _sans(
          size: 11,
          weight: FontWeight.w700,
          color: palette.ink3,
        ),
      ),
      iconTheme: IconThemeData(color: palette.ink2, size: 22),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: palette.accent,
        selectionColor: palette.accentSoft,
        selectionHandleColor: palette.accent,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: palette.ink,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        textStyle: _sans(
          size: 11.5,
          weight: FontWeight.w600,
          color: palette.paper,
        ),
      ),
    );
  }

  static final ThemeData lightTheme = _base(Brightness.light);
  static final ThemeData darkTheme = _base(Brightness.dark);
}
