import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart' show Icons;
import 'package:flutter/widgets.dart';

import '../theme/hero_theme.dart';
import '../theme/hero_tokens.dart';
import 'hero_surface.dart';

/// Semantic tone for internal DebugKit toast feedback.
enum HeroToastTone { info, success, warning, danger }

/// Immutable toast payload shown by [HeroToastOverlay].
@immutable
class HeroToastMessage {
  /// Creates a toast message.
  const HeroToastMessage({
    required this.id,
    required this.message,
    this.tone = HeroToastTone.info,
  });

  /// Monotonic identifier used to key enter/exit transitions.
  final int id;

  /// Short single-line message shown to the developer.
  final String message;

  /// Semantic status tone.
  final HeroToastTone tone;
}

/// Renders the latest [HeroToastMessage] as a floating frosted pill.
class HeroToastOverlay extends StatelessWidget {
  /// Creates a [HeroToastOverlay] listening to [toastListenable].
  const HeroToastOverlay({super.key, required this.toastListenable});

  /// Active toast stream.
  final ValueListenable<HeroToastMessage?> toastListenable;

  @override
  Widget build(BuildContext context) {
    final colors = HeroThemeScope.of(context).colors;
    final topPadding = MediaQuery.of(context).padding.top;

    return Positioned(
      top: topPadding + 12,
      left: 16,
      right: 16,
      child: IgnorePointer(
        child: ValueListenableBuilder<HeroToastMessage?>(
          valueListenable: toastListenable,
          builder: (context, toast, _) {
            return AnimatedSwitcher(
              duration: HeroMotion.micro,
              switchInCurve: HeroMotion.easeOut,
              switchOutCurve: HeroMotion.easeOut,
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(
                    scale: Tween<double>(
                      begin: 0.95,
                      end: 1.0,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: toast == null
                  ? const SizedBox.shrink()
                  : Center(
                      key: ValueKey<int>(toast.id),
                      child: HeroGlassSurface(
                        borderRadius: HeroTokens.radiusPill,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              _iconForTone(toast.tone),
                              size: 15,
                              color: _colorForTone(toast.tone, colors),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                toast.message,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: colors.foreground,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
            );
          },
        ),
      ),
    );
  }

  IconData _iconForTone(HeroToastTone tone) {
    return switch (tone) {
      HeroToastTone.info => Icons.info_outline_rounded,
      HeroToastTone.success => Icons.check_circle_rounded,
      HeroToastTone.warning => Icons.warning_amber_rounded,
      HeroToastTone.danger => Icons.error_outline_rounded,
    };
  }

  Color _colorForTone(HeroToastTone tone, dynamic colors) {
    return switch (tone) {
      HeroToastTone.info => colors.primary as Color,
      HeroToastTone.success => colors.success as Color,
      HeroToastTone.warning => colors.warning as Color,
      HeroToastTone.danger => colors.danger as Color,
    };
  }
}
