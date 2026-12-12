import 'package:material_ui/material_ui.dart';

/// Paleta: papel cálido, tinta y un verde profundo
/// como acento. Los nombres van en serif (Fraunces) y el resto en
/// Instrument Sans.
abstract final class AppTheme {
  static const _displayFont = 'Fraunces';
  static const _bodyFont = 'InstrumentSans';

  static ThemeData light() => _build(
        brightness: Brightness.light,
        background: const Color(0xFFF5F1EA),
        surface: const Color(0xFFFCFAF6),
        ink: const Color(0xFF1C1A17),
        muted: const Color(0xFF6B655C),
        line: const Color(0xFFE4DDD1),
        accent: const Color(0xFF0F5E57),
        accentSoft: const Color(0xFFDCEAE5),
      );

  static ThemeData dark() => _build(
        brightness: Brightness.dark,
        background: const Color(0xFF12110F),
        surface: const Color(0xFF1C1B18),
        ink: const Color(0xFFEDE7DC),
        muted: const Color(0xFF9C958A),
        line: const Color(0xFF2E2C28),
        accent: const Color(0xFF7CC8BA),
        accentSoft: const Color(0xFF1F3532),
      );

  static ThemeData _build({
    required Brightness brightness,
    required Color background,
    required Color surface,
    required Color ink,
    required Color muted,
    required Color line,
    required Color accent,
    required Color accentSoft,
  }) {
    final colors = ColorScheme.fromSeed(
      seedColor: accent,
      brightness: brightness,
    ).copyWith(
      primary: accent,
      onPrimary: brightness == Brightness.light ? Colors.white : background,
      primaryContainer: accentSoft,
      onPrimaryContainer: ink,
      surface: background,
      onSurface: ink,
      onSurfaceVariant: muted,
      surfaceContainerLowest: surface,
      surfaceContainerLow: surface,
      surfaceContainer: Color.lerp(background, line, 0.35),
      surfaceContainerHighest: Color.lerp(background, line, 0.7),
      outline: muted,
      outlineVariant: line,
    );

    final base = ThemeData(
      colorScheme: colors,
      brightness: brightness,
      fontFamily: _bodyFont,
      scaffoldBackgroundColor: background,
    );

    final text = base.textTheme;
    TextStyle display(TextStyle? s, double size, {FontWeight w = FontWeight.w600}) =>
        (s ?? const TextStyle()).copyWith(
          fontFamily: _displayFont,
          fontSize: size,
          fontWeight: w,
          letterSpacing: -0.5,
          height: 1.1,
          color: ink,
        );

    return base.copyWith(
      textTheme: text.copyWith(
        displaySmall: display(text.displaySmall, 34),
        headlineMedium: display(text.headlineMedium, 30),
        headlineSmall: display(text.headlineSmall, 24),
        titleLarge: display(text.titleLarge, 20, w: FontWeight.w500),
        titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        labelSmall: text.labelSmall?.copyWith(
          letterSpacing: 1.1,
          fontWeight: FontWeight.w600,
          color: muted,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        foregroundColor: ink,
        titleTextStyle: display(text.titleLarge, 18, w: FontWeight.w500),
      ),
      dividerTheme: DividerThemeData(color: line, space: 1, thickness: 1),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: ink,
        contentTextStyle: TextStyle(fontFamily: _bodyFont, color: background),
        actionTextColor: brightness == Brightness.light ? accentSoft : accent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        hintStyle: TextStyle(color: muted),
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: accent, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(
            fontFamily: _bodyFont,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: accent),
    );
  }
}
