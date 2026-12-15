import 'dart:ui';

import 'package:material_ui/material_ui.dart' show Colors;
import 'package:flutter/widgets.dart';

import '../theme/hero_theme.dart';
import '../theme/hero_tokens.dart';
import 'hero_pressable.dart';

/// Frosted glass container combining [BackdropFilter] blur, translucent fill,
/// and a crisp 1px HeroUI hairline border.
class HeroGlassSurface extends StatelessWidget {
  /// Creates a frosted glass surface around [child].
  const HeroGlassSurface({
    super.key,
    required this.child,
    this.borderRadius = HeroTokens.radiusXl,
    this.padding,
    this.blurSigma = HeroTokens.blurSigma,
    this.backgroundColor,
    this.borderColor,
    this.shadows,
  });

  /// Content displayed inside the glass surface.
  final Widget child;

  /// Outer corner radius.
  final double borderRadius;

  /// Optional inner padding.
  final EdgeInsetsGeometry? padding;

  /// Gaussian blur sigma applied to the backdrop.
  final double blurSigma;

  /// Optional fill override; defaults to [HeroColorScheme.glassSurface].
  final Color? backgroundColor;

  /// Optional hairline border override; defaults to [HeroColorScheme.divider].
  final Color? borderColor;

  /// Optional elevation shadows.
  final List<BoxShadow>? shadows;

  @override
  Widget build(BuildContext context) {
    final theme = HeroThemeScope.of(context);
    final colors = theme.colors;
    final radius = BorderRadius.circular(borderRadius);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow:
            shadows ??
            <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(
                  alpha: theme.isDark ? 0.45 : 0.14,
                ),
                blurRadius: 28,
                offset: const Offset(0, 10),
              ),
            ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: backgroundColor ?? colors.glassSurface,
              borderRadius: radius,
              border: Border.all(
                color: borderColor ?? colors.divider,
                width: 1,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Elevated HeroUI card with hairline 1px border and optional tactile tap.
class HeroCard extends StatelessWidget {
  /// Creates a styled card surface.
  const HeroCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(HeroTokens.space3),
    this.borderRadius = HeroTokens.radiusLg,
    this.backgroundColor,
    this.borderColor,
    this.onTap,
    this.onLongPress,
  });

  /// Inner widget tree.
  final Widget child;

  /// Padding inside the card.
  final EdgeInsetsGeometry padding;

  /// Corner radius.
  final double borderRadius;

  /// Optional background color override; defaults to `content1`.
  final Color? backgroundColor;

  /// Optional border color override; defaults to `divider`.
  final Color? borderColor;

  /// Optional tap callback enabling tactile press animation.
  final VoidCallback? onTap;

  /// Optional long-press callback.
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final colors = HeroThemeScope.of(context).colors;
    final card = DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor ?? colors.content1,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: borderColor ?? colors.divider, width: 1),
      ),
      child: Padding(padding: padding, child: child),
    );

    if (onTap == null && onLongPress == null) {
      return card;
    }

    return HeroPressable(onTap: onTap, onLongPress: onLongPress, child: card);
  }
}
