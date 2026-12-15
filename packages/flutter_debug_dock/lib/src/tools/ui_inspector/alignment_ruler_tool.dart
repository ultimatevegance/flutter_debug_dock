import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Colors, Icons;

import '../../core/debug_kit_controller.dart';
import '../../core/debug_tool.dart';
import '../../l10n/dock_locale.dart';
import '../../theme/hero_color_scheme.dart';
import '../../theme/hero_theme.dart';
import '../../theme/hero_tokens.dart';
import '../../ui/hero_button.dart';
import '../../ui/hero_chip.dart';
import '../../ui/hero_surface.dart';
import '../../ui/hero_switch.dart';

/// Canvas overlay tool providing a draggable X/Y measurement crosshair,
/// layout grid overlay, SafeArea inset tints, and widget-edge snapping.
class AlignmentRulerTool extends DebugTool {
  /// Creates an [AlignmentRulerTool].
  const AlignmentRulerTool();

  @override
  String get id => 'alignment_ruler';

  @override
  String get title => 'Align Ruler';

  @override
  String get subtitle => 'Guides and grid';

  @override
  IconData get icon => Icons.straighten_rounded;

  @override
  DebugToolCategory get category => DebugToolCategory.inspect;

  @override
  DebugToolDisplayMode get displayMode => DebugToolDisplayMode.canvasOverlay;

  @override
  List<String> get keywords => const <String>[
    'ruler',
    'align',
    'grid',
    'safearea',
    'snap',
    'measure',
  ];

  @override
  Widget buildOverlay(BuildContext context, DebugKitController controller) {
    return _AlignmentRulerOverlay(controller: controller);
  }
}

enum _LayoutGridMode {
  off(0),
  px8(8),
  px16(16);

  const _LayoutGridMode(this.step);

  final double step;

  _LayoutGridMode next() {
    return switch (this) {
      _LayoutGridMode.off => _LayoutGridMode.px8,
      _LayoutGridMode.px8 => _LayoutGridMode.px16,
      _LayoutGridMode.px16 => _LayoutGridMode.off,
    };
  }
}

class _SnapCandidate {
  const _SnapCandidate({
    required this.element,
    required this.renderBox,
    required this.depth,
    required this.area,
    required this.paintOrder,
  });

  final Element element;
  final RenderBox renderBox;
  final int depth;
  final double area;
  final int paintOrder;
}

class _AlignmentRulerOverlay extends StatefulWidget {
  const _AlignmentRulerOverlay({required this.controller});

  final DebugKitController controller;

  @override
  State<_AlignmentRulerOverlay> createState() => _AlignmentRulerOverlayState();
}

class _AlignmentRulerOverlayState extends State<_AlignmentRulerOverlay> {
  final GlobalKey _canvasKey = GlobalKey();

  Offset? _crosshair;
  bool _draggingFromHandle = false;
  bool _isDragging = false;
  bool _dockAtTop = false;

  bool _snapToWidget = true;
  _LayoutGridMode _gridMode = _LayoutGridMode.off;
  bool _showSafeArea = false;

  Rect? _snappedRect;
  String? _snappedWidgetName;

  Offset _resolvedCrosshair(Size size) {
    final pos = _crosshair ?? Offset(size.width / 2, size.height / 2);
    return Offset(
      pos.dx.clamp(0.0, size.width),
      pos.dy.clamp(0.0, size.height),
    );
  }

  void _updatePosition(Offset next, Size size) {
    setState(() {
      _crosshair = Offset(
        next.dx.clamp(0.0, size.width),
        next.dy.clamp(0.0, size.height),
      );
      _snappedRect = null;
      _snappedWidgetName = null;
    });
  }

  void _onTapUp(TapUpDetails details, Size size) {
    final next = Offset(
      details.localPosition.dx.clamp(0.0, size.width),
      details.localPosition.dy.clamp(0.0, size.height),
    );
    if (_snapToWidget) {
      _snapAtPosition(next, size);
    } else {
      _updatePosition(next, size);
    }
  }

