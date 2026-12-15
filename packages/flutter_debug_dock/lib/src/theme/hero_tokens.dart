import 'package:flutter/widgets.dart';

/// Shared geometry, spacing, and motion tokens aligned to a 4px rhythm.
abstract final class HeroTokens {
  static const double space1 = 4.0;
  static const double space2 = 8.0;
  static const double space3 = 12.0;
  static const double space4 = 16.0;
  static const double space5 = 20.0;
  static const double space6 = 24.0;

  static const double radiusSm = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;
  static const double radiusXl = 22.0;
  static const double radiusPill = 999.0;

  static const double blurSigma = 20.0;

  /// Tabular numeric font feature for flicker-free FPS, timings, and bytes.
  static const List<FontFeature> tabularFigures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  /// Monospace font fallback stack across Apple, Android, and desktop targets.
  static const List<String> monoFontFallback = <String>[
    'SF Mono',
    'Menlo',
    'JetBrains Mono',
    'Roboto Mono',
    'monospace',
  ];

  /// Helper to create a crisp monospace [TextStyle].
  static TextStyle monoStyle({
    double fontSize = 12,
    FontWeight fontWeight = FontWeight.w500,
    Color? color,
    double? height,
  }) {
    return TextStyle(
      fontFamily: 'SF Mono',
      fontFamilyFallback: monoFontFallback,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      fontFeatures: tabularFigures,
    );
  }
}

/// Custom cubic curves and durations following tactile design-engineering
/// principles (fast ease-out, responsive press, smooth drawer settle).
abstract final class HeroMotion {
  static const Curve easeOut = Cubic(0.23, 1.0, 0.32, 1.0);
  static const Curve easeInOut = Cubic(0.77, 0.0, 0.175, 1.0);
  static const Curve drawer = Cubic(0.32, 0.72, 0.0, 1.0);

  static const Duration press = Duration(milliseconds: 140);
  static const Duration micro = Duration(milliseconds: 180);
  static const Duration panel = Duration(milliseconds: 240);
  static const Duration sheet = Duration(milliseconds: 300);
}
