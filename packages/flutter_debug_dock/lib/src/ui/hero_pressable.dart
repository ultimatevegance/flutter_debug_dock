import 'package:flutter/widgets.dart';

import '../theme/hero_tokens.dart';

/// Tactile press wrapper providing subtle HeroUI scale feedback (`0.97`)
/// while respecting reduced-motion accessibility settings.
class HeroPressable extends StatefulWidget {
  /// Creates a tactile pressable wrapper around [child].
  const HeroPressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.enabled = true,
    this.pressedScale = 0.97,
    this.behavior = HitTestBehavior.opaque,
  });

  /// Content rendered inside the animated scale container.
  final Widget child;

  /// Called when the user taps this widget.
  final VoidCallback? onTap;

  /// Called when the user long-presses this widget.
  final VoidCallback? onLongPress;

  /// Whether user interaction is active.
  final bool enabled;

  /// Target scale factor while pressed.
  final double pressedScale;

  /// Hit test behavior forwarded to the underlying [GestureDetector].
  final HitTestBehavior behavior;

  @override
  State<HeroPressable> createState() => _HeroPressableState();
}

class _HeroPressableState extends State<HeroPressable> {
  bool _isPressed = false;

  bool get _interactive =>
      widget.enabled && (widget.onTap != null || widget.onLongPress != null);

  void _setPressed(bool value) {
    if (!_interactive || _isPressed == value) {
      return;
    }
    setState(() => _isPressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final targetScale = (_isPressed && !disableAnimations)
        ? widget.pressedScale
        : 1.0;

    return Semantics(
      button: true,
      enabled: _interactive,
      child: GestureDetector(
        behavior: widget.behavior,
        onTapDown: _interactive ? (_) => _setPressed(true) : null,
        onTapUp: _interactive ? (_) => _setPressed(false) : null,
        onTapCancel: _interactive ? () => _setPressed(false) : null,
        onTap: _interactive ? widget.onTap : null,
        onLongPress: _interactive ? widget.onLongPress : null,
        child: AnimatedScale(
          scale: targetScale,
          duration: HeroMotion.press,
          curve: HeroMotion.easeOut,
          child: widget.child,
        ),
      ),
    );
  }
}