  void _onPanStart(DragStartDetails details, Size size) {
    final current = _resolvedCrosshair(size);
    final dist = (details.localPosition - current).distance;
    _draggingFromHandle = dist <= 48.0;
    setState(() {
      _isDragging = true;
      _snappedRect = null;
      _snappedWidgetName = null;
      if (!_draggingFromHandle) {
        _crosshair = Offset(
          details.localPosition.dx.clamp(0.0, size.width),
          details.localPosition.dy.clamp(0.0, size.height),
        );
      }
    });
  }

  void _onPanUpdate(DragUpdateDetails details, Size size) {
    final current = _resolvedCrosshair(size);
    final next = _draggingFromHandle
        ? current + details.delta
        : details.localPosition;
    _updatePosition(next, size);
  }

  void _onPanEnd(Size size) {
    final current = _resolvedCrosshair(size);
    setState(() => _isDragging = false);
    if (_snapToWidget) {
      _snapAtPosition(current, size);
    }
  }

  RenderBox? _hostRenderBox() {
    final ro = widget.controller.hostBoundaryKey.currentContext
        ?.findRenderObject();
    if (ro is RenderBox && ro.attached && ro.hasSize && !ro.size.isEmpty) {
      return ro;
    }
    return null;
  }

  RenderBox? _canvasRenderBox() {
    final ro = _canvasKey.currentContext?.findRenderObject();
    if (ro is RenderBox && ro.attached && ro.hasSize) {
      return ro;
    }
    return null;
  }

  void _snapAtPosition(Offset canvasPos, Size canvasSize) {
    final canvasBox = _canvasRenderBox();
    final hostContext = widget.controller.hostBoundaryKey.currentContext;
    final hostBox = _hostRenderBox();
    if (canvasBox == null ||
        hostContext == null ||
        hostBox == null ||
        !hostContext.mounted) {
      _updatePosition(canvasPos, canvasSize);
      return;
    }

    final globalPos = canvasBox.localToGlobal(canvasPos);
    final hostLocal = hostBox.globalToLocal(globalPos);
    if (!(Offset.zero & hostBox.size).contains(hostLocal)) {
      _updatePosition(canvasPos, canvasSize);
      return;
    }

    final hitResult = BoxHitTestResult();
    hostBox.hitTest(hitResult, position: hostLocal);
    final hitBoxes = <RenderBox>{};
    for (final entry in hitResult.path) {
      final target = entry.target;
      if (target is RenderBox) {
        hitBoxes.add(target);
      }
    }

    final renderOrder = <RenderObject, int>{};
    var orderCounter = 0;
    void indexRenderTree(RenderObject node) {
      if (node is RenderOffstage && node.offstage) {
        return;
      }
      renderOrder[node] = orderCounter++;
      node.visitChildren(indexRenderTree);
    }

    indexRenderTree(hostBox);

    final candidates = <_SnapCandidate>[];

    void walkElements(Element element, int depth) {
      final elWidget = element.widget;
      if (elWidget is Offstage && elWidget.offstage) {
        return;
      }
      final ro = element.renderObject;
      if (ro is RenderOffstage && ro.offstage) {
        return;
      }

      if (ro is RenderBox &&
          ro != hostBox &&
          ro.attached &&
          ro.hasSize &&
          !ro.size.isEmpty &&
          _isVisibleWithinAncestors(ro, hostBox, globalPos)) {
        final rect = MatrixUtils.transformRect(
          ro.getTransformTo(null),
          Offset.zero & ro.size,
        );
        if (rect.contains(globalPos)) {
          candidates.add(
            _SnapCandidate(
              element: element,
              renderBox: ro,
              depth: depth,
              area: rect.width * rect.height,
              paintOrder: renderOrder[ro] ?? 0,
            ),
          );
        }
      }

      element.visitChildElements((child) {
        walkElements(child, depth + 1);
      });
    }

    hostContext.visitChildElements((child) {
      walkElements(child, 0);
    });

    if (candidates.isEmpty) {
      _updatePosition(canvasPos, canvasSize);
      return;
    }

    final nonOccluded = candidates
        .where((candidate) {
          for (final hit in hitBoxes) {
            if (hit == hostBox || hit == candidate.renderBox) {
              continue;
            }
            if (hit is RenderProxyBoxWithHitTestBehavior &&
                hit.behavior == HitTestBehavior.translucent) {
              continue;
            }
            final hitOrder = renderOrder[hit];
            if (hitOrder == null || hitOrder <= candidate.paintOrder) {
              continue;
            }
            if (!_isAncestorOrDescendant(hit, candidate.renderBox, hostBox)) {
              return false;
            }
          }
          return true;
        })
        .toList(growable: false);

    final pool = nonOccluded.isNotEmpty ? nonOccluded : candidates;
    pool.sort((a, b) {
      final depthCmp = b.depth.compareTo(a.depth);
      if (depthCmp != 0) {
        return depthCmp;
      }
      final areaCmp = a.area.compareTo(b.area);
      if (areaCmp != 0) {
        return areaCmp;
      }
      return b.paintOrder.compareTo(a.paintOrder);
    });

    final best = pool.first;
    final globalRect = MatrixUtils.transformRect(
      best.renderBox.getTransformTo(null),
      Offset.zero & best.renderBox.size,
    );
    final boxRect = Rect.fromPoints(
      canvasBox.globalToLocal(globalRect.topLeft),
      canvasBox.globalToLocal(globalRect.bottomRight),
    );

    final dxLeft = (canvasPos.dx - boxRect.left).abs();
    final dxRight = (canvasPos.dx - boxRect.right).abs();
    final snapX = dxLeft <= dxRight ? boxRect.left : boxRect.right;
    final minDx = math.min(dxLeft, dxRight);

    final dyTop = (canvasPos.dy - boxRect.top).abs();
    final dyBottom = (canvasPos.dy - boxRect.bottom).abs();
    final snapY = dyTop <= dyBottom ? boxRect.top : boxRect.bottom;
    final minDy = math.min(dyTop, dyBottom);

    const double cornerThreshold = 20.0;
    double targetX = canvasPos.dx;
    double targetY = canvasPos.dy;
    if (minDx <= cornerThreshold && minDy <= cornerThreshold) {
      targetX = snapX;
      targetY = snapY;
    } else if (minDx <= minDy) {
      targetX = snapX;
    } else {
      targetY = snapY;
    }

    HapticFeedback.selectionClick();
    setState(() {
      _crosshair = Offset(
        targetX.clamp(0.0, canvasSize.width),
        targetY.clamp(0.0, canvasSize.height),
      );
      _snappedRect = boxRect;
      _snappedWidgetName = best.element.widget.runtimeType.toString();
    });
  }

