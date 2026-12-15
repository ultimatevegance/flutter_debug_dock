import 'package:flutter/widgets.dart';

/// Semantic color tokens inspired by HeroUI (NextUI) for both Dark
/// ("Obsidian Glass") and Light ("Frosted Daylight") debug themes.
@immutable
class HeroColorScheme {
  /// Creates a semantic HeroUI color palette.
  const HeroColorScheme({
    required this.brightness,
    required this.background,
    required this.glassSurface,
    required this.content1,
    required this.content2,
    required this.content3,
    required this.content4,
    required this.foreground,
    required this.foregroundMuted,
    required this.foregroundSubtle,
    required this.divider,
    required this.borderFocus,
    required this.primary,
    required this.primaryForeground,
    required this.secondary,
    required this.success,
    required this.warning,
    required this.danger,
  });

  /// High-contrast dark palette optimized for developer tooling overlays.
  factory HeroColorScheme.dark() {
    return HeroColorScheme(
      brightness: Brightness.dark,
      background: const Color(0xFF09090B),
      glassSurface: const Color(0xFF0F1014).withValues(alpha: 0.84),
      content1: const Color(0xFF18181B),
      content2: const Color(0xFF27272A),
      content3: const Color(0xFF3F3F46),
      content4: const Color(0xFF52525B),
      foreground: const Color(0xFFFAFAFA),
      foregroundMuted: const Color(0xFFA1A1AA),
      foregroundSubtle: const Color(0xFF71717A),
      divider: const Color(0xFFFFFFFF).withValues(alpha: 0.09),
      borderFocus: const Color(0xFF006FEE),
      primary: const Color(0xFF006FEE),
      primaryForeground: const Color(0xFFFFFFFF),
      secondary: const Color(0xFF9353D3),
      success: const Color(0xFF17C964),
      warning: const Color(0xFFF5A524),
      danger: const Color(0xFFF31260),
    );
  }

  /// Clean frosted light palette with crisp 1px zinc borders.
  factory HeroColorScheme.light() {
    return HeroColorScheme(
      brightness: Brightness.light,
      background: const Color(0xFFF4F4F5),
      glassSurface: const Color(0xFFFFFFFF).withValues(alpha: 0.88),
      content1: const Color(0xFFFFFFFF),
      content2: const Color(0xFFF4F4F5),
      content3: const Color(0xFFE4E4E7),
      content4: const Color(0xFFD4D4D8),
      foreground: const Color(0xFF18181B),
      foregroundMuted: const Color(0xFF52525B),
      foregroundSubtle: const Color(0xFF71717A),
      divider: const Color(0xFF000000).withValues(alpha: 0.08),
      borderFocus: const Color(0xFF006FEE),
      primary: const Color(0xFF006FEE),
      primaryForeground: const Color(0xFFFFFFFF),
      secondary: const Color(0xFF7828C8),
      success: const Color(0xFF12A150),
      warning: const Color(0xFFC4841D),
      danger: const Color(0xFFF31260),
    );
  }

  /// Active theme brightness.
  final Brightness brightness;

  /// Root canvas/backdrop base color.
  final Color background;

  /// Translucent shell surface used behind frosted glass panels.
  final Color glassSurface;

  /// Primary elevated card surface.
  final Color content1;

  /// Secondary recessed surface (search bars, segmented tracks, sub-cards).
  final Color content2;

  /// Tertiary interactive surface (pressed/hover fills).
  final Color content3;

  /// Strong neutral surface (switches, sliders, thumb handles).
  final Color content4;

  /// High-contrast primary text and icon color.
  final Color foreground;

  /// Secondary descriptive text color.
  final Color foregroundMuted;

  /// Subtle metadata and timestamp text color.
  final Color foregroundSubtle;

  /// 1px hairline border color.
  final Color divider;

  /// Focus ring accent color.
  final Color borderFocus;

  /// HeroUI primary electric blue (`#006FEE`).
  final Color primary;

  /// Text color placed on top of [primary].
  final Color primaryForeground;

  /// Secondary violet accent (`#7828C8` / `#9353D3`).
  final Color secondary;

  /// Success emerald accent (`#17C964`).
  final Color success;

  /// Warning amber accent (`#F5A524`).
  final Color warning;

  /// Danger crimson accent (`#F31260`).
  final Color danger;

  /// Soft translucent fill derived from any accent [color].
  Color softTint(Color color) {
    final alpha = brightness == Brightness.dark ? 0.18 : 0.12;
    return color.withValues(alpha: alpha);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is HeroColorScheme &&
            other.brightness == brightness &&
            other.background == background &&
            other.primary == primary;
  }

  @override
  int get hashCode => Object.hash(brightness, background, primary);
}
