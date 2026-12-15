import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Icons;

import '../core/debug_kit_controller.dart';
import '../l10n/dock_locale.dart';
import '../theme/hero_theme.dart';
import '../theme/hero_tokens.dart';
import '../tools/tool_labels.dart';
import '../ui/hero_surface.dart';
import '../ui/toolbar_action.dart';
import 'dock_builder.dart';

/// Compact draggable frosted glass bar displayed while a canvas overlay tool
/// is active, providing quick Dock return and Exit controls.
class FloatingOverlayBar extends StatefulWidget {
  /// Creates a [FloatingOverlayBar].
  const FloatingOverlayBar({super.key, required this.controller});

  /// DebugKit controller managing the active overlay tool.
  final DebugKitController controller;

  @override
  State<FloatingOverlayBar> createState() => _FloatingOverlayBarState();
}

class _FloatingOverlayBarState extends State<FloatingOverlayBar> {
  final GlobalKey _barKey = GlobalKey();

  Size _barSize = const Size(260, 44);
  Offset? _dragOffset;

  @override
  void initState() {
    super.initState();
    _scheduleMeasure();
  }

  void _scheduleMeasure() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final box = _barKey.currentContext?.findRenderObject() as RenderBox?;
      if (box != null && box.hasSize && box.size != _barSize) {
        setState(() {
          _barSize = box.size;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return DockBuilder(
      controller: widget.controller,
      builder: (BuildContext context) {
        final tool = widget.controller.activeOverlayTool;
        if (tool == null) {
          return const SizedBox.shrink();
        }

        final theme = HeroThemeScope.of(context);
        final colors = theme.colors;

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
              screenW - mq.padding.right - _barSize.width - 12.0,
            );
            final minY = mq.padding.top + 10.0;
            final maxY = math.max(
              minY,
              screenH - mq.padding.bottom - _barSize.height - 12.0,
            );

            final initialLeft = ((screenW - _barSize.width) / 2).clamp(
              minX,
              maxX,
            );
            final left = (_dragOffset?.dx ?? initialLeft).clamp(minX, maxX);
            final top = (_dragOffset?.dy ?? minY).clamp(minY, maxY);

            final maxBarWidth = math.max(
              220.0,
              screenW - mq.padding.horizontal - 24.0,
            );

            final compact = ToolbarAction.useIcons(context, maxBarWidth);
            return Stack(
              fit: StackFit.expand,
              children: <Widget>[
                Positioned(
                  left: left,
                  top: top,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onPanStart: (_) {
                      setState(() {
                        _dragOffset = Offset(left, top);
                      });
                    },
                    onPanUpdate: (DragUpdateDetails details) {
                      setState(() {
                        final current = _dragOffset ?? Offset(left, top);
                        _dragOffset = Offset(
                          (current.dx + details.delta.dx).clamp(minX, maxX),
                          (current.dy + details.delta.dy).clamp(minY, maxY),
                        );
                      });
                    },
                    child: NotificationListener<SizeChangedLayoutNotification>(
                      onNotification: (_) {
                        _scheduleMeasure();
                        return false;
                      },
                      child: SizeChangedLayoutNotifier(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: maxBarWidth),
                          child: HeroGlassSurface(
                            key: _barKey,
                            borderRadius: HeroTokens.radiusPill,
                            padding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Icon(
                                  Icons.drag_indicator_rounded,
                                  size: 14,
                                  color: colors.foregroundSubtle,
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  tool.icon,
                                  size: 16,
                                  color: colors.primary,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    tool.labels(context).title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.titleSm.copyWith(
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ToolbarAction(
                                  compact: compact,
                                  label: context.dockL10n.dock,
                                  icon: Icons.grid_view_rounded,
                                  onPressed: () => widget.controller
                                      .closeActiveOverlayTool(reopenDock: true),
                                ),
                                const SizedBox(width: 6),
                                ToolbarAction(
                                  compact: compact,
                                  label: context.dockL10n.exit,
                                  icon: Icons.close_rounded,
                                  destructive: true,
                                  onPressed: () => widget.controller
                                      .closeActiveOverlayTool(),
                                ),
                              ],
                            ),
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
      },
    );
  }
}