  bool _isVisibleWithinAncestors(
    RenderBox box,
    RenderBox hostBox,
    Offset globalPoint,
  ) {
    RenderObject? child = box;
    RenderObject? parent = box.parent;

    while (parent != null) {
      if (parent is RenderOffstage && parent.offstage) {
        return false;
      }
      if (parent is RenderIndexedStack) {
        final activeIndex = parent.index;
        if (activeIndex == null) {
          return false;
        }
        var currentIndex = 0;
        RenderBox? activeChild = parent.firstChild;
        while (activeChild != null && currentIndex < activeIndex) {
          activeChild = parent.childAfter(activeChild);
          currentIndex++;
        }
        if (activeChild != child) {
          return false;
        }
      } else if (_clipsChildren(parent) &&
          parent is RenderBox &&
          parent.hasSize) {
        final clipRect = MatrixUtils.transformRect(
          parent.getTransformTo(null),
          Offset.zero & parent.size,
        );
        if (!clipRect.contains(globalPoint)) {
          return false;
        }
      }

      if (parent == hostBox) {
        break;
      }
      child = parent;
      parent = parent.parent;
    }

    return true;
  }

  bool _clipsChildren(RenderObject ro) {
    if (ro is RenderViewportBase) {
      return ro.clipBehavior != Clip.none;
    }
    if (ro is RenderClipRect) {
      return ro.clipBehavior != Clip.none;
    }
    if (ro is RenderClipRRect) {
      return ro.clipBehavior != Clip.none;
    }
    if (ro is RenderClipOval) {
      return ro.clipBehavior != Clip.none;
    }
    if (ro is RenderClipPath) {
      return ro.clipBehavior != Clip.none;
    }
    return false;
  }

