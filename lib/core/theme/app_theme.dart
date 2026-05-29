import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// MindGrid colour tokens — an "Ember & Jade" palette: warm sunset accents
/// over deep warm-obsidian (dark) / soft ivory (light) surfaces. Kept in one
/// place so the whole app can be re-skinned from here.
abstract final class AppColors {
  // Brand accents — warm sunset + a single cool jade for "smart"/success cues.
  static const ember = Color(0xFFFF6B4A); // primary — warm coral
  static const amber = Color(0xFFFFB347); // gradient companion — marigold
  static const rose = Color(0xFFFB6F92); // secondary — rose-pink
  static const jade = Color(0xFF2FD4A0); // tertiary — AI / success / solved
  static const gold = Color(0xFFFFC857); // highlights / achievements

  // Surface (light) — warm ivory, not cold blue-grey.
  static const lightBg = Color(0xFFFBF6EF);
  static const lightSurface = Color(0xFFFFFCF8);
  static const lightSurfaceAlt = Color(0xFFF3ECE2);
  static const lightOnSurface = Color(0xFF241E2B);
  static const lightOnSurfaceVar = Color(0xFF6E6577);
  static const lightOutline = Color(0xFFE4D9CB);

  // Surface (dark) — deep warm obsidian/plum, not cold navy.
  static const darkBg = Color(0xFF13101B);
  static const darkSurface = Color(0xFF1E1A29);
  static const darkSurfaceAlt = Color(0xFF2A2438);
  static const darkOnSurface = Color(0xFFF3EEF7);
  static const darkOnSurfaceVar = Color(0xFFA79DAE);
  static const darkOutline = Color(0xFF39324A);

  /// The signature gradient — a rose → ember → amber sunset. Used for the
  /// wordmark, hero CTA, logo and other "brand moment" surfaces.
  static const brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [rose, ember, amber],
  );

  // Tile palette — an ordered warm sunset spectrum (gold → orchid). Laid out
  // across the board it reads as one cohesive gradient rather than a random
  // rainbow. Tile k uses tilePalette[(k-1) % len].
  static const tilePalette = <Color>[
    Color(0xFFFFD06B), // gold
    Color(0xFFFFB347), // amber
    Color(0xFFFF9E54), // apricot
    Color(0xFFFF7E5F), // coral
    Color(0xFFFF6B6B), // warm red-coral
    Color(0xFFFB6F92), // rose
    Color(0xFFF45D9E), // magenta
    Color(0xFFD267C9), // orchid
  ];
}

abstract final class AppTheme {
  static ThemeData light() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.ember,
          brightness: Brightness.light,
          primary: AppColors.ember,
          secondary: AppColors.rose,
          tertiary: AppColors.jade,
          surface: AppColors.lightSurface,
        ).copyWith(
          onSurface: AppColors.lightOnSurface,
          onSurfaceVariant: AppColors.lightOnSurfaceVar,
          surfaceContainerHighest: AppColors.lightSurfaceAlt,
          outlineVariant: AppColors.lightOutline,
        );
    return _base(scheme, AppColors.lightBg);
  }

  static ThemeData dark() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.ember,
          brightness: Brightness.dark,
          primary: AppColors.ember,
          secondary: AppColors.rose,
          tertiary: AppColors.jade,
          surface: AppColors.darkSurface,
        ).copyWith(
          onSurface: AppColors.darkOnSurface,
          onSurfaceVariant: AppColors.darkOnSurfaceVar,
          surfaceContainerHighest: AppColors.darkSurfaceAlt,
          outlineVariant: AppColors.darkOutline,
        );
    return _base(scheme, AppColors.darkBg);
  }

  static ThemeData _base(ColorScheme scheme, Color scaffold) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffold,
      visualDensity: VisualDensity.adaptivePlatformDensity,
    );
    final textTheme = _textTheme(base.textTheme, scheme.onSurface);
    return base.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
        ),
        iconTheme: IconThemeData(color: scheme.onSurface),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          textStyle: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.onSurface,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          textStyle: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          textStyle: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: 0.5),
        thickness: 1,
        space: 1,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStatePropertyAll(scheme.onPrimary),
      ),
    );
  }

  /// Pairs a characterful display serif (Fraunces) for headings, the wordmark
  /// and large numerals with a clean geometric sans (Outfit) for UI/body —
  /// an intentional, editorial pairing that avoids generic UI defaults.
  static TextTheme _textTheme(TextTheme base, Color onSurface) {
    final body = GoogleFonts.outfitTextTheme(base);
    TextStyle? serif(TextStyle? s, {double letterSpacing = -0.5}) => s == null
        ? null
        : GoogleFonts.fraunces(
            textStyle: s,
            fontWeight: FontWeight.w600,
            letterSpacing: letterSpacing,
          );
    return body
        .copyWith(
          displayLarge: serif(body.displayLarge, letterSpacing: -1.5),
          displayMedium: serif(body.displayMedium, letterSpacing: -1.2),
          displaySmall: serif(body.displaySmall, letterSpacing: -1),
          headlineLarge: serif(body.headlineLarge, letterSpacing: -0.8),
          headlineMedium: serif(body.headlineMedium, letterSpacing: -0.5),
          headlineSmall: serif(body.headlineSmall, letterSpacing: -0.3),
          titleLarge: serif(body.titleLarge, letterSpacing: -0.3),
        )
        .apply(bodyColor: onSurface, displayColor: onSurface);
  }
}
