import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../core/debug_kit_controller.dart';
import '../l10n/dock_locale.dart';
import '../theme/hero_theme.dart';
import '../theme/hero_tokens.dart';
import '../ui/hero_surface.dart';
import 'dock_builder.dart';

/// Draggable, edge-snapping HeroUI floating HUD pill displaying live FPS,
/// health dot, and combined unread error badges.
class DebugHudPill extends StatefulWidget {
  /// Creates a [DebugHudPill].
  const DebugHudPill({super.key, required this.controller, this.initialOffset});

  /// DebugKit controller providing live metrics, badges, and dock actions.
  final DebugKitController controller;

  /// Optional initial screen offset before the user drags the pill.
  final Offset? initialOffset;

  @override
  State<DebugHudPill> createState() => _DebugHudPillState();
}

class _DebugHudPillState extends State<DebugHudPill> {
  final GlobalKey _pillKey = GlobalKey();

  Size _pillSize = const Size(104, 32);
  bool _initialized = false;
  bool _dockedRight = true;
  bool _hasCustomInitialX = false;
  double _customInitialX = 0;
  double _topOffset = 0;

  bool _isDragging = false;
  bool _isPressed = false;
  Offset _dragOffset = Offset.zero;

  @override
  void initState() {
    super.initState();
    _schedulePillMeasure();
  }

  void _schedulePillMeasure() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final box = _pillKey.currentContext?.findRenderObject() as RenderBox?;
      if (box != null && box.hasSize && box.size != _pillSize) {
        setState(() {
          _pillSize = box.size;
        });
      }
    });
  }

  void _handleLongPress() {
    setState(() => _isPressed = false);
    final lastOverlay = widget.controller.lastOverlayTool;
    if (lastOverlay != null) {
      widget.controller.selectTool(lastOverlay);
    } else {
      widget.controller.openDock();
    }
  }

  @override
  Widget build(BuildContext context) {
    final mergedListenable = Listenable.merge(<Listenable>[
      widget.controller,
      widget.controller.performanceCollector.hudMetrics,
      widget.controller.consoleCollector.errorBadge,
      widget.controller.networkCollector.failureBadge,
      widget.controller.channelCollector.errorBadge,
    ]);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final mq = MediaQuery.of(context);
        final screenW = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : mq.size.width;
        final screenH = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : mq.size.height;

        final minX = mq.padding.left + 12.0;
        final maxX = math.max(
          minX,
          screenW - mq.padding.right - _pillSize.width - 12.0,
        );
        final minY = mq.padding.top + 12.0;
        final maxY = math.max(
          minY,
          screenH - mq.padding.bottom - _pillSize.height - 12.0,
        );

        if (!_initialized) {
          _initialized = true;
          final init = widget.initialOffset;
          if (init != null) {
            _hasCustomInitialX = true;
            _customInitialX = init.dx.clamp(minX, maxX);
            _dockedRight = init.dx >= screenW / 2;
            _topOffset = init.dy.clamp(minY, maxY);
          } else {
            _dockedRight = true;
            _topOffset = (screenH * 0.68).clamp(minY, maxY);
          }
        }

        final displayLeft = _isDragging
            ? _dragOffset.dx.clamp(minX, maxX)
            : (_hasCustomInitialX
                  ? _customInitialX.clamp(minX, maxX)
                  : (_dockedRight ? maxX : minX));
        final displayTop = _isDragging
            ? _dragOffset.dy.clamp(minY, maxY)
            : _topOffset.clamp(minY, maxY);

        final disableAnimations =
            MediaQuery.maybeDisableAnimationsOf(context) ?? false;

        return Stack(
          fit: StackFit.expand,
          children: <Widget>[
            AnimatedPositioned(
              duration: _isDragging ? Duration.zero : HeroMotion.panel,
              curve: HeroMotion.drawer,
              left: displayLeft,
              top: displayTop,
              child: GestureDetector(
                key: const Key('debug_kit_hud_pill'),
                behavior: HitTestBehavior.opaque,
                onTapDown: (_) => setState(() => _isPressed = true),
                onTapUp: (_) => setState(() => _isPressed = false),
                onTapCancel: () => setState(() => _isPressed = false),
                onTap: widget.controller.toggleDock,
                onLongPress: _handleLongPress,
                onPanStart: (_) {
                  setState(() {
                    _isPressed = false;
                    _isDragging = true;
                    _hasCustomInitialX = false;
                    _dragOffset = Offset(displayLeft, displayTop);
                  });
                },
                onPanUpdate: (DragUpdateDetails details) {
                  setState(() {
                    _dragOffset = Offset(
                      (_dragOffset.dx + details.delta.dx).clamp(minX, maxX),
                      (_dragOffset.dy + details.delta.dy).clamp(minY, maxY),
                    );
                  });
                },
                onPanEnd: (_) {
                  final centerX = _dragOffset.dx + (_pillSize.width / 2);
                  setState(() {
                    _isDragging = false;
                    _dockedRight = centerX >= (screenW / 2);
                    _topOffset = _dragOffset.dy.clamp(minY, maxY);
                  });
                },
                child: AnimatedScale(
                  scale: (_isPressed && !disableAnimations) ? 0.96 : 1.0,
                  duration: HeroMotion.press,
                  curve: HeroMotion.easeOut,
                  child: NotificationListener<SizeChangedLayoutNotification>(
                    onNotification: (_) {
                      _schedulePillMeasure();
                      return false;
                    },
                    child: SizeChangedLayoutNotifier(
                      child: DockBuilder(
                        controller: widget.controller,
                        listenable: mergedListenable,
                        builder: (BuildContext context) {
                          final colors = HeroThemeScope.of(context).colors;
                          final metrics = widget
                              .controller
                              .performanceCollector
                              .hudMetrics
                              .value;
                          final consoleUnread =
                              widget
                                  .controller
                                  .consoleCollector
                                  .errorBadge
                                  .value
                                  ?.count ??
                              0;
                          final networkUnread =
                              widget
                                  .controller
                                  .networkCollector
                                  .failureBadge
                                  .value
                                  ?.count ??
                              0;
                          final channelUnread =
                              widget
                                  .controller
                                  .channelCollector
                                  .errorBadge
                                  .value
                                  ?.count ??
                              0;
                          final totalUnread =
                              consoleUnread + networkUnread + channelUnread;
                          final isWarningOrError =
                              totalUnread > 0 || metrics.fps < 45;

                          return HeroGlassSurface(
                            key: _pillKey,
                            borderRadius: HeroTokens.radiusPill,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 7,
                            ),
                            child: Semantics(
                              label: context.dockL10n.openDock,
                              value: context.dockL10n.hudStatus(
                                metrics.fps,
                                totalUnread,
                              ),
                              button: true,
                              excludeSemantics: true,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: isWarningOrError
                                          ? colors.danger
                                          : colors.success,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 7),
                                  Text(
                                    '${metrics.fps} FPS',
                                    style: HeroTokens.monoStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: colors.foreground,
                                    ),
                                  ),
                                  if (totalUnread > 0) ...<Widget>[
                                    const SizedBox(width: 7),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: colors.danger,
                                        borderRadius: BorderRadius.circular(
                                          HeroTokens.radiusPill,
                                        ),
                                      ),
                                      child: Text(
                                        totalUnread > 99
                                            ? '99+'
                                            : '$totalUnread',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: colors.primaryForeground,
                                          fontFeatures:
                                              HeroTokens.tabularFigures,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
