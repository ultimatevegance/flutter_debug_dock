import 'package:material_ui/material_ui.dart' show Colors;
import 'package:flutter/widgets.dart';

import '../theme/hero_theme.dart';
import '../theme/hero_tokens.dart';
import 'hero_pressable.dart';

/// Visual variant for [HeroButton].
enum HeroButtonVariant { solid, flat, bordered, ghost, danger }

/// Compact size presets for [HeroButton].
enum HeroButtonSize { sm, md }

/// HeroUI-styled button with semantic fills, 1px borders, and tactile press.
class HeroButton extends StatelessWidget {
  /// Creates a [HeroButton].
  const HeroButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.variant = HeroButtonVariant.flat,
    this.size = HeroButtonSize.md,
    this.accentColor,
    this.isFullWidth = false,
  });

  /// Button text label.
  final String label;

  /// Called when tapped. When null, renders in a disabled visual state.
  final VoidCallback? onPressed;

  /// Optional leading icon.
  final IconData? icon;

  /// Visual styling variant.
  final HeroButtonVariant variant;

  /// Compact height/padding preset.
  final HeroButtonSize size;

  /// Optional accent color override.
  final Color? accentColor;

  /// Whether the button expands horizontally to fill available width.
  final bool isFullWidth;

  @override
  Widget build(BuildContext context) {
    final colors = HeroThemeScope.of(context).colors;
    final accent = accentColor ?? colors.primary;
    final enabled = onPressed != null;

    final (Color bg, Color fg, Color border) = switch (variant) {
      HeroButtonVariant.solid => (
        accent,
        colors.primaryForeground,
        Colors.transparent,
      ),
      HeroButtonVariant.flat => (
        colors.softTint(accent),
        accent,
        Colors.transparent,
      ),
      HeroButtonVariant.bordered => (
        Colors.transparent,
        colors.foreground,
        colors.divider,
      ),
      HeroButtonVariant.ghost => (
        Colors.transparent,
        colors.foregroundMuted,
        Colors.transparent,
      ),
      HeroButtonVariant.danger => (
        colors.softTint(colors.danger),
        colors.danger,
        Colors.transparent,
      ),
    };

    final double height = size == HeroButtonSize.sm ? 30 : 36;
    final double hPad = size == HeroButtonSize.sm ? 10 : 14;
    final double fontSize = size == HeroButtonSize.sm ? 12 : 13;
    final double iconSize = size == HeroButtonSize.sm ? 14 : 16;

    final content = AnimatedOpacity(
      opacity: enabled ? 1.0 : 0.45,
      duration: HeroMotion.micro,
      child: Container(
        height: height,
        width: isFullWidth ? double.infinity : null,
        padding: EdgeInsets.symmetric(horizontal: hPad),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(HeroTokens.radiusMd),
          border: border == Colors.transparent
              ? null
              : Border.all(color: border, width: 1),
        ),
        child: Row(
          mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(icon, size: iconSize, color: fg),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return HeroPressable(enabled: enabled, onTap: onPressed, child: content);
  }
}

/// Compact square icon button with optional active highlight state.
class HeroIconButton extends StatelessWidget {
  /// Creates a [HeroIconButton].
  const HeroIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.active = false,
    this.size = 34,
    this.iconSize = 17,
    this.accentColor,
    this.tooltip,
  });

  /// Icon glyph.
  final IconData icon;

  /// Tap callback.
  final VoidCallback? onPressed;

  /// Whether this toggle-like button is currently active.
  final bool active;

  /// Square width & height.
  final double size;

  /// Icon point size.
  final double iconSize;

  /// Active tint color override; defaults to `primary`.
  final Color? accentColor;

  /// Optional semantic label.
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final colors = HeroThemeScope.of(context).colors;
    final accent = accentColor ?? colors.primary;

    return HeroPressable(
      enabled: onPressed != null,
      onTap: onPressed,
      child: AnimatedContainer(
        duration: HeroMotion.micro,
        curve: HeroMotion.easeOut,
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: active ? colors.softTint(accent) : colors.content2,
          borderRadius: BorderRadius.circular(HeroTokens.radiusMd),
          border: Border.all(
            color: active ? accent.withValues(alpha: 0.45) : colors.divider,
            width: 1,
          ),
        ),
        alignment: Alignment.center,
        child: Icon(
          icon,
          size: iconSize,
          semanticLabel: tooltip,
          color: active ? accent : colors.foregroundMuted,
        ),
      ),
    );
  }
}
