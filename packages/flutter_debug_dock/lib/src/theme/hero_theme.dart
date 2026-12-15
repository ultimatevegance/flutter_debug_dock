import 'package:flutter/widgets.dart';

import 'hero_color_scheme.dart';
import 'hero_tokens.dart';

/// Complete design theme passed down inside DebugKit's isolated overlay tree.
@immutable
class HeroThemeData {
  /// Creates a [HeroThemeData] for the given [colors].
  const HeroThemeData({required this.colors});

  /// Dark "Obsidian Glass" theme.
  factory HeroThemeData.dark() => HeroThemeData(colors: HeroColorScheme.dark());

  /// Light "Frosted Daylight" theme.
  factory HeroThemeData.light() =>
      HeroThemeData(colors: HeroColorScheme.light());

  /// Resolves a theme matching [brightness].
  factory HeroThemeData.fromBrightness(Brightness brightness) {
    return brightness == Brightness.dark
        ? HeroThemeData.dark()
        : HeroThemeData.light();
  }

  /// Active semantic color palette.
  final HeroColorScheme colors;

  /// Whether the active theme is dark mode.
  bool get isDark => colors.brightness == Brightness.dark;

  TextStyle get titleLg => TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
    color: colors.foreground,
  );

  TextStyle get titleSm => TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.15,
    color: colors.foreground,
  );

  TextStyle get bodyMd => TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.35,
    color: colors.foreground,
  );

  TextStyle get bodySm => TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.35,
    color: colors.foregroundMuted,
  );

  TextStyle get labelXs => TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
    color: colors.foregroundMuted,
  );

  TextStyle get metricValue => HeroTokens.monoStyle(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: colors.foreground,
  );

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is HeroThemeData && other.colors == colors;
  }

  @override
  int get hashCode => colors.hashCode;
}

/// Provides [HeroThemeData] to widgets inside DebugKit without reading or
/// mutating the host application's Material theme.
class HeroThemeScope extends InheritedWidget {
  /// Creates a theme scope providing [data] to [child].
  const HeroThemeScope({super.key, required this.data, required super.child});

  /// Active HeroUI theme data.
  final HeroThemeData data;

  /// Returns the nearest [HeroThemeData], defaulting to dark theme if absent.
  static HeroThemeData of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<HeroThemeScope>();
    return scope?.data ?? HeroThemeData.dark();
  }

  @override
  bool updateShouldNotify(HeroThemeScope oldWidget) => data != oldWidget.data;
}
