import 'dart:math' as math;
import 'dart:ui' as ui;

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
import '../../ui/hero_pressable.dart';
import '../../ui/hero_surface.dart';
import '../../ui/hero_toast.dart';

/// Impeller- and Skia-compatible pixel color sampler with a 9×9 magnified
/// loupe, HEX/RGB/HSL readouts, luminance check, and recent swatches.
class ColorLoupeTool extends DebugTool {
  /// Creates a [ColorLoupeTool].
  const ColorLoupeTool();

  @override
  String get id => 'color_loupe';

  @override
  String get title => 'Color Loupe';

  @override
  String get subtitle => 'Pick a screen color';

  @override
  IconData get icon => Icons.colorize_rounded;

  @override
  DebugToolCategory get category => DebugToolCategory.inspect;

  @override
  DebugToolDisplayMode get displayMode => DebugToolDisplayMode.canvasOverlay;

  @override
  List<String> get keywords => const <String>[
    'color',
    'picker',
    'loupe',
    'eyedropper',
    'hex',
    'rgb',
    'hsl',
  ];

  @override
  Widget buildOverlay(BuildContext context, DebugKitController controller) {
    return _ColorLoupeOverlay(controller: controller);
  }
}

class _PixelSnapshot {
  const _PixelSnapshot({
    required this.bytes,
    required this.width,
    required this.height,
    required this.dpr,
  });

  final Uint8List bytes;
  final int width;
  final int height;
  final double dpr;

  Color? colorAtPixel(int px, int py) {
    if (px < 0 || py < 0 || px >= width || py >= height) {
      return null;
    }
    final offset = (py * width + px) * 4;
    if (offset + 3 >= bytes.length) {
      return null;
    }
    final r = bytes[offset];
    final g = bytes[offset + 1];
    final b = bytes[offset + 2];
    final a = bytes[offset + 3];
    return Color.fromARGB(a, r, g, b);
  }
}

class _ColorLoupeOverlay extends StatefulWidget {
  const _ColorLoupeOverlay({required this.controller});

  final DebugKitController controller;

  @override
  State<_ColorLoupeOverlay> createState() => _ColorLoupeOverlayState();
}

class _ColorLoupeOverlayState extends State<_ColorLoupeOverlay> {
  final GlobalKey _canvasKey = GlobalKey();

  _PixelSnapshot? _snapshot;
  bool _isCapturing = false;
  String Function(DockLocalizations)? _captureError;

  Offset? _pointerInCanvas;
  int? _samplePx;
  int? _samplePy;
  Color? _activeColor;

