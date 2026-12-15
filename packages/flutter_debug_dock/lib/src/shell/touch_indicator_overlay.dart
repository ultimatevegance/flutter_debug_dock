import 'package:flutter/widgets.dart';

import '../theme/hero_tokens.dart';

/// Renders translucent touch rings and coordinate badges for active pointers
/// above the host application subtree when [enabled] is `true`.
class TouchIndicatorListener extends StatefulWidget {
  /// Creates a [TouchIndicatorListener].
  const TouchIndicatorListener({
    super.key,
    required this.enabled,
    required this.child,
  });

  /// Whether live pointer rings and coordinate badges are drawn.
  final bool enabled;

  /// Host widget subtree beneath the touch indicator overlay.
  final Widget child;

  @override
  State<TouchIndicatorListener> createState() => _TouchIndicatorListenerState();
}

class _TouchIndicatorListenerState extends State<TouchIndicatorListener> {
  final Map<int, Offset> _activePointers = <int, Offset>{};
  int _version = 0;

  @override
  void didUpdateWidget(TouchIndicatorListener oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled && oldWidget.enabled && _activePointers.isNotEmpty) {
      _activePointers.clear();
      _version++;
    }
  }

  void _onPointerDown(PointerDownEvent event) {
    setState(() {
      _activePointers[event.pointer] = event.localPosition;
      _version++;
    });
  }

  void _onPointerMove(PointerMoveEvent event) {
    if (!_activePointers.containsKey(event.pointer)) {
      return;
    }
    setState(() {
      _activePointers[event.pointer] = event.localPosition;
      _version++;
    });
  }

  void _onPointerEnd(PointerEvent event) {
    if (_activePointers.remove(event.pointer) != null) {
      setState(() {
        _version++;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) {
      return widget.child;
    }

    return Stack(
      fit: StackFit.passthrough,
      alignment: Alignment.topLeft,
      textDirection: TextDirection.ltr,
      children: <Widget>[
        Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: _onPointerDown,
          onPointerMove: _onPointerMove,
          onPointerUp: _onPointerEnd,
          onPointerCancel: _onPointerEnd,
          child: widget.child,
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _TouchIndicatorPainter(
                pointers: Map<int, Offset>.of(_activePointers),
                version: _version,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TouchIndicatorPainter extends CustomPainter {
  const _TouchIndicatorPainter({required this.pointers, required this.version});

  static const Color _accentColor = Color(0xFF006FEE);

  final Map<int, Offset> pointers;
  final int version;

  @override
  void paint(Canvas canvas, Size size) {
    if (pointers.isEmpty) {
      return;
    }

    final haloPaint = Paint()
      ..color = _accentColor.withValues(alpha: 0.16)
      ..style = PaintingStyle.fill;

    final ringPaint = Paint()
      ..color = _accentColor.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    final centerPaint = Paint()
      ..color = _accentColor
      ..style = PaintingStyle.fill;

    final badgeFillPaint = Paint()
      ..color = const Color(0xD909090B)
      ..style = PaintingStyle.fill;

    final badgeBorderPaint = Paint()
      ..color = _accentColor.withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (final Offset pos in pointers.values) {
      canvas.drawCircle(pos, 24, haloPaint);
      canvas.drawCircle(pos, 16, ringPaint);
      canvas.drawCircle(pos, 4, centerPaint);

      final textPainter = TextPainter(
        text: TextSpan(
          text: '(${pos.dx.round()}, ${pos.dy.round()})',
          style: HeroTokens.monoStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: const Color(0xFFFAFAFA),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final badgeW = textPainter.width + 12;
      final badgeH = textPainter.height + 6;
      final maxLeft = size.width > badgeW + 8 ? size.width - badgeW - 4 : 4.0;
      final left = (pos.dx - badgeW / 2).clamp(4.0, maxLeft);
      final preferredTop = pos.dy - 28 - badgeH;
      final top = preferredTop >= 4.0
          ? preferredTop
          : (pos.dy + 26).clamp(
              4.0,
              (size.height - badgeH - 4).clamp(4.0, size.height),
            );

      final rect = Rect.fromLTWH(left, top, badgeW, badgeH);
      final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(6));
      canvas.drawRRect(rrect, badgeFillPaint);
      canvas.drawRRect(rrect, badgeBorderPaint);
      textPainter.paint(canvas, Offset(left + 6, top + 3));
    }
  }

  @override
  bool shouldRepaint(_TouchIndicatorPainter oldDelegate) {
    return oldDelegate.version != version;
  }
}
