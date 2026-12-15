import 'dart:math' as math;

import 'package:material_ui/material_ui.dart'
    show Colors, Icons, Material, MaterialType;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../core/debug_kit_controller.dart';
import '../../core/debug_tool.dart';
import '../../l10n/dock_locale.dart';
import '../../theme/hero_color_scheme.dart';
import '../../theme/hero_theme.dart';
import '../../theme/hero_tokens.dart';
import '../../ui/hero_button.dart';
import '../../ui/hero_chip.dart';
import '../../ui/hero_search_field.dart';
import '../../ui/hero_surface.dart';
import '../../ui/hero_tabs.dart';
import '../../ui/hero_toast.dart';

/// Canvas overlay tool for inspecting Flutter widget bounds, element chains,
/// diagnostics properties, and box-model spacing against a pinned reference.
class WidgetInspectorTool extends DebugTool {
  /// Creates a [WidgetInspectorTool].
  const WidgetInspectorTool();

  @override
  String get id => 'widget_inspector';

  @override
  String get title => 'Widget Inspector';

  @override
  String get subtitle => 'Bounds and spacing';

  @override
  IconData get icon => Icons.account_tree_rounded;

  @override
  DebugToolCategory get category => DebugToolCategory.inspect;

  @override
  DebugToolDisplayMode get displayMode => DebugToolDisplayMode.canvasOverlay;

  @override
  List<String> get keywords => const <String>[
    'widget',
    'tree',
    'bounds',
    'measure',
    'box',
    'diagnostics',
    'render',
  ];

  @override
  Widget buildOverlay(BuildContext context, DebugKitController controller) {
    return _WidgetInspectorOverlay(controller: controller);
  }
}

enum _DetailSection { properties, widgetTree }

