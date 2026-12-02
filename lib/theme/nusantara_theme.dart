import 'package:flutter/material.dart';

class NusantaraColors {
  static const skyDeep = Color(0xFF1E88E5);
  static const skyMid = Color(0xFF64B5F6);
  static const skyHorizon = Color(0xFF90CAF9);
  static const mapOceanBase = Color(0xFF089CC0);
  static const mapOceanDeep = Color(0xFF0B9BBE);

  static const woodBase = Color(0xFF7C4422);
  static const woodHighlight = Color(0xFFA35E31);
  static const woodBorderDark = Color(0xFF4A2511);
  static const woodInnerBevel = Color(0xFFE6C288);
  static const inkOutline = Color(0xFF1F140E);

  static const parchmentBg = Color(0xFFF5E6CA);
  static const parchmentLight = Color(0xFFF8E7C0);
  static const parchmentEdge = Color(0xFFEBD09C);
  static const parchmentMuted = Color(0xFFEAD2AC);

  static const ribbonRed = Color(0xFFC62828);
  static const ribbonRedLight = Color(0xFFEF4444);
  static const ribbonRedDark = Color(0xFF8E1B1B);

  static const obsidianPanel = Color(0xFF1E1713);
  static const obsidianSurface = Color(0xFF2C211B);
  static const obsidianShimmer = Color(0xFF3D2E25);

  static const goldPrimary = Color(0xFFF59E0B);
  static const goldBright = Color(0xFFFFD54F);
  static const goldDarkLip = Color(0xFF92400E);

  static const crimsonToraja = Color(0xFFC62828);
  static const emeraldGrass = Color(0xFF2E7D32);
  static const emeraldBright = Color(0xFF4CAF50);

  static const textOnDark = Color(0xFFFFF3E0);
  static const textSubtleOnDark = Color(0xFFE6CCB2);
  static const textOnParchment = Color(0xFF1F140E);
  static const textMutedOnParchment = Color(0xFF5C3A21);

  static const hudTouchBg = Color(0x8F19191E);
}

/// True luminance grayscale matrix (preserves artwork texture for locked cards).
const ColorFilter grayscaleMatrixFilter = ColorFilter.matrix(<double>[
  0.2126, 0.7152, 0.0722, 0, 0,
  0.2126, 0.7152, 0.0722, 0, 0,
  0.2126, 0.7152, 0.0722, 0, 0,
  0,      0,      0,      1, 0,
]);

class NusantaraTheme {
  static const String bodyFontFamily = 'PlusJakartaSans';
  static const String displayFontFamily = 'Fredoka';

  static ThemeData build() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: bodyFontFamily,
      colorScheme: ColorScheme.fromSeed(
        seedColor: NusantaraColors.goldPrimary,
        brightness: Brightness.dark,
        surface: NusantaraColors.obsidianPanel,
        primary: NusantaraColors.goldPrimary,
        secondary: NusantaraColors.emeraldBright,
        error: NusantaraColors.crimsonToraja,
      ),
      scaffoldBackgroundColor: NusantaraColors.obsidianPanel,
    );

    final textTheme = base.textTheme.apply(
      fontFamily: bodyFontFamily,
      bodyColor: NusantaraColors.textOnDark,
      displayColor: NusantaraColors.textOnDark,
    );

    return base.copyWith(
      textTheme: textTheme,
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: NusantaraColors.woodBorderDark,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: NusantaraColors.textOnDark,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: NusantaraColors.goldBright, width: 1.5),
        ),
      ),
    );
  }

  static TextStyle displayTitle({
    double size = 22,
    Color color = NusantaraColors.goldBright,
  }) {
    return TextStyle(
      fontFamily: displayFontFamily,
      fontSize: size,
      fontWeight: FontWeight.w700,
      color: color,
      shadows: const [
        Shadow(
          color: NusantaraColors.inkOutline,
          offset: Offset(0, 2),
          blurRadius: 2,
        ),
      ],
    );
  }

  static TextStyle tabularNumber({
    double size = 14,
    FontWeight weight = FontWeight.w800,
    Color color = NusantaraColors.textOnDark,
    bool withShadow = false,
  }) {
    return TextStyle(
      fontFamily: bodyFontFamily,
      fontSize: size,
      fontWeight: weight,
      color: color,
      fontFeatures: const [FontFeature.tabularFigures()],
      shadows: withShadow
          ? const [
              Shadow(
                color: NusantaraColors.inkOutline,
                offset: Offset(0, 1.5),
                blurRadius: 1,
              ),
            ]
          : null,
    );
  }
}