  final List<Color> _recentColors = <Color>[];
  bool _dockAtTop = false;
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _captureSnapshot();
      }
    });
  }

  RenderRepaintBoundary? _hostBoundary() {
    final ro = widget.controller.hostBoundaryKey.currentContext
        ?.findRenderObject();
    if (ro is RenderRepaintBoundary &&
        ro.attached &&
        ro.hasSize &&
        !ro.size.isEmpty) {
      return ro;
    }
    return null;
  }

  RenderBox? _canvasBox() {
    final ro = _canvasKey.currentContext?.findRenderObject();
    if (ro is RenderBox && ro.attached && ro.hasSize) {
      return ro;
    }
    return null;
  }

  Future<void> _captureSnapshot({bool notify = false}) async {
    if (_isCapturing || !mounted) {
      return;
    }
    final dpr = MediaQuery.devicePixelRatioOf(context).clamp(1.0, 4.0);
    setState(() {
      _isCapturing = true;
      _captureError = null;
    });

    ui.Image? image;
    try {
      var boundary = _hostBoundary();
      if (boundary == null) {
        if (!mounted) {
          return;
        }
        setState(() {
          _isCapturing = false;
          _captureError = (strings) => strings.hostNotReady;
        });
        return;
      }

      if (boundary.debugNeedsPaint) {
        WidgetsBinding.instance.ensureVisualUpdate();
        await WidgetsBinding.instance.endOfFrame;
        if (!mounted) {
          return;
        }
        boundary = _hostBoundary();
        if (boundary == null) {
          setState(() {
            _isCapturing = false;
            _captureError = (strings) => strings.hostUnavailable;
          });
          return;
        }
      }

      final boundarySize = boundary.size;
      image = await boundary.toImage(pixelRatio: dpr);
      final byteData = await image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );
      if (!mounted) {
        return;
      }
      if (byteData == null) {
        setState(() {
          _isCapturing = false;
          _captureError = (strings) => strings.bufferUnavailable;
        });
        return;
      }

      final bytes = byteData.buffer.asUint8List(
        byteData.offsetInBytes,
        byteData.lengthInBytes,
      );
      final nextSnapshot = _PixelSnapshot(
        bytes: bytes,
        width: image.width,
        height: image.height,
        dpr: dpr,
      );

      setState(() {
        _snapshot = nextSnapshot;
        _isCapturing = false;
        _captureError = null;
      });

      if (_pointerInCanvas != null) {
        final canvasBox = _canvasBox();
        if (canvasBox != null) {
          _sampleAtGlobalPosition(
            canvasBox.localToGlobal(_pointerInCanvas!),
            commitToHistory: false,
          );
        }
      } else {
        final centerGlobal = boundary.localToGlobal(
          Offset(boundarySize.width / 2, boundarySize.height / 2),
        );
        _sampleAtGlobalPosition(centerGlobal, commitToHistory: false);
      }

      if (notify) {
        widget.controller.showToast(
          context.dockL10n.frameCaptured(
            nextSnapshot.width,
            nextSnapshot.height,
          ),
          tone: HeroToastTone.info,
        );
      }
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isCapturing = false;
        _captureError = (strings) => strings.captureFailed;
      });
    } finally {
      image?.dispose();
    }
  }

  void _sampleAtGlobalPosition(
    Offset globalPosition, {
    required bool commitToHistory,
  }) {
    final snapshot = _snapshot;
    final boundary = _hostBoundary();
    final canvasBox = _canvasBox();
    if (snapshot == null || boundary == null || canvasBox == null) {
      return;
    }

    final hostLocal = boundary.globalToLocal(globalPosition);
    if (!(Offset.zero & boundary.size).contains(hostLocal)) {
      return;
    }

    final px = ((hostLocal.dx / boundary.size.width) * snapshot.width)
        .floor()
        .clamp(0, snapshot.width - 1);
    final py = ((hostLocal.dy / boundary.size.height) * snapshot.height)
        .floor()
        .clamp(0, snapshot.height - 1);

    final color = snapshot.colorAtPixel(px, py);
    if (color == null) {
      return;
    }

    final canvasLocal = canvasBox.globalToLocal(globalPosition);
    setState(() {
      _pointerInCanvas = canvasLocal;
      _samplePx = px;
      _samplePy = py;
      _activeColor = color;
    });

    if (commitToHistory) {
      _recordRecentColor(color);
    }
  }

  void _recordRecentColor(Color color) {
    final targetArgb = color.toARGB32();
    setState(() {
      _recentColors.removeWhere((item) => item.toARGB32() == targetArgb);
      _recentColors.insert(0, color);
      if (_recentColors.length > 6) {
        _recentColors.removeRange(6, _recentColors.length);
      }
    });
  }

  void _copyText(String value, String toastLabel) {
    Clipboard.setData(ClipboardData(text: value));
    widget.controller.showToast(
      context.dockL10n.copied(toastLabel),
      tone: HeroToastTone.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = HeroThemeScope.of(context);
    final colors = theme.colors;
    final mq = MediaQuery.of(context);

    final activeColor = _activeColor;
    final hexLabel = activeColor == null ? '#------' : _formatHex(activeColor);
    final rgbLabel = activeColor == null
        ? 'rgb(-, -, -)'
        : _formatRgb(activeColor);
    final hslLabel = activeColor == null
        ? 'hsl(-, -%, -%)'
        : _formatHsl(activeColor);

    return Stack(
      children: <Widget>[
        Positioned.fill(
          key: _canvasKey,
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTapDown: (details) {
              _sampleAtGlobalPosition(
                details.globalPosition,
                commitToHistory: true,
              );
            },
            onPanStart: (details) {
              setState(() => _isDragging = true);
              _sampleAtGlobalPosition(
                details.globalPosition,
                commitToHistory: false,
              );
            },
            onPanUpdate: (details) {
              _sampleAtGlobalPosition(
                details.globalPosition,
                commitToHistory: false,
              );
            },
            onPanEnd: (_) {
              setState(() => _isDragging = false);
              if (_activeColor != null) {
                _recordRecentColor(_activeColor!);
              }
            },
            onPanCancel: () {
              setState(() => _isDragging = false);
            },
            child: CustomPaint(
              painter: _ColorLoupePainter(
                snapshot: _snapshot,
                pointer: _pointerInCanvas,
                samplePx: _samplePx,
                samplePy: _samplePy,
                activeColor: activeColor,
                hexLabel: hexLabel,
                topSafeInset: mq.padding.top,
                isDragging: _isDragging,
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
                  _buildHeader(colors: colors, activeColor: activeColor),
                  const SizedBox(height: HeroTokens.space2),
                  _buildSwatchDetails(
                    theme: theme,
                    activeColor: activeColor,
                    hexLabel: hexLabel,
                    rgbLabel: rgbLabel,
                    hslLabel: hslLabel,
                  ),
                  if (_captureError != null) ...<Widget>[
                    const SizedBox(height: HeroTokens.space2),
                    Text(
                      _captureError!(context.dockL10n),
                      style: theme.bodySm.copyWith(color: colors.danger),
                    ),
                  ],
                  const SizedBox(height: HeroTokens.space2),
                  _buildActions(activeColor: activeColor, hexLabel: hexLabel),
                  if (_recentColors.isNotEmpty) ...<Widget>[
                    const SizedBox(height: HeroTokens.space2),
                    _buildRecentSwatches(theme: theme),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader({
    required HeroColorScheme colors,
    required Color? activeColor,
  }) {
    final String statusText;
    if (_isCapturing) {
      statusText = context.dockL10n.capturing;
    } else if (_samplePx != null && _samplePy != null && _snapshot != null) {
      statusText =
          'px ($_samplePx, $_samplePy) · ${_snapshot!.dpr.toStringAsFixed(1)}x';
    } else {
      statusText = context.dockL10n.pickColor;
    }

    final lum = activeColor?.computeLuminance();
    final lumLabel = lum == null
        ? null
        : context.dockL10n.luminance(
            (lum * 100).round(),
            lum > 0.179 ? context.dockL10n.light : context.dockL10n.dark,
          );

    return Row(
      children: <Widget>[
        Icon(Icons.colorize_rounded, size: 16, color: colors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Wrap(
            spacing: 6,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              HeroChip(
                label: statusText,
                tone: HeroChipTone.primary,
                compact: true,
              ),
              if (lumLabel != null)
                HeroChip(
                  label: lumLabel,
                  tone: HeroChipTone.neutral,
                  variant: HeroChipVariant.bordered,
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
          tooltip: context.dockL10n.closeLoupe,
          onPressed: () => widget.controller.closeActiveOverlayTool(),
        ),
      ],
    );
  }

  Widget _buildSwatchDetails({
    required HeroThemeData theme,
    required Color? activeColor,
    required String hexLabel,
    required String rgbLabel,
    required String hslLabel,
  }) {
    final colors = theme.colors;

    return Row(
      children: <Widget>[
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: activeColor ?? colors.content2,
            borderRadius: BorderRadius.circular(HeroTokens.radiusMd),
            border: Border.all(
              color: activeColor != null
                  ? colors.foreground.withValues(alpha: 0.25)
                  : colors.divider,
              width: 1.5,
            ),
          ),
        ),
        const SizedBox(width: HeroTokens.space3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                hexLabel,
                style: HeroTokens.monoStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: colors.foreground,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$rgbLabel   $hslLabel',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: HeroTokens.monoStyle(
                  fontSize: 11,
                  color: colors.foregroundMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActions({
    required Color? activeColor,
    required String hexLabel,
  }) {
    final dartColorCode = activeColor == null
        ? null
        : 'Color(0x${activeColor.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()})';

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: <Widget>[
        HeroButton(
          label: context.dockL10n.copyHex,
          icon: Icons.content_copy_rounded,
          size: HeroButtonSize.sm,
          variant: HeroButtonVariant.flat,
          onPressed: activeColor == null
              ? null
              : () => _copyText(hexLabel, hexLabel),
        ),
        HeroButton(
          label: context.dockL10n.copyColor,
          icon: Icons.code_rounded,
          size: HeroButtonSize.sm,
          variant: HeroButtonVariant.flat,
          onPressed: dartColorCode == null
              ? null
              : () => _copyText(dartColorCode, dartColorCode),
        ),
        HeroButton(
          label: context.dockL10n.refresh,
          icon: Icons.refresh_rounded,
          size: HeroButtonSize.sm,
          variant: HeroButtonVariant.bordered,
          onPressed: _isCapturing ? null : () => _captureSnapshot(notify: true),
        ),
      ],
    );
  }

  Widget _buildRecentSwatches({required HeroThemeData theme}) {
    final colors = theme.colors;
    return Row(
      children: <Widget>[
        Text(context.dockL10n.recent, style: theme.labelXs),
        const SizedBox(width: 8),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _recentColors
                  .map((swatch) {
                    final hex = _formatHex(swatch);
                    final isSelected =
                        _activeColor?.toARGB32() == swatch.toARGB32();
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: HeroPressable(
                        onTap: () {
                          setState(() => _activeColor = swatch);
                          _copyText(hex, hex);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: colors.content2,
                            borderRadius: BorderRadius.circular(
                              HeroTokens.radiusPill,
                            ),
                            border: Border.all(
                              color: isSelected
                                  ? colors.primary
                                  : colors.divider,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: swatch,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: colors.foreground.withValues(
                                      alpha: 0.25,
                                    ),
                                    width: 1,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                hex,
                                style: HeroTokens.monoStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: colors.foreground,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  })
                  .toList(growable: false),
            ),
          ),
        ),
      ],
    );
  }
}

class _ColorLoupePainter extends CustomPainter {
  const _ColorLoupePainter({
    required this.snapshot,
    required this.pointer,
    required this.samplePx,
    required this.samplePy,
    required this.activeColor,
    required this.hexLabel,
    required this.topSafeInset,
    required this.isDragging,
  });

  final _PixelSnapshot? snapshot;
  final Offset? pointer;
  final int? samplePx;
  final int? samplePy;
  final Color? activeColor;
  final String hexLabel;
  final double topSafeInset;
  final bool isDragging;

  static const int _gridCount = 9;
  static const int _halfGrid = 4;
  static const double _cellSize = 14.0;
  static const double _loupeSize = _gridCount * _cellSize;

  @override
  void paint(Canvas canvas, Size size) {
    final ptr = pointer;
    final snap = snapshot;
    final px = samplePx;
    final py = samplePy;

    if (ptr == null || snap == null || px == null || py == null) {
      return;
    }

    // Target pixel indicator ring at exact pointer location
    canvas.drawCircle(
      ptr,
      7.0,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.55)
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke,
    );
    canvas.drawCircle(
      ptr,
      7.0,
      Paint()
        ..color = Colors.white
        ..strokeWidth = 1.3
        ..style = PaintingStyle.stroke,
    );

    const double gapFromPointer = 32.0;
    final double left = (ptr.dx - _loupeSize / 2).clamp(
      12.0,
      math.max(12.0, size.width - _loupeSize - 12.0),
    );
    double top = ptr.dy - gapFromPointer - _loupeSize;
    if (top < topSafeInset + 10.0) {
      top = (ptr.dy + gapFromPointer).clamp(
        12.0,
        math.max(12.0, size.height - _loupeSize - 28.0),
      );
    }

    final loupeRect = Rect.fromLTWH(left, top, _loupeSize, _loupeSize);
    final loupeRRect = RRect.fromRectAndRadius(
      loupeRect,
      const Radius.circular(18),
    );

    // Shadow behind the floating loupe
    canvas.drawRRect(
      loupeRRect.shift(const Offset(0, 6)),
      Paint()
        ..color = Colors.black.withValues(alpha: isDragging ? 0.36 : 0.28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );

    canvas.save();
    canvas.clipRRect(loupeRRect);

    // Draw 9x9 pixel grid
    final pixelPaint = Paint()..style = PaintingStyle.fill;
    for (var dy = -_halfGrid; dy <= _halfGrid; dy++) {
      for (var dx = -_halfGrid; dx <= _halfGrid; dx++) {
        final cellX = left + (dx + _halfGrid) * _cellSize;
        final cellY = top + (dy + _halfGrid) * _cellSize;
        final cellRect = Rect.fromLTWH(
          cellX,
          cellY,
          _cellSize + 0.4,
          _cellSize + 0.4,
        );

        final sampled = snap.colorAtPixel(px + dx, py + dy);
        if (sampled != null) {
          pixelPaint.color = sampled;
        } else {
          final checkerLight = (dx + dy).isEven;
          pixelPaint.color = checkerLight
              ? const Color(0xFF27272A)
              : const Color(0xFF18181B);
        }
        canvas.drawRect(cellRect, pixelPaint);
      }
    }

    // Crisp hairline grid lines
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.16)
      ..strokeWidth = 0.5;
    for (var i = 1; i < _gridCount; i++) {
      final offset = i * _cellSize;
      canvas.drawLine(
        Offset(left + offset, top),
        Offset(left + offset, top + _loupeSize),
        gridPaint,
      );
      canvas.drawLine(
        Offset(left, top + offset),
        Offset(left + _loupeSize, top + offset),
        gridPaint,
      );
    }

    // Center pixel crosshair reticle
    final centerRect = Rect.fromLTWH(
      left + _halfGrid * _cellSize,
      top + _halfGrid * _cellSize,
      _cellSize,
      _cellSize,
    );
    canvas.drawRect(
      centerRect.inflate(0.5),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.75)
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke,
    );
    canvas.drawRect(
      centerRect,
      Paint()
        ..color = Colors.white
        ..strokeWidth = 1.4
        ..style = PaintingStyle.stroke,
    );

    canvas.restore();

    // Outer frame border
    canvas.drawRRect(
      loupeRRect,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.45)
        ..strokeWidth = 2.4
        ..style = PaintingStyle.stroke,
    );
    canvas.drawRRect(
      loupeRRect,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.85)
        ..strokeWidth = 1.2
        ..style = PaintingStyle.stroke,
    );

    // Compact swatch + HEX badge under the loupe
    final tp = TextPainter(
      text: TextSpan(
        text: hexLabel,
        style: HeroTokens.monoStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();

    final hasDot = activeColor != null;
    final badgeW = tp.width + (hasDot ? 26 : 14);
    final badgeH = tp.height + 6;
    final badgeLeft = left + (_loupeSize - badgeW) / 2;
    final double badgeTop = (top + _loupeSize + 6)
        .clamp(8.0, math.max(8.0, size.height - badgeH - 8.0))
        .toDouble();
    final badgeRRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(badgeLeft, badgeTop, badgeW, badgeH),
      const Radius.circular(999),
    );
    canvas.drawRRect(
      badgeRRect,
      Paint()..color = const Color(0xFF0F1014).withValues(alpha: 0.90),
    );
    canvas.drawRRect(
      badgeRRect,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.16)
        ..strokeWidth = 1
        ..style = PaintingStyle.stroke,
    );
    if (hasDot) {
      final dotCenter = Offset(badgeLeft + 10, badgeTop + badgeH / 2);
      canvas.drawCircle(dotCenter, 4.5, Paint()..color = activeColor!);
      canvas.drawCircle(
        dotCenter,
        4.5,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.5)
          ..strokeWidth = 0.8
          ..style = PaintingStyle.stroke,
      );
      tp.paint(canvas, Offset(badgeLeft + 19, badgeTop + 3));
    } else {
      tp.paint(canvas, Offset(badgeLeft + 7, badgeTop + 3));
    }
  }

  @override
  bool shouldRepaint(_ColorLoupePainter oldDelegate) {
    return oldDelegate.snapshot != snapshot ||
        oldDelegate.pointer != pointer ||
        oldDelegate.samplePx != samplePx ||
        oldDelegate.samplePy != samplePy ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.hexLabel != hexLabel ||
        oldDelegate.topSafeInset != topSafeInset ||
        oldDelegate.isDragging != isDragging;
  }
}

int _channel8(double component) => (component * 255.0).round().clamp(0, 255);

String _formatHex(Color color) {
  final r = _channel8(color.r).toRadixString(16).padLeft(2, '0');
  final g = _channel8(color.g).toRadixString(16).padLeft(2, '0');
  final b = _channel8(color.b).toRadixString(16).padLeft(2, '0');
  return '#${r.toUpperCase()}${g.toUpperCase()}${b.toUpperCase()}';
}

String _formatRgb(Color color) {
  final r = _channel8(color.r);
  final g = _channel8(color.g);
  final b = _channel8(color.b);
  return 'rgb($r, $g, $b)';
}

String _formatHsl(Color color) {
  final r = _channel8(color.r) / 255.0;
  final g = _channel8(color.g) / 255.0;
  final b = _channel8(color.b) / 255.0;

  final maxC = math.max(r, math.max(g, b));
  final minC = math.min(r, math.min(g, b));
  final delta = maxC - minC;
  final l = (maxC + minC) / 2.0;

  var h = 0.0;
  var s = 0.0;

  if (delta > 0.00001) {
    s = l > 0.5 ? delta / (2.0 - maxC - minC) : delta / (maxC + minC);
    if (maxC == r) {
      h = ((g - b) / delta) + (g < b ? 6.0 : 0.0);
    } else if (maxC == g) {
      h = ((b - r) / delta) + 2.0;
    } else {
      h = ((r - g) / delta) + 4.0;
    }
    h *= 60.0;
  }

  final hDeg = h.round() % 360;
  final sPct = (s * 100.0).round().clamp(0, 100);
  final lPct = (l * 100.0).round().clamp(0, 100);
  return 'hsl($hDeg, $sPct%, $lPct%)';
}
