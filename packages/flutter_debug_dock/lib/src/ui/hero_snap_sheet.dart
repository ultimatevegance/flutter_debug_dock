import 'dart:math' as math;

import 'package:material_ui/material_ui.dart' show Colors;
import 'package:flutter/widgets.dart';

import '../l10n/dock_locale.dart';
import '../theme/hero_theme.dart';
import '../theme/hero_tokens.dart';
import 'hero_surface.dart';

/// Multi-detent bottom sheet supporting smooth spring/cubic snapping between
/// half-screen (`0.52`) and near-fullscreen (`0.90`) heights plus flick dismiss.
class HeroSnapSheet extends StatefulWidget {
  /// Creates a [HeroSnapSheet].
  const HeroSnapSheet({
    super.key,
    required this.header,
    required this.body,
    required this.onDismiss,
    this.halfRatio = 0.52,
    this.expandedRatio = 0.90,
  });

  /// Fixed draggable header built above [body].
  final Widget header;

  /// Scrollable or flexible panel body.
  final Widget body;

  /// Called when the sheet is dismissed via backdrop tap or downward flick.
  final VoidCallback onDismiss;

  /// Initial half-peek height fraction.
  final double halfRatio;

  /// Expanded height fraction.
  final double expandedRatio;

  @override
  State<HeroSnapSheet> createState() => _HeroSnapSheetState();
}

class _HeroSnapSheetState extends State<HeroSnapSheet>
    with SingleTickerProviderStateMixin {
  static const _minSheetHeight = 280.0;

  late final AnimationController _entryController;
  late final CurvedAnimation _entryCurve;
  double? _dragRatio;
  double _targetRatio = 0.52;
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    _targetRatio = widget.halfRatio;
    _entryController = AnimationController(
      vsync: this,
      duration: HeroMotion.sheet,
    );
    _entryCurve = CurvedAnimation(
      parent: _entryController,
      curve: HeroMotion.drawer,
    );
    _entryController.forward();
  }

  @override
  void dispose() {
    _entryCurve.dispose();
    _entryController.dispose();
    super.dispose();
  }

  void _onDragStart(DragStartDetails details) {
    setState(() {
      _isDragging = true;
      _dragRatio = _targetRatio;
    });
  }

  void _onDragUpdate(DragUpdateDetails details, double screenHeight) {
    if (screenHeight <= 0) {
      return;
    }
    final current = _dragRatio ?? _targetRatio;
    final deltaRatio = -details.delta.dy / screenHeight;
    final next = (current + deltaRatio).clamp(0.18, 0.95);
    setState(() {
      _dragRatio = next;
    });
  }

  void _onDragEnd(DragEndDetails details) {
    final velocity = details.velocity.pixelsPerSecond.dy;
    final current = _dragRatio ?? _targetRatio;

    setState(() {
      _isDragging = false;
      _dragRatio = null;
    });

    if (velocity > 750 || current < 0.34) {
      widget.onDismiss();
      return;
    }
    if (velocity < -650) {
      setState(() => _targetRatio = widget.expandedRatio);
      return;
    }

    final midpoint = (widget.halfRatio + widget.expandedRatio) / 2;
    setState(() {
      _targetRatio = current >= midpoint
          ? widget.expandedRatio
          : widget.halfRatio;
    });
  }

  void toggleSnap() {
    setState(() {
      _targetRatio = (_targetRatio - widget.expandedRatio).abs() < 0.05
          ? widget.halfRatio
          : widget.expandedRatio;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = HeroThemeScope.of(context);
    final colors = theme.colors;
    final mq = MediaQuery.of(context);
    final screenHeight = mq.size.height;
    final activeRatio = _dragRatio ?? _targetRatio;
    final expanded = (_targetRatio - widget.expandedRatio).abs() < 0.05;
    final bottomInset = mq.viewInsets.bottom;
    final availableHeight = math.max(
      0.0,
      screenHeight - mq.padding.top - bottomInset - 12,
    );
    final sheetHeight = math.min(
      availableHeight,
      math.max(_minSheetHeight, screenHeight * activeRatio),
    );

    return Stack(
      children: <Widget>[
        Positioned.fill(
          child: FadeTransition(
            opacity: _entryCurve,
            child: GestureDetector(
              onTap: widget.onDismiss,
              behavior: HitTestBehavior.opaque,
              child: ColoredBox(
                color: Colors.black.withValues(
                  alpha: theme.isDark ? 0.42 : 0.24,
                ),
              ),
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: AnimatedBuilder(
            animation: _entryCurve,
            builder: (context, child) {
              final slide = (1.0 - _entryCurve.value) * 48.0;
              final scale = 0.96 + (0.04 * _entryCurve.value);
              return Transform.translate(
                offset: Offset(0, slide),
                child: Transform.scale(
                  scale: scale,
                  alignment: Alignment.bottomCenter,
                  child: FadeTransition(opacity: _entryCurve, child: child),
                ),
              );
            },
            child: AnimatedContainer(
              duration: _isDragging || bottomInset > 0
                  ? Duration.zero
                  : HeroMotion.panel,
              curve: HeroMotion.drawer,
              height: sheetHeight,
              width: double.infinity,
              margin: EdgeInsets.fromLTRB(
                8 + mq.padding.left,
                0,
                8 + mq.padding.right,
                8 + bottomInset,
              ),
              child: HeroGlassSurface(
                borderRadius: HeroTokens.radiusXl,
                child: _SheetViewport(
                  minHeight: _minSheetHeight,
                  child: Column(
                    children: <Widget>[
                      GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onVerticalDragStart: _onDragStart,
                        onVerticalDragUpdate: (d) =>
                            _onDragUpdate(d, screenHeight),
                        onVerticalDragEnd: _onDragEnd,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Semantics(
                              label: expanded
                                  ? context.dockL10n.collapseDock
                                  : context.dockL10n.expandDock,
                              button: true,
                              onTap: toggleSnap,
                              child: GestureDetector(
                                excludeFromSemantics: true,
                                behavior: HitTestBehavior.opaque,
                                onTap: toggleSnap,
                                onDoubleTap: toggleSnap,
                                child: SizedBox(
                                  width: double.infinity,
                                  height: 24,
                                  child: Center(
                                    child: Container(
                                      width: 38,
                                      height: 4,
                                      decoration: BoxDecoration(
                                        color: colors.content4,
                                        borderRadius: BorderRadius.circular(
                                          HeroTokens.radiusPill,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                              child: widget.header,
                            ),
                          ],
                        ),
                      ),
                      Container(height: 1, color: colors.divider),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            bottom: mq.padding.bottom * 0.5,
                          ),
                          child: widget.body,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Keep the same scrollable mounted as the keyboard animates so the focused
/// field survives. Scrolling is only needed on very short landscape screens.
class _SheetViewport extends StatelessWidget {
  const _SheetViewport({required this.minHeight, required this.child});

  final double minHeight;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        primary: false,
        physics: const ClampingScrollPhysics(),
        child: SizedBox(
          height: math.max(minHeight, constraints.maxHeight),
          child: child,
        ),
      ),
    );
  }
}
