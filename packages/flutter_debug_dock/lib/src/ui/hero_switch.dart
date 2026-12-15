import 'package:material_ui/material_ui.dart' show Colors;
import 'package:flutter/widgets.dart';

import '../theme/hero_theme.dart';
import '../theme/hero_tokens.dart';

/// Capsule HeroUI toggle switch with smooth thumb glide.
class HeroSwitch extends StatelessWidget {
  /// Creates a [HeroSwitch].
  const HeroSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.accentColor,
  });

  /// Current toggle state.
  final bool value;

  /// Called with the inverted value when tapped.
  final ValueChanged<bool>? onChanged;

  /// Optional active track color; defaults to `primary`.
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final colors = HeroThemeScope.of(context).colors;
    final activeColor = accentColor ?? colors.primary;
    final enabled = onChanged != null;

    return GestureDetector(
      onTap: enabled ? () => onChanged!(!value) : null,
      behavior: HitTestBehavior.opaque,
      child: AnimatedOpacity(
        opacity: enabled ? 1.0 : 0.45,
        duration: HeroMotion.micro,
        child: AnimatedContainer(
          duration: HeroMotion.micro,
          curve: HeroMotion.easeOut,
          width: 44,
          height: 24,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: value ? activeColor : colors.content3,
            borderRadius: BorderRadius.circular(HeroTokens.radiusPill),
            border: Border.all(
              color: value ? activeColor : colors.divider,
              width: 1,
            ),
          ),
          child: AnimatedAlign(
            duration: HeroMotion.micro,
            curve: HeroMotion.easeOut,
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
