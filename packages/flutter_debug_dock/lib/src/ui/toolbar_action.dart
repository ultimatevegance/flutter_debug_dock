import 'package:flutter/widgets.dart';

import '../theme/hero_theme.dart';
import 'hero_button.dart';

/// Keep narrow toolbars usable without truncating the primary content.
class ToolbarAction extends StatelessWidget {
  const ToolbarAction({
    super.key,
    required this.compact,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.destructive = false,
  });

  final bool compact;
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool destructive;

  /// Reserve space for a title or count and two translated action labels.
  static bool useIcons(BuildContext context, double width) =>
      width < 28 * MediaQuery.textScalerOf(context).scale(12);

  @override
  Widget build(BuildContext context) {
    if (compact) {
      final colors = HeroThemeScope.of(context).colors;
      return HeroIconButton(
        icon: icon,
        tooltip: label,
        size: 30,
        iconSize: 16,
        active: onPressed != null,
        accentColor: destructive ? colors.danger : colors.primary,
        onPressed: onPressed,
      );
    }
    return HeroButton(
      label: label,
      icon: icon,
      size: HeroButtonSize.sm,
      variant: destructive ? HeroButtonVariant.danger : HeroButtonVariant.flat,
      onPressed: onPressed,
    );
  }
}
