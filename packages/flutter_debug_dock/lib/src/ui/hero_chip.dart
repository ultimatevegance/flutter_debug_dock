import 'package:material_ui/material_ui.dart' show Colors;
import 'package:flutter/widgets.dart';

import '../theme/hero_theme.dart';
import '../theme/hero_tokens.dart';
import 'hero_pressable.dart';

/// Semantic color tones for [HeroChip].
enum HeroChipTone { neutral, primary, secondary, success, warning, danger }

/// Visual presentation styles for [HeroChip].
enum HeroChipVariant { flat, solid, bordered, dot }

/// Capsule status/filter badge inspired by HeroUI's Chip component.
class HeroChip extends StatelessWidget {
  /// Creates a [HeroChip].
  const HeroChip({
    super.key,
    required this.label,
    this.tone = HeroChipTone.neutral,
    this.variant = HeroChipVariant.flat,
    this.icon,
    this.selected = false,
    this.onTap,
    this.compact = false,
  });

  /// Text displayed inside the pill.
  final String label;

  /// Semantic color tone.
  final HeroChipTone tone;

  /// Visual variant.
  final HeroChipVariant variant;

  /// Optional leading icon.
  final IconData? icon;

  /// Highlights the border and background when used as a filter chip.
  final bool selected;

  /// Optional tap handler turning the chip into an interactive pill.
  final VoidCallback? onTap;

  /// Reduces vertical padding for dense log/network rows.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = HeroThemeScope.of(context).colors;

    final Color accent = switch (tone) {
      HeroChipTone.neutral => colors.foregroundMuted,
      HeroChipTone.primary => colors.primary,
      HeroChipTone.secondary => colors.secondary,
      HeroChipTone.success => colors.success,
      HeroChipTone.warning => colors.warning,
      HeroChipTone.danger => colors.danger,
    };

    final (Color bg, Color fg, Color border) = switch (variant) {
      HeroChipVariant.solid => (
        tone == HeroChipTone.neutral ? colors.content3 : accent,
        tone == HeroChipTone.neutral
            ? colors.foreground
            : colors.primaryForeground,
        Colors.transparent,
      ),
      HeroChipVariant.flat => (
        tone == HeroChipTone.neutral
            ? colors.content2
            : colors.softTint(accent),
        tone == HeroChipTone.neutral ? colors.foregroundMuted : accent,
        selected ? accent.withValues(alpha: 0.45) : Colors.transparent,
      ),
      HeroChipVariant.bordered => (
        selected ? colors.softTint(accent) : Colors.transparent,
        tone == HeroChipTone.neutral && !selected
            ? colors.foregroundMuted
            : (selected && tone == HeroChipTone.neutral
                  ? colors.foreground
                  : accent),
        selected ? accent.withValues(alpha: 0.65) : colors.divider,
      ),
      HeroChipVariant.dot => (
        colors.content2,
        colors.foreground,
        selected ? accent.withValues(alpha: 0.5) : colors.divider,
      ),
    };

    final pill = AnimatedContainer(
      duration: HeroMotion.micro,
      curve: HeroMotion.easeOut,
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(HeroTokens.radiusPill),
        border: border == Colors.transparent
            ? null
            : Border.all(color: border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (variant == HeroChipVariant.dot) ...<Widget>[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ] else if (icon != null) ...<Widget>[
            Icon(icon, size: compact ? 11 : 13, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              softWrap: false,
              style: TextStyle(
                fontSize: compact ? 11 : 12,
                fontWeight: FontWeight.w600,
                color: fg,
                fontFeatures: HeroTokens.tabularFigures,
              ),
            ),
          ),
        ],
      ),
    );

    if (onTap == null) {
      return pill;
    }

    return HeroPressable(onTap: onTap, child: pill);
  }
}