  bool _isAncestorOrDescendant(
    RenderObject a,
    RenderObject b,
    RenderBox boundary,
  ) {
    RenderObject? cursor = a.parent;
    while (cursor != null) {
      if (cursor == b) {
        return true;
      }
      if (cursor == boundary) {
        break;
      }
      cursor = cursor.parent;
    }
    cursor = b.parent;
    while (cursor != null) {
      if (cursor == a) {
        return true;
      }
      if (cursor == boundary) {
        break;
      }
      cursor = cursor.parent;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = HeroThemeScope.of(context);
    final colors = theme.colors;
    final mq = MediaQuery.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final canvasSize = Size(constraints.maxWidth, constraints.maxHeight);
        final pos = _resolvedCrosshair(canvasSize);
        final leftDist = pos.dx;
        final rightDist = (canvasSize.width - pos.dx).clamp(
          0.0,
          canvasSize.width,
        );
        final topDist = pos.dy;
        final bottomDist = (canvasSize.height - pos.dy).clamp(
          0.0,
          canvasSize.height,
        );

        return Stack(
          children: <Widget>[
            Positioned.fill(
              key: _canvasKey,
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTapUp: (details) => _onTapUp(details, canvasSize),
                onPanStart: (details) => _onPanStart(details, canvasSize),
                onPanUpdate: (details) => _onPanUpdate(details, canvasSize),
                onPanEnd: (_) => _onPanEnd(canvasSize),
                onPanCancel: () => setState(() => _isDragging = false),
                child: CustomPaint(
                  painter: _AlignmentRulerPainter(
                    strings: context.dockL10n,
                    position: pos,
                    gridStep: _gridMode.step,
                    safePadding: _showSafeArea ? mq.padding : EdgeInsets.zero,
                    showSafeArea: _showSafeArea,
                    snappedRect: _snappedRect,
                    isDragging: _isDragging,
                    isDark: theme.isDark,
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
            AnimatedPositioned(
              duration: HeroMotion.panel,
              curve: HeroMotion.drawer,
              top: _dockAtTop ? mq.padding.top + 10 : null,
              bottom: _dockAtTop ? null : mq.padding.bottom + 12,
              left: 12,
              right: 12,
              child: Listener(
                behavior: HitTestBehavior.opaque,
                child: HeroGlassSurface(
                  borderRadius: HeroTokens.radiusXl,
                  padding: const EdgeInsets.all(HeroTokens.space3),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      _buildHeader(colors: colors),
                      const SizedBox(height: HeroTokens.space2),
                      _buildReadoutRow(
                        colors: colors,
                        left: leftDist,
                        right: rightDist,
                        top: topDist,
                        bottom: bottomDist,
                      ),
                      const SizedBox(height: HeroTokens.space2),
                      _buildControlsRow(theme: theme),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHeader({required HeroColorScheme colors}) {
    return Row(
      children: <Widget>[
        Icon(Icons.straighten_rounded, size: 16, color: colors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Wrap(
            spacing: 6,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Text(
                context.dockL10n.ruler,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: colors.foreground,
                ),
              ),
              if (_snappedWidgetName != null)
                HeroChip(
                  label: context.dockL10n.snapped(_snappedWidgetName!),
                  tone: HeroChipTone.success,
                  variant: HeroChipVariant.dot,
                  compact: true,
                ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        HeroIconButton(
          icon: _dockAtTop
              ? Icons.vertical_align_bottom_rounded
              : Icons.vertical_align_top_rounded,
          size: 30,
          iconSize: 16,
          tooltip: _dockAtTop
              ? context.dockL10n.moveDown
              : context.dockL10n.moveUp,
          onPressed: () => setState(() => _dockAtTop = !_dockAtTop),
        ),
        const SizedBox(width: 6),
        HeroIconButton(
          icon: Icons.close_rounded,
          size: 30,
          iconSize: 16,
          tooltip: context.dockL10n.closeRuler,
          onPressed: () => widget.controller.closeActiveOverlayTool(),
        ),
      ],
    );
  }

  Widget _buildReadoutRow({
    required HeroColorScheme colors,
    required double left,
    required double right,
    required double top,
    required double bottom,
  }) {
    final strings = context.dockL10n;
    final distances = [
      (strings.leftAxis, left),
      (strings.rightAxis, right),
      (strings.topAxis, top),
      (strings.bottomAxis, bottom),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 6.0;
        final columns =
            constraints.maxWidth <
                22 * MediaQuery.textScalerOf(context).scale(12)
            ? 2
            : 4;
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final (axis, value) in distances)
              SizedBox(
                width: width,
                child: _CoordBadge(axis: axis, value: value, colors: colors),
              ),
          ],
        );
      },
    );
  }

  Widget _buildControlsRow({required HeroThemeData theme}) {
    final colors = theme.colors;
    return Wrap(
      spacing: 10,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Flexible(
              child: Text(
                context.dockL10n.snap,
                style: theme.bodySm.copyWith(color: colors.foreground),
              ),
            ),
            const SizedBox(width: 6),
            HeroSwitch(
              value: _snapToWidget,
              accentColor: colors.success,
              onChanged: (value) {
                setState(() {
                  _snapToWidget = value;
                  if (!value) {
                    _snappedRect = null;
                    _snappedWidgetName = null;
                  }
                });
              },
            ),
          ],
        ),
        HeroChip(
          label: _gridMode == _LayoutGridMode.off
              ? context.dockL10n.gridOff
              : context.dockL10n.gridSize(_gridMode.step.toInt()),
          icon: Icons.grid_on_rounded,
          tone: _gridMode == _LayoutGridMode.off
              ? HeroChipTone.neutral
              : HeroChipTone.primary,
          variant: HeroChipVariant.bordered,
          selected: _gridMode != _LayoutGridMode.off,
          onTap: () => setState(() => _gridMode = _gridMode.next()),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Flexible(
              child: Text(
                context.dockL10n.safeArea,
                style: theme.bodySm.copyWith(color: colors.foreground),
              ),
            ),
            const SizedBox(width: 6),
            HeroSwitch(
              value: _showSafeArea,
              accentColor: colors.secondary,
              onChanged: (value) => setState(() => _showSafeArea = value),
            ),
          ],
        ),
      ],
    );
  }
}

class _CoordBadge extends StatelessWidget {
  const _CoordBadge({
    required this.axis,
    required this.value,
    required this.colors,
  });

  final String axis;
  final double value;
  final HeroColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: colors.content2,
        borderRadius: BorderRadius.circular(HeroTokens.radiusSm),
        border: Border.all(color: colors.divider, width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text(
            '$axis ',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: colors.primary,
            ),
          ),
          Flexible(
            child: Text(
              _formatPx(value),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: HeroTokens.monoStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: colors.foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AlignmentRulerPainter extends CustomPainter {
  const _AlignmentRulerPainter({
    required this.strings,
    required this.position,
    required this.gridStep,
    required this.safePadding,
    required this.showSafeArea,
    required this.snappedRect,
    required this.isDragging,
    required this.isDark,
  });

  final Offset position;
  final DockLocalizations strings;
  final double gridStep;
  final EdgeInsets safePadding;
  final bool showSafeArea;
  final Rect? snappedRect;
  final bool isDragging;
  final bool isDark;

  static const Color _axisColor = Color(0xFF006FEE);
  static const Color _snapColor = Color(0xFF17C964);
  static const Color _safeColor = Color(0xFF9353D3);

  @override
  void paint(Canvas canvas, Size size) {
    if (gridStep > 0) {
      _drawLayoutGrid(canvas, size, gridStep);
    }

    if (showSafeArea) {
      _drawSafeAreaTints(canvas, size, safePadding);
    }

    if (snappedRect != null) {
      canvas.drawRect(
        snappedRect!,
        Paint()
          ..color = _snapColor.withValues(alpha: 0.08)
          ..style = PaintingStyle.fill,
      );
      canvas.drawRect(
        snappedRect!,
        Paint()
          ..color = _snapColor
          ..strokeWidth = 1.5
          ..style = PaintingStyle.stroke,
      );
    }

    _drawCrosshair(canvas, size, position);
  }

  void _drawLayoutGrid(Canvas canvas, Size size, double step) {
    final minorPaint = Paint()
      ..color = _axisColor.withValues(alpha: isDark ? 0.14 : 0.11)
      ..strokeWidth = 0.75;
    final majorPaint = Paint()
      ..color = _axisColor.withValues(alpha: isDark ? 0.28 : 0.22)
      ..strokeWidth = 1.0;

    final majorStep = step * 4;
    for (double x = 0; x <= size.width; x += step) {
      final isMajor = (x % majorStep).abs() < 0.01;
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        isMajor ? majorPaint : minorPaint,
      );
    }
    for (double y = 0; y <= size.height; y += step) {
      final isMajor = (y % majorStep).abs() < 0.01;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        isMajor ? majorPaint : minorPaint,
      );
    }
  }

  void _drawSafeAreaTints(Canvas canvas, Size size, EdgeInsets padding) {
    final fillPaint = Paint()
      ..color = _safeColor.withValues(alpha: 0.20)
      ..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = _safeColor.withValues(alpha: 0.75)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    void drawRegion(Rect rect, String label) {
      if (rect.width <= 0.5 || rect.height <= 0.5) {
        return;
      }
      canvas.drawRect(rect, fillPaint);
      canvas.drawRect(rect, borderPaint);
      _drawDistancePill(
        canvas: canvas,
        canvasSize: size,
        center: rect.center,
        text: label,
        background: _safeColor,
        foreground: Colors.white,
      );
    }

    if (padding.top > 0) {
      drawRegion(
        Rect.fromLTWH(0, 0, size.width, padding.top),
        strings.topPadding(_formatPx(padding.top)),
      );
    }
    if (padding.bottom > 0) {
      drawRegion(
        Rect.fromLTWH(
          0,
          size.height - padding.bottom,
          size.width,
          padding.bottom,
        ),
        strings.bottomPadding(_formatPx(padding.bottom)),
      );
    }
    if (padding.left > 0) {
      drawRegion(
        Rect.fromLTWH(
          0,
          padding.top,
          padding.left,
          math.max(0.0, size.height - padding.top - padding.bottom),
        ),
        '${strings.leftAxis} ${_formatPx(padding.left)}',
      );
    }
    if (padding.right > 0) {
      drawRegion(
        Rect.fromLTWH(
          size.width - padding.right,
          padding.top,
          padding.right,
          math.max(0.0, size.height - padding.top - padding.bottom),
        ),
        '${strings.rightAxis} ${_formatPx(padding.right)}',
      );
    }
  }

  void _drawCrosshair(Canvas canvas, Size size, Offset pos) {
    final linePaint = Paint()
      ..color = _axisColor
      ..strokeWidth = 1.5;

    // Horizontal & vertical lines spanning the canvas
    canvas.drawLine(Offset(0, pos.dy), Offset(size.width, pos.dy), linePaint);
    canvas.drawLine(Offset(pos.dx, 0), Offset(pos.dx, size.height), linePaint);

    // Ruler graduation ticks every 10px (minor) & 50px (major)
    final tickPaint = Paint()
      ..color = _axisColor.withValues(alpha: 0.72)
      ..strokeWidth = 1.0;

    for (double x = 0; x <= size.width; x += 10) {
      final isMajor = (x % 50).abs() < 0.01;
      final tickLen = isMajor ? 7.0 : 3.5;
      canvas.drawLine(
        Offset(x, pos.dy - tickLen),
        Offset(x, pos.dy + tickLen),
        tickPaint,
      );
    }

    for (double y = 0; y <= size.height; y += 10) {
      final isMajor = (y % 50).abs() < 0.01;
      final tickLen = isMajor ? 7.0 : 3.5;
      canvas.drawLine(
        Offset(pos.dx - tickLen, y),
        Offset(pos.dx + tickLen, y),
        tickPaint,
      );
    }

    // Center draggable reticle handle
    final handleRadius = isDragging ? 15.0 : 12.0;
    canvas.drawCircle(
      pos,
      handleRadius + 2,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawCircle(
      pos,
      handleRadius,
      Paint()
        ..color = _axisColor.withValues(alpha: 0.22)
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      pos,
      handleRadius,
      Paint()
        ..color = Colors.white
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke,
    );
    canvas.drawCircle(
      pos,
      handleRadius,
      Paint()
        ..color = _axisColor
        ..strokeWidth = 1.2
        ..style = PaintingStyle.stroke,
    );
    canvas.drawCircle(pos, 3.0, Paint()..color = _axisColor);

    // Left / Right / Top / Bottom pixel distance pills along the lines
    final leftDist = pos.dx;
    final rightDist = size.width - pos.dx;
    final topDist = pos.dy;
    final bottomDist = size.height - pos.dy;

    const double minClearance = 34.0;

    if (leftDist >= 1.0) {
      final pillX = math.min(pos.dx / 2, pos.dx - minClearance);
      if (pillX >= 12.0) {
        _drawDistancePill(
          canvas: canvas,
          canvasSize: size,
          center: Offset(pillX, pos.dy),
          text: _formatPx(leftDist),
          background: _axisColor,
          foreground: Colors.white,
        );
      }
    }

    if (rightDist >= 1.0) {
      final pillX = math.max((pos.dx + size.width) / 2, pos.dx + minClearance);
      if (pillX <= size.width - 12.0) {
        _drawDistancePill(
          canvas: canvas,
          canvasSize: size,
          center: Offset(pillX, pos.dy),
          text: _formatPx(rightDist),
          background: _axisColor,
          foreground: Colors.white,
        );
      }
    }

    if (topDist >= 1.0) {
      final pillY = math.min(pos.dy / 2, pos.dy - minClearance);
      if (pillY >= 10.0) {
        _drawDistancePill(
          canvas: canvas,
          canvasSize: size,
          center: Offset(pos.dx, pillY),
          text: _formatPx(topDist),
          background: _axisColor,
          foreground: Colors.white,
        );
      }
    }

    if (bottomDist >= 1.0) {
      final pillY = math.max((pos.dy + size.height) / 2, pos.dy + minClearance);
      if (pillY <= size.height - 10.0) {
        _drawDistancePill(
          canvas: canvas,
          canvasSize: size,
          center: Offset(pos.dx, pillY),
          text: _formatPx(bottomDist),
          background: _axisColor,
          foreground: Colors.white,
        );
      }
    }
  }

  void _drawDistancePill({
    required Canvas canvas,
    required Size canvasSize,
    required Offset center,
    required String text,
    required Color background,
    required Color foreground,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: HeroTokens.monoStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: foreground,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();

    final pillW = tp.width + 10;
    final pillH = tp.height + 4;
    final double left = (center.dx - pillW / 2)
        .clamp(4.0, math.max(4.0, canvasSize.width - pillW - 4))
        .toDouble();
    final double top = (center.dy - pillH / 2)
        .clamp(4.0, math.max(4.0, canvasSize.height - pillH - 4))
        .toDouble();

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(left, top, pillW, pillH),
      const Radius.circular(999),
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawRRect(rrect, Paint()..color = background);
    tp.paint(canvas, Offset(left + 5, top + 2));
  }

  @override
  bool shouldRepaint(_AlignmentRulerPainter oldDelegate) {
    return oldDelegate.strings != strings ||
        oldDelegate.position != position ||
        oldDelegate.gridStep != gridStep ||
        oldDelegate.safePadding != safePadding ||
        oldDelegate.showSafeArea != showSafeArea ||
        oldDelegate.snappedRect != snappedRect ||
        oldDelegate.isDragging != isDragging ||
        oldDelegate.isDark != isDark;
  }
}

String _formatPx(double value) {
  if ((value - value.roundToDouble()).abs() < 0.05) {
    return '${value.round()}';
  }
  return value.toStringAsFixed(1);
}
