import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Icons;

import '../../l10n/dock_locale.dart';
import '../../theme/hero_color_scheme.dart';
import '../../theme/hero_theme.dart';
import '../../theme/hero_tokens.dart';
import '../../ui/hero_button.dart';
import '../../ui/hero_search_field.dart';
import '../../ui/hero_surface.dart';
import 'json_tree.dart';

/// Network-only sliver. The public HeroJsonTree and its State and Channel
/// callers keep their existing gestures and layout.
class NetworkJsonView extends StatefulWidget {
  const NetworkJsonView({
    super.key,
    required this.data,
    required this.header,
    required this.onCopyText,
  });

  final Object data;
  final Widget header;
  final Future<void> Function(String text, String message) onCopyText;

  @override
  State<NetworkJsonView> createState() => _NetworkJsonViewState();
}

class _NetworkJsonViewState extends State<NetworkJsonView> {
  late final _tree = JsonTree(widget.data);
  final _search = TextEditingController();
  final _toolbarKey = GlobalKey();
  final _activeText = GlobalKey();
  final _menu = OverlayPortalController();
  late JsonNode _selected;
  late bool _pinToolbar = _tree.nodeCount > 4;

  double get _rowHeight =>
      MediaQuery.textScalerOf(context).scale(12) * 1.5 + 10;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _navigate(VoidCallback change) async {
    setState(change);
    final hit = _tree.active;
    if (hit == null) return;
    // Wait for expanded rows to lay out and the field to request caret scrolling.
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || _tree.active != hit) return;
    final index = _tree.visible.indexOf(hit.node);
    if (index < 0) return;
    // The rows end the detail scroll view. Counting back from its bottom
    // avoids guessing the height of the URL, tabs or translated controls.
    final position = Scrollable.of(context).position;
    final after = _tree.visible.length - index - 1;
    final end = position.maxScrollExtent;
    final offset = (end - after * _rowHeight).clamp(0.0, end);
    final moved = position.pixels != offset;
    // Also cancel any caret animation that would hide a match on the same row.
    position.jumpTo(offset);
    // A distant row only enters the lazy list after the vertical jump.
    if (moved) await WidgetsBinding.instance.endOfFrame;
    _revealText(hit);
  }

  void _revealText(JsonHit hit) {
    if (!mounted || _tree.active != hit) return;
    final text = _activeText.currentContext?.findRenderObject();
    if (text is! RenderParagraph) return;
    final boxes = text.getBoxesForSelection(
      TextSelection(baseOffset: hit.start, extentOffset: hit.end),
    );
    if (boxes.isNotEmpty) text.showOnScreen(rect: boxes.first.toRect());
  }

  @override
  Widget build(BuildContext context) {
    final colors = HeroThemeScope.of(context).colors;
    final toolbar = OverlayPortal(
      key: _toolbarKey,
      controller: _menu,
      overlayChildBuilder: _copyMenu,
      child: _toolbar(context, colors),
    );
    final rows = _tree.visible;
    final height = _rowHeight;
    const outer = EdgeInsets.fromLTRB(12, 0, 12, 12);
    const inner = EdgeInsets.all(6);
    final decoration = BoxDecoration(
      color: colors.content2,
      borderRadius: BorderRadius.circular(HeroTokens.radiusMd),
      border: Border.all(color: colors.divider),
    );
    // Short previews can scroll as one block in a half sheet. Once a search
    // starts, keep the controls pinned even after clearing. The toolbar key
    // preserves keyboard focus when moving into the pinned header.
    if (!_pinToolbar) {
      return SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            widget.header,
            toolbar,
            Container(
              margin: outer,
              padding: inner,
              decoration: decoration,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final row in rows)
                    SizedBox(height: height, child: _row(row, colors)),
                ],
              ),
            ),
          ],
        ),
      );
    }
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(child: widget.header),
        PinnedHeaderSliver(child: toolbar),
        SliverPadding(
          padding: outer,
          sliver: DecoratedSliver(
            decoration: decoration,
            sliver: SliverPadding(
              padding: inner,
              sliver: SliverFixedExtentList.builder(
                itemExtent: height,
                itemCount: rows.length,
                itemBuilder: (context, index) => _row(rows[index], colors),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _toolbar(BuildContext context, HeroColorScheme colors) {
    final strings = context.dockL10n;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      color: colors.glassSurface.withValues(alpha: 1),
      child: Row(
        children: [
          Expanded(
            child: HeroSearchField(
              controller: _search,
              placeholder: strings.searchJson,
              onChanged: (query) => _navigate(() {
                _pinToolbar = true;
                _tree.search(query);
              }),
              trailing: _tree.count == 0
                  ? null
                  : Semantics(
                      liveRegion: true,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 64),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '${_tree.current + 1}/${_tree.count}',
                            style: HeroTokens.monoStyle(
                              fontSize: 11,
                              color: colors.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 6),
          if (!_tree.searching) ...[
            HeroIconButton(
              icon: Icons.unfold_more_rounded,
              tooltip: strings.expandAllJson,
              onPressed: () => setState(() => _tree.expandAll(true)),
            ),
            const SizedBox(width: 4),
            HeroIconButton(
              icon: Icons.unfold_less_rounded,
              tooltip: strings.collapseAllJson,
              onPressed: () => setState(() => _tree.expandAll(false)),
            ),
          ] else if (_tree.count == 0)
            Flexible(
              fit: FlexFit.loose,
              child: Semantics(
                liveRegion: true,
                child: Text(
                  strings.noJsonMatches,
                  style: HeroThemeScope.of(context).bodyMd,
                ),
              ),
            )
          else ...[
            HeroIconButton(
              icon: Icons.keyboard_arrow_up_rounded,
              tooltip: strings.previousJsonMatch,
              onPressed: () => _navigate(() => _tree.move(-1)),
            ),
            const SizedBox(width: 4),
            HeroIconButton(
              icon: Icons.keyboard_arrow_down_rounded,
              tooltip: strings.nextJsonMatch,
              onPressed: () => _navigate(() => _tree.move(1)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _row(JsonNode node, HeroColorScheme colors) {
    final count = node.childCount;
    final active = _tree.active?.node == node;
    void showMenu() {
      FocusManager.instance.primaryFocus?.unfocus();
      _selected = node;
      _menu.show();
    }

    return GestureDetector(
      key: ObjectKey(node),
      behavior: HitTestBehavior.opaque,
      onLongPress: node.key == null ? null : showMenu,
      onSecondaryTap: node.key == null ? null : showMenu,
      onTap: count == null
          ? () =>
                widget.onCopyText('${node.value}', context.dockL10n.valueCopied)
          : count > 0
          ? () => setState(() => _tree.toggle(node))
          : null,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        primary: false,
        child: Row(
          children: [
            SizedBox(width: node.depth * 14),
            if (count != null && count > 0)
              Icon(
                _tree.isExpanded(node)
                    ? Icons.keyboard_arrow_down_rounded
                    : Icons.keyboard_arrow_right_rounded,
                size: 15,
                color: colors.foregroundSubtle,
              )
            else
              const SizedBox(width: 15),
            RichText(
              key: active ? _activeText : null,
              textScaler: MediaQuery.textScalerOf(context),
              text: _line(node, colors),
            ),
          ],
        ),
      ),
    );
  }

  TextSpan _line(JsonNode node, HeroColorScheme colors) {
    final hits = _tree.hitsFor(node, limit: 128);
    final prefix = node.prefix;
    // Keep one visual line per node and preserve UTF-16 offsets for search.
    // Copy always uses the original decoded value, including line breaks.
    final line = '$prefix${node.displayValue}'.replaceAll(
      RegExp(r'[\r\n\u2028\u2029]'),
      '↵',
    );
    final children = <TextSpan>[];
    var start = 0;
    void section(int end, TextStyle style) {
      for (final hit in hits) {
        if (hit.start < start || hit.start >= end) continue;
        if (hit.start > start) {
          children.add(
            TextSpan(text: line.substring(start, hit.start), style: style),
          );
        }
        final current = _tree.active == hit;
        children.add(
          TextSpan(
            text: line.substring(hit.start, hit.end),
            style: style.copyWith(
              backgroundColor: current
                  ? colors.primary
                  : colors.warning.withValues(alpha: 0.35),
              color: current ? colors.primaryForeground : colors.foreground,
            ),
          ),
        );
        start = hit.end;
      }
      if (end > start) {
        children.add(TextSpan(text: line.substring(start, end), style: style));
      }
      start = end;
    }

    section(
      prefix.length,
      TextStyle(
        fontWeight: FontWeight.w600,
        color: node.childCount == null
            ? colors.foregroundMuted
            : colors.foreground,
      ),
    );
    section(
      line.length,
      TextStyle(
        color: switch (node.value) {
          null => colors.foregroundSubtle,
          String() => colors.success,
          num() => colors.primary,
          bool() => colors.secondary,
          _ => colors.foregroundMuted,
        },
      ),
    );
    return TextSpan(
      style: HeroTokens.monoStyle(height: 1.4),
      children: children,
    );
  }

  Widget _copyMenu(BuildContext context) {
    final strings = context.dockL10n;
    final node = _selected;
    final path = node.path;
    void copy(String text, String message) {
      _menu.hide();
      widget.onCopyText(text, message);
    }

    return Stack(
      children: [
        ModalBarrier(
          color: const Color(0x99000000),
          semanticsLabel: strings.cancel,
          onDismiss: _menu.hide,
        ),
        SafeArea(
          minimum: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: SingleChildScrollView(
                child: HeroCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        path,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: HeroThemeScope.of(context).bodyMd,
                      ),
                      const SizedBox(height: 12),
                      if (node.clipboardValue case final String value)
                        HeroButton(
                          label: strings.copyValue,
                          icon: Icons.copy_rounded,
                          onPressed: () => copy(value, strings.valueCopied),
                        )
                      else
                        Text(
                          strings.jsonCopyUnavailable,
                          style: HeroThemeScope.of(context).bodyMd,
                        ),
                      const SizedBox(height: 6),
                      HeroButton(
                        label: strings.copyJsonPath,
                        variant: HeroButtonVariant.flat,
                        onPressed: () => copy(path, strings.jsonPathCopied),
                      ),
                      if (node.key case final String key) ...[
                        const SizedBox(height: 6),
                        HeroButton(
                          label: strings.copyJsonKey,
                          variant: HeroButtonVariant.flat,
                          onPressed: () => copy(key, strings.jsonKeyCopied),
                        ),
                      ],
                      const SizedBox(height: 6),
                      HeroButton(
                        label: strings.cancel,
                        variant: HeroButtonVariant.ghost,
                        onPressed: _menu.hide,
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