class _HitElementCandidate {
  const _HitElementCandidate({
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

class _WidgetInspectorOverlay extends StatefulWidget {
  const _WidgetInspectorOverlay({required this.controller});

  final DebugKitController controller;

  @override
  State<_WidgetInspectorOverlay> createState() =>
      _WidgetInspectorOverlayState();
}

class _WidgetInspectorOverlayState extends State<_WidgetInspectorOverlay> {
  final GlobalKey _canvasKey = GlobalKey();
  final TextEditingController _searchController = TextEditingController();

  Element? _selectedElement;
  Element? _pinnedElement;
  Element? _detailElement;

  bool _dockAtTop = false;
  bool _showChainPanel = false;
  _DetailSection _detailSection = _DetailSection.properties;
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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

  Rect? _rectInCanvas(Element? element, RenderBox? canvasBox) {
    if (element == null || !element.mounted || canvasBox == null) {
      return null;
    }
    final ro = element.renderObject;
    if (ro is! RenderBox || !ro.attached || !ro.hasSize) {
      return null;
    }
    final globalRect = MatrixUtils.transformRect(
      ro.getTransformTo(null),
      Offset.zero & ro.size,
    );
    return Rect.fromPoints(
      canvasBox.globalToLocal(globalRect.topLeft),
      canvasBox.globalToLocal(globalRect.bottomRight),
    );
  }

  Rect? _globalRectOf(Element? element) {
    if (element == null || !element.mounted) {
      return null;
    }
    final ro = element.renderObject;
    if (ro is! RenderBox || !ro.attached || !ro.hasSize) {
      return null;
    }
    return MatrixUtils.transformRect(
      ro.getTransformTo(null),
      Offset.zero & ro.size,
    );
  }

  void _inspectAtGlobalPosition(Offset globalPosition) {
    final hostContext = widget.controller.hostBoundaryKey.currentContext;
    final hostBox = _hostRenderBox();
    if (hostContext == null || hostBox == null || !hostContext.mounted) {
      return;
    }

    final localOffset = hostBox.globalToLocal(globalPosition);
    if (!(Offset.zero & hostBox.size).contains(localOffset)) {
      return;
    }

    final hitResult = BoxHitTestResult();
    hostBox.hitTest(hitResult, position: localOffset);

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

    final candidates = <_HitElementCandidate>[];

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
          ro.attached &&
          ro.hasSize &&
          !ro.size.isEmpty &&
          _isVisibleWithinAncestors(ro, hostBox, globalPosition)) {
        final rect = MatrixUtils.transformRect(
          ro.getTransformTo(null),
          Offset.zero & ro.size,
        );
        if (rect.contains(globalPosition)) {
          candidates.add(
            _HitElementCandidate(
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
      return;
    }

    final nonOccluded = candidates
        .where((candidate) {
          return !_isOccludedByHitTarget(
            candidate.renderBox,
            candidate.paintOrder,
            hitBoxes,
            hostBox,
            renderOrder,
          );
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

    final picked = pool.first.element;
    setState(() {
      _selectedElement = picked;
      _detailElement = picked;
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

  bool _isOccludedByHitTarget(
    RenderBox candidate,
    int candidateOrder,
    Set<RenderBox> hitBoxes,
    RenderBox hostBox,
    Map<RenderObject, int> renderOrder,
  ) {
    for (final hit in hitBoxes) {
      if (hit == hostBox || hit == candidate) {
        continue;
      }
      if (hit is RenderProxyBoxWithHitTestBehavior &&
          hit.behavior == HitTestBehavior.translucent) {
        continue;
      }
      final hitOrder = renderOrder[hit];
      if (hitOrder == null || hitOrder <= candidateOrder) {
        continue;
      }
      if (!_isAncestorOrDescendant(hit, candidate, hostBox)) {
        return true;
      }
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

  List<Element> _buildAncestorChain(Element? element) {
    if (element == null || !element.mounted) {
      return const <Element>[];
    }
    final chain = element.debugGetDiagnosticChain();
    final hostContext = widget.controller.hostBoundaryKey.currentContext;
    if (hostContext is! Element) {
      return chain;
    }
    final stopIndex = chain.indexOf(hostContext);
    if (stopIndex <= 0) {
      return chain;
    }
    return chain.sublist(0, stopIndex);
  }

  void _togglePinReference() {
    if (_pinnedElement != null) {
      setState(() => _pinnedElement = null);
      widget.controller.showToast(context.dockL10n.refCleared);
      return;
    }
    final active = _activeMountedSelected;
    if (active == null) {
      return;
    }
    setState(() => _pinnedElement = active);
    final name = active.widget.runtimeType.toString();
    widget.controller.showToast(
      context.dockL10n.pinnedRef(name),
      tone: HeroToastTone.warning,
    );
  }

  void _copyWidgetType() {
    final active = _activeMountedSelected;
    if (active == null) {
      return;
    }
    final typeName = active.widget.runtimeType.toString();
    Clipboard.setData(ClipboardData(text: typeName));
    widget.controller.showToast(
      context.dockL10n.copied(typeName),
      tone: HeroToastTone.success,
    );
  }

  Element? get _activeMountedSelected {
    final el = _selectedElement;
    if (el != null && el.mounted) {
      return el;
    }
    return null;
  }

  Element? get _activeMountedPinned {
    final el = _pinnedElement;
    if (el != null && el.mounted) {
      return el;
    }
    return null;
  }

  Element? get _activeMountedDetail {
    final el = _detailElement;
    if (el != null && el.mounted) {
      return el;
    }
    return _activeMountedSelected;
  }

  @override
  Widget build(BuildContext context) {
    final theme = HeroThemeScope.of(context);
    final colors = theme.colors;
    final mq = MediaQuery.of(context);

    final selected = _activeMountedSelected;
    final pinned = _activeMountedPinned;
    final detail = _activeMountedDetail;

    final canvasBox = _canvasRenderBox();
    final hostBox = _hostRenderBox();

    final selectedRect = _rectInCanvas(selected, canvasBox);
    final pinnedRect = _rectInCanvas(pinned, canvasBox);
    final selectedGlobalRect = _globalRectOf(selected);
    final hostGlobalRect = hostBox == null
        ? null
        : MatrixUtils.transformRect(
            hostBox.getTransformTo(null),
            Offset.zero & hostBox.size,
          );

    final Rect? displayRect =
        (selectedGlobalRect != null && hostGlobalRect != null)
        ? selectedGlobalRect.translate(
            -hostGlobalRect.left,
            -hostGlobalRect.top,
          )
        : selectedGlobalRect;

    final selectedType = selected?.widget.runtimeType.toString();
    final pinnedType = pinned?.widget.runtimeType.toString();

    return Stack(
      children: <Widget>[
        Positioned.fill(
          key: _canvasKey,
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTapDown: (details) =>
                _inspectAtGlobalPosition(details.globalPosition),
            onPanUpdate: (details) =>
                _inspectAtGlobalPosition(details.globalPosition),
            child: CustomPaint(
              painter: _WidgetInspectorPainter(
                selectedRect: selectedRect,
                displaySelectedRect: displayRect,
                pinnedRect: pinnedRect,
                pinnedLabel: pinnedType == null
                    ? context.dockL10n.referenceA
                    : '${context.dockL10n.referenceA} · $pinnedType',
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
                  _buildHeaderRow(
                    colors: colors,
                    selectedType: selectedType,
                    pinnedType: pinnedType,
                  ),
                  const SizedBox(height: HeroTokens.space2),
                  _buildMetricsRow(
                    theme: theme,
                    selected: selected,
                    displayRect: displayRect,
                  ),
                  const SizedBox(height: HeroTokens.space2),
                  _buildActionRow(selected: selected, pinned: pinned),
                  if (_showChainPanel) ...<Widget>[
                    const SizedBox(height: HeroTokens.space3),
                    Container(height: 1, color: colors.divider),
                    const SizedBox(height: HeroTokens.space2),
                    _buildExpandableChainPanel(
                      theme: theme,
                      detail: detail,
                      maxHeight: (mq.size.height * 0.40).clamp(200.0, 380.0),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeaderRow({
    required HeroColorScheme colors,
    required String? selectedType,
    required String? pinnedType,
  }) {
    return Row(
      children: <Widget>[
        Icon(Icons.account_tree_rounded, size: 16, color: colors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Wrap(
            spacing: 6,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              HeroChip(
                label: selectedType ?? context.dockL10n.tapWidget,
                tone: selectedType == null
                    ? HeroChipTone.neutral
                    : HeroChipTone.primary,
                variant: HeroChipVariant.flat,
                compact: true,
              ),
              if (pinnedType != null)
                HeroChip(
                  label: context.dockL10n.refName(pinnedType),
                  tone: HeroChipTone.warning,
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
          tooltip: context.dockL10n.closeInspector,
          onPressed: () => widget.controller.closeActiveOverlayTool(),
        ),
      ],
    );
  }

  Widget _buildMetricsRow({
    required HeroThemeData theme,
    required Element? selected,
    required Rect? displayRect,
  }) {
    final colors = theme.colors;
    if (selected == null || displayRect == null) {
      return Text(context.dockL10n.inspectHelp, style: theme.bodySm);
    }

    final sizeText =
        '${_formatPx(displayRect.width)} × ${_formatPx(displayRect.height)}';
    final originText =
        '(${_formatPx(displayRect.left)}, ${_formatPx(displayRect.top)})';
    final roName =
        selected.renderObject?.runtimeType.toString() ?? context.dockL10n.none;

    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: <Widget>[
        _MetricPill(
          label: context.dockL10n.size,
          value: sizeText,
          colors: colors,
        ),
        _MetricPill(
          label: context.dockL10n.origin,
          value: originText,
          colors: colors,
        ),
        _MetricPill(
          label: context.dockL10n.render,
          value: roName,
          colors: colors,
        ),
      ],
    );
  }

  Widget _buildActionRow({
    required Element? selected,
    required Element? pinned,
  }) {
    final hasPinned = pinned != null;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: <Widget>[
        HeroButton(
          label: hasPinned
              ? context.dockL10n.clearRef
              : context.dockL10n.pinRef,
          icon: hasPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
          size: HeroButtonSize.sm,
          variant: hasPinned
              ? HeroButtonVariant.flat
              : HeroButtonVariant.bordered,
          accentColor: hasPinned ? const Color(0xFFF5A524) : null,
          onPressed: (selected != null || hasPinned)
              ? _togglePinReference
              : null,
        ),
        HeroButton(
          label: context.dockL10n.copyType,
          icon: Icons.content_copy_rounded,
          size: HeroButtonSize.sm,
          variant: HeroButtonVariant.flat,
          onPressed: selected != null ? _copyWidgetType : null,
        ),
        HeroButton(
          label: context.dockL10n.chainProps,
          icon: _showChainPanel
              ? Icons.unfold_less_rounded
              : Icons.unfold_more_rounded,
          size: HeroButtonSize.sm,
          variant: _showChainPanel
              ? HeroButtonVariant.solid
              : HeroButtonVariant.flat,
          onPressed: selected != null
              ? () => setState(() => _showChainPanel = !_showChainPanel)
              : null,
        ),
      ],
    );
  }

  Widget _buildExpandableChainPanel({
    required HeroThemeData theme,
    required Element? detail,
    required double maxHeight,
  }) {
    final colors = theme.colors;
    final chain = _buildAncestorChain(_activeMountedSelected);
    final query = _searchQuery.trim().toLowerCase();
    final filtered = query.isEmpty
        ? chain
        : chain
              .where(
                (el) => el.widget.runtimeType.toString().toLowerCase().contains(
                  query,
                ),
              )
              .toList(growable: false);

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Material(
            type: MaterialType.transparency,
            child: HeroSearchField(
              controller: _searchController,
              placeholder: context.dockL10n.filterAncestors(chain.length),
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
          ),
          const SizedBox(height: HeroTokens.space2),
          Flexible(
            flex: 2,
            child: Container(
              decoration: BoxDecoration(
                color: colors.content1,
                borderRadius: BorderRadius.circular(HeroTokens.radiusMd),
                border: Border.all(color: colors.divider, width: 1),
              ),
              child: filtered.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(HeroTokens.space3),
                        child: Text(
                          context.dockL10n.noAncestors,
                          style: theme.bodySm,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(6),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 3),
                      itemBuilder: (context, index) {
                        final el = filtered[index];
                        final isCurrentDetail = identical(el, detail);
                        final ro = el.renderObject;
                        final sizeBadge = ro is RenderBox && ro.hasSize
                            ? '${_formatPx(ro.size.width)}×${_formatPx(ro.size.height)}'
                            : null;
                        final keyLabel = el.widget.key?.toString();

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _detailElement = el;
                              _selectedElement = el;
                            });
                          },
                          behavior: HitTestBehavior.opaque,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: isCurrentDetail
                                  ? colors.softTint(colors.primary)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(
                                HeroTokens.radiusSm,
                              ),
                              border: Border.all(
                                color: isCurrentDetail
                                    ? colors.primary.withValues(alpha: 0.45)
                                    : Colors.transparent,
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: <Widget>[
                                Text(
                                  '#$index',
                                  style: HeroTokens.monoStyle(
                                    fontSize: 10,
                                    color: colors.foregroundSubtle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    keyLabel == null
                                        ? el.widget.runtimeType.toString()
                                        : '${el.widget.runtimeType} $keyLabel',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: HeroTokens.monoStyle(
                                      fontSize: 11,
                                      fontWeight: isCurrentDetail
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: isCurrentDetail
                                          ? colors.primary
                                          : colors.foreground,
                                    ),
                                  ),
                                ),
                                if (sizeBadge != null) ...<Widget>[
                                  const SizedBox(width: 6),
                                  Text(
                                    sizeBadge,
                                    style: HeroTokens.monoStyle(
                                      fontSize: 10,
                                      color: colors.foregroundMuted,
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
          if (detail != null && detail.mounted) ...<Widget>[
            const SizedBox(height: HeroTokens.space2),
            HeroTabs<_DetailSection>(
              selectedValue: _detailSection,
              onChanged: (value) => setState(() => _detailSection = value),
              items: <HeroTabItem<_DetailSection>>[
                HeroTabItem<_DetailSection>(
                  value: _DetailSection.properties,
                  label: context.dockL10n.renderProps,
                ),
                const HeroTabItem<_DetailSection>(
                  value: _DetailSection.widgetTree,
                  label: 'toStringDeep()',
                ),
              ],
            ),
            const SizedBox(height: HeroTokens.space2),
            Flexible(
              flex: 3,
              child: _buildDetailBody(theme: theme, detail: detail),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailBody({
    required HeroThemeData theme,
    required Element detail,
  }) {
    final colors = theme.colors;

    if (_detailSection == _DetailSection.properties) {
      final ro = detail.renderObject;
      final props = ro == null
          ? const <DiagnosticsNode>[]
          : ro
                .toDiagnosticsNode()
                .getProperties()
                .where((node) => node.level != DiagnosticLevel.hidden)
                .toList(growable: false);

      return Container(
        decoration: BoxDecoration(
          color: colors.content1,
          borderRadius: BorderRadius.circular(HeroTokens.radiusMd),
          border: Border.all(color: colors.divider, width: 1),
        ),
        child: props.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(HeroTokens.space3),
                  child: Text(context.dockL10n.noProps, style: theme.bodySm),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(8),
                itemCount: props.length,
                separatorBuilder: (_, _) => Container(
                  height: 1,
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  color: colors.divider,
                ),
                itemBuilder: (context, index) {
                  final prop = props[index];
                  final name = prop.name ?? context.dockL10n.property;
                  final desc = prop.toDescription();
                  return GestureDetector(
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: '$name: $desc'));
                      widget.controller.showToast(
                        context.dockL10n.copied(name),
                        tone: HeroToastTone.success,
                      );
                    },
                    behavior: HitTestBehavior.opaque,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          flex: 4,
                          child: Text(
                            name,
                            style: HeroTokens.monoStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: colors.foregroundMuted,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 6,
                          child: Text(
                            desc,
                            style: HeroTokens.monoStyle(
                              fontSize: 11,
                              color: colors.foreground,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      );
    }

    final deepTree = detail.widget.toStringDeep();
    return Container(
      decoration: BoxDecoration(
        color: colors.content1,
        borderRadius: BorderRadius.circular(HeroTokens.radiusMd),
        border: Border.all(color: colors.divider, width: 1),
      ),
      child: Stack(
        children: <Widget>[
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(10, 10, 44, 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Text(
                deepTree,
                style: HeroTokens.monoStyle(
                  fontSize: 11,
                  height: 1.4,
                  color: colors.foreground,
                ),
              ),
            ),
          ),
          Positioned(
            top: 6,
            right: 6,
            child: HeroIconButton(
              icon: Icons.content_copy_rounded,
              size: 28,
              iconSize: 14,
              tooltip: context.dockL10n.copySubtree,
              onPressed: () {
                Clipboard.setData(ClipboardData(text: deepTree));
                widget.controller.showToast(
                  context.dockL10n.copied('widget.toStringDeep()'),
                  tone: HeroToastTone.success,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricPill extends StatelessWidget {
  const _MetricPill({
    required this.label,
    required this.value,
    required this.colors,
  });

  final String label;
  final String value;
  final HeroColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: colors.content2,
        borderRadius: BorderRadius.circular(HeroTokens.radiusSm),
        border: Border.all(color: colors.divider, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            '$label ',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: colors.foregroundSubtle,
            ),
          ),
          Text(
            value,
            style: HeroTokens.monoStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: colors.foreground,
            ),
          ),
        ],
      ),
    );
  }
}

class _WidgetInspectorPainter extends CustomPainter {
  const _WidgetInspectorPainter({
    required this.selectedRect,
    required this.displaySelectedRect,
    required this.pinnedRect,
    required this.pinnedLabel,
    required this.isDark,
  });

  final Rect? selectedRect;
  final Rect? displaySelectedRect;
  final Rect? pinnedRect;
  final String pinnedLabel;
  final bool isDark;

  static const Color _primaryColor = Color(0xFF006FEE);
  static const Color _refColor = Color(0xFFF5A524);

  @override
  void paint(Canvas canvas, Size size) {
    if (pinnedRect != null) {
      _drawBoxHighlight(
        canvas: canvas,
        rect: pinnedRect!,
        color: _refColor,
        dashed: true,
      );
      _drawTagPill(
        canvas: canvas,
        canvasSize: size,
        anchor: pinnedRect!.topLeft,
        text: pinnedLabel,
        background: _refColor,
        foreground: const Color(0xFF18181B),
        preferAbove: true,
      );
    }

    if (selectedRect != null && selectedRect != pinnedRect) {
      _drawBoxHighlight(
        canvas: canvas,
        rect: selectedRect!,
        color: _primaryColor,
        dashed: false,
      );
      final metricsRect = displaySelectedRect ?? selectedRect!;
      final dimText =
          '${_formatPx(metricsRect.width)} × ${_formatPx(metricsRect.height)} '
          '@ (${_formatPx(metricsRect.left)}, ${_formatPx(metricsRect.top)})';
      _drawTagPill(
        canvas: canvas,
        canvasSize: size,
        anchor: selectedRect!.topLeft,
        text: dimText,
        background: _primaryColor,
        foreground: Colors.white,
        preferAbove: true,
      );
    } else if (selectedRect != null && selectedRect == pinnedRect) {
      final metricsRect = displaySelectedRect ?? selectedRect!;
      final dimText =
          '${_formatPx(metricsRect.width)} × ${_formatPx(metricsRect.height)} '
          '@ (${_formatPx(metricsRect.left)}, ${_formatPx(metricsRect.top)})';
      _drawTagPill(
        canvas: canvas,
        canvasSize: size,
        anchor: selectedRect!.bottomLeft,
        text: dimText,
        background: _primaryColor,
        foreground: Colors.white,
        preferAbove: false,
      );
    }

    if (pinnedRect != null) {
      if (selectedRect != null && selectedRect != pinnedRect) {
        _drawBoxToBoxMeasurements(
          canvas: canvas,
          canvasSize: size,
          a: pinnedRect!,
          b: selectedRect!,
        );
      } else {
        _drawBoxToScreenMeasurements(
          canvas: canvas,
          canvasSize: size,
          rect: pinnedRect!,
        );
      }
    }
  }

  void _drawBoxHighlight({
    required Canvas canvas,
    required Rect rect,
    required Color color,
    required bool dashed,
  }) {
    final fillPaint = Paint()
      ..color = color.withValues(alpha: 0.10)
      ..style = PaintingStyle.fill;
    canvas.drawRect(rect, fillPaint);

    final borderPaint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    if (dashed) {
      _drawDashedRect(canvas, rect, borderPaint);
    } else {
      canvas.drawRect(rect, borderPaint);
    }

    final cornerLen = math.min(8.0, math.min(rect.width, rect.height) * 0.35);
    if (cornerLen >= 3.0) {
      final markerPaint = Paint()
        ..color = color
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.square
        ..style = PaintingStyle.stroke;

      // Top-left
      canvas.drawLine(
        rect.topLeft,
        rect.topLeft + Offset(cornerLen, 0),
        markerPaint,
      );
      canvas.drawLine(
        rect.topLeft,
        rect.topLeft + Offset(0, cornerLen),
        markerPaint,
      );
      // Top-right
      canvas.drawLine(
        rect.topRight,
        rect.topRight + Offset(-cornerLen, 0),
        markerPaint,
      );
      canvas.drawLine(
        rect.topRight,
        rect.topRight + Offset(0, cornerLen),
        markerPaint,
      );
      // Bottom-left
      canvas.drawLine(
        rect.bottomLeft,
        rect.bottomLeft + Offset(cornerLen, 0),
        markerPaint,
      );
      canvas.drawLine(
        rect.bottomLeft,
        rect.bottomLeft + Offset(0, -cornerLen),
        markerPaint,
      );
      // Bottom-right
      canvas.drawLine(
        rect.bottomRight,
        rect.bottomRight + Offset(-cornerLen, 0),
        markerPaint,
      );
      canvas.drawLine(
        rect.bottomRight,
        rect.bottomRight + Offset(0, -cornerLen),
        markerPaint,
      );
    }
  }

  void _drawDashedRect(Canvas canvas, Rect rect, Paint paint) {
    _drawDashedLine(canvas, rect.topLeft, rect.topRight, paint);
    _drawDashedLine(canvas, rect.topRight, rect.bottomRight, paint);
    _drawDashedLine(canvas, rect.bottomRight, rect.bottomLeft, paint);
    _drawDashedLine(canvas, rect.bottomLeft, rect.topLeft, paint);
  }

  void _drawDashedLine(
    Canvas canvas,
    Offset start,
    Offset end,
    Paint paint, {
    double dash = 5.0,
    double gap = 3.5,
  }) {
    final total = (end - start).distance;
    if (total <= 0.5) {
      return;
    }
    final dir = (end - start) / total;
    var distance = 0.0;
    while (distance < total) {
      final segEnd = math.min(distance + dash, total);
      canvas.drawLine(start + dir * distance, start + dir * segEnd, paint);
      distance += dash + gap;
    }
  }

  void _drawBoxToScreenMeasurements({
    required Canvas canvas,
    required Size canvasSize,
    required Rect rect,
  }) {
    final leftGap = rect.left;
    final rightGap = canvasSize.width - rect.right;
    final topGap = rect.top;
    final bottomGap = canvasSize.height - rect.bottom;

    if (leftGap > 0.5) {
      _drawMeasureLine(
        canvas: canvas,
        canvasSize: canvasSize,
        start: Offset(0, rect.center.dy),
        end: Offset(rect.left, rect.center.dy),
        label: _formatPx(leftGap),
      );
    }
    if (rightGap > 0.5) {
      _drawMeasureLine(
        canvas: canvas,
        canvasSize: canvasSize,
        start: Offset(rect.right, rect.center.dy),
        end: Offset(canvasSize.width, rect.center.dy),
        label: _formatPx(rightGap),
      );
    }
    if (topGap > 0.5) {
      _drawMeasureLine(
        canvas: canvas,
        canvasSize: canvasSize,
        start: Offset(rect.center.dx, 0),
        end: Offset(rect.center.dx, rect.top),
        label: _formatPx(topGap),
      );
    }
    if (bottomGap > 0.5) {
      _drawMeasureLine(
        canvas: canvas,
        canvasSize: canvasSize,
        start: Offset(rect.center.dx, rect.bottom),
        end: Offset(rect.center.dx, canvasSize.height),
        label: _formatPx(bottomGap),
      );
    }
  }

  void _drawBoxToBoxMeasurements({
    required Canvas canvas,
    required Size canvasSize,
    required Rect a,
    required Rect b,
  }) {
    final guidePaint = Paint()
      ..color = _refColor.withValues(alpha: 0.45)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    // Horizontal relationship
    if (b.left >= a.right - 0.5) {
      final gap = (b.left - a.right).abs();
      final overlapTop = math.max(a.top, b.top);
      final overlapBottom = math.min(a.bottom, b.bottom);
      final y = overlapTop < overlapBottom
          ? (overlapTop + overlapBottom) / 2
          : b.center.dy;
      if (overlapTop >= overlapBottom) {
        final anchorY = b.center.dy < a.top ? a.top : a.bottom;
        _drawDashedLine(
          canvas,
          Offset(a.right, anchorY),
          Offset(a.right, y),
          guidePaint,
        );
      }
      if (gap >= 0.5) {
        _drawMeasureLine(
          canvas: canvas,
          canvasSize: canvasSize,
          start: Offset(a.right, y),
          end: Offset(b.left, y),
          label: _formatPx(gap),
        );
      }
    } else if (a.left >= b.right - 0.5) {
      final gap = (a.left - b.right).abs();
      final overlapTop = math.max(a.top, b.top);
      final overlapBottom = math.min(a.bottom, b.bottom);
      final y = overlapTop < overlapBottom
          ? (overlapTop + overlapBottom) / 2
          : b.center.dy;
      if (overlapTop >= overlapBottom) {
        final anchorY = b.center.dy < a.top ? a.top : a.bottom;
        _drawDashedLine(
          canvas,
          Offset(a.left, anchorY),
          Offset(a.left, y),
          guidePaint,
        );
      }
      if (gap >= 0.5) {
        _drawMeasureLine(
          canvas: canvas,
          canvasSize: canvasSize,
          start: Offset(b.right, y),
          end: Offset(a.left, y),
          label: _formatPx(gap),
        );
      }
    } else {
      // Horizontal overlap: edge-to-edge alignment distances
      final leftDiff = (b.left - a.left).abs();
      final rightDiff = (a.right - b.right).abs();
      final y = b.center.dy.clamp(0.0, canvasSize.height);
      if (leftDiff >= 0.5) {
        _drawMeasureLine(
          canvas: canvas,
          canvasSize: canvasSize,
          start: Offset(a.left, y),
          end: Offset(b.left, y),
          label: _formatPx(leftDiff),
        );
      }
      if (rightDiff >= 0.5) {
        _drawMeasureLine(
          canvas: canvas,
          canvasSize: canvasSize,
          start: Offset(b.right, y),
          end: Offset(a.right, y),
          label: _formatPx(rightDiff),
        );
      }
    }

    // Vertical relationship
    if (b.top >= a.bottom - 0.5) {
      final gap = (b.top - a.bottom).abs();
      final overlapLeft = math.max(a.left, b.left);
      final overlapRight = math.min(a.right, b.right);
      final x = overlapLeft < overlapRight
          ? (overlapLeft + overlapRight) / 2
          : b.center.dx;
      if (overlapLeft >= overlapRight) {
        final anchorX = b.center.dx < a.left ? a.left : a.right;
        _drawDashedLine(
          canvas,
          Offset(anchorX, a.bottom),
          Offset(x, a.bottom),
          guidePaint,
        );
      }
      if (gap >= 0.5) {
        _drawMeasureLine(
          canvas: canvas,
          canvasSize: canvasSize,
          start: Offset(x, a.bottom),
          end: Offset(x, b.top),
          label: _formatPx(gap),
        );
      }
    } else if (a.top >= b.bottom - 0.5) {
      final gap = (a.top - b.bottom).abs();
      final overlapLeft = math.max(a.left, b.left);
      final overlapRight = math.min(a.right, b.right);
      final x = overlapLeft < overlapRight
          ? (overlapLeft + overlapRight) / 2
          : b.center.dx;
      if (overlapLeft >= overlapRight) {
        final anchorX = b.center.dx < a.left ? a.left : a.right;
        _drawDashedLine(
          canvas,
          Offset(anchorX, a.top),
          Offset(x, a.top),
          guidePaint,
        );
      }
      if (gap >= 0.5) {
        _drawMeasureLine(
          canvas: canvas,
          canvasSize: canvasSize,
          start: Offset(x, b.bottom),
          end: Offset(x, a.top),
          label: _formatPx(gap),
        );
      }
    } else {
      // Vertical overlap: edge-to-edge alignment distances
      final topDiff = (b.top - a.top).abs();
      final bottomDiff = (a.bottom - b.bottom).abs();
      final x = b.center.dx.clamp(0.0, canvasSize.width);
      if (topDiff >= 0.5) {
        _drawMeasureLine(
          canvas: canvas,
          canvasSize: canvasSize,
          start: Offset(x, a.top),
          end: Offset(x, b.top),
          label: _formatPx(topDiff),
        );
      }
      if (bottomDiff >= 0.5) {
        _drawMeasureLine(
          canvas: canvas,
          canvasSize: canvasSize,
          start: Offset(x, b.bottom),
          end: Offset(x, a.bottom),
          label: _formatPx(bottomDiff),
        );
      }
    }
  }

  void _drawMeasureLine({
    required Canvas canvas,
    required Size canvasSize,
    required Offset start,
    required Offset end,
    required String label,
  }) {
    final linePaint = Paint()
      ..color = _refColor
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    canvas.drawLine(start, end, linePaint);

    final isHorizontal = (end.dy - start.dy).abs() < (end.dx - start.dx).abs();
    const double capHalf = 4.0;
    if (isHorizontal) {
      canvas.drawLine(
        start - const Offset(0, capHalf),
        start + const Offset(0, capHalf),
        linePaint,
      );
      canvas.drawLine(
        end - const Offset(0, capHalf),
        end + const Offset(0, capHalf),
        linePaint,
      );
    } else {
      canvas.drawLine(
        start - const Offset(capHalf, 0),
        start + const Offset(capHalf, 0),
        linePaint,
      );
      canvas.drawLine(
        end - const Offset(capHalf, 0),
        end + const Offset(capHalf, 0),
        linePaint,
      );
    }

    final mid = Offset((start.dx + end.dx) / 2, (start.dy + end.dy) / 2);
    _drawCenteredPill(
      canvas: canvas,
      canvasSize: canvasSize,
      center: mid,
      text: label,
      background: _refColor,
      foreground: const Color(0xFF18181B),
    );
  }

  void _drawTagPill({
    required Canvas canvas,
    required Size canvasSize,
    required Offset anchor,
    required String text,
    required Color background,
    required Color foreground,
    required bool preferAbove,
  }) {
    final tp = _buildTextPainter(text, foreground, fontSize: 10.5);
    final pillWidth = tp.width + 12;
    final pillHeight = tp.height + 6;

    double top = preferAbove ? anchor.dy - pillHeight - 4 : anchor.dy + 4;
    if (preferAbove && top < 4) {
      top = anchor.dy + 4;
    } else if (!preferAbove && top + pillHeight > canvasSize.height - 4) {
      top = anchor.dy - pillHeight - 4;
    }

    final double left = anchor.dx
        .clamp(4.0, math.max(4.0, canvasSize.width - pillWidth - 4))
        .toDouble();
    top = top
        .clamp(4.0, math.max(4.0, canvasSize.height - pillHeight - 4))
        .toDouble();

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(left, top, pillWidth, pillHeight),
      const Radius.circular(6),
    );
    canvas.drawRRect(rrect, Paint()..color = background);
    tp.paint(canvas, Offset(left + 6, top + 3));
  }

  void _drawCenteredPill({
    required Canvas canvas,
    required Size canvasSize,
    required Offset center,
    required String text,
    required Color background,
    required Color foreground,
  }) {
    final tp = _buildTextPainter(text, foreground, fontSize: 10);
    final pillWidth = tp.width + 10;
    final pillHeight = tp.height + 4;
    final double left = (center.dx - pillWidth / 2)
        .clamp(4.0, math.max(4.0, canvasSize.width - pillWidth - 4))
        .toDouble();
    final double top = (center.dy - pillHeight / 2)
        .clamp(4.0, math.max(4.0, canvasSize.height - pillHeight - 4))
        .toDouble();

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(left, top, pillWidth, pillHeight),
      const Radius.circular(999),
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = isDark
            ? Colors.black.withValues(alpha: 0.35)
            : Colors.white.withValues(alpha: 0.45),
    );
    canvas.drawRRect(rrect, Paint()..color = background);
    tp.paint(canvas, Offset(left + 5, top + 2));
  }

  TextPainter _buildTextPainter(
    String text,
    Color color, {
    double fontSize = 10.5,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: HeroTokens.monoStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    );
    tp.layout();
    return tp;
  }

  @override
  bool shouldRepaint(_WidgetInspectorPainter oldDelegate) {
    return oldDelegate.selectedRect != selectedRect ||
        oldDelegate.displaySelectedRect != displaySelectedRect ||
        oldDelegate.pinnedRect != pinnedRect ||
        oldDelegate.pinnedLabel != pinnedLabel ||
        oldDelegate.isDark != isDark;
  }
}

String _formatPx(double value) {
  if ((value - value.roundToDouble()).abs() < 0.05) {
    return '${value.round()}';
  }
  return value.toStringAsFixed(1);
}
