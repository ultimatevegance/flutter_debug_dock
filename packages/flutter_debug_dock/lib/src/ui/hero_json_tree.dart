import 'dart:convert';

import 'package:material_ui/material_ui.dart' show Icons;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/hero_theme.dart';
import '../theme/hero_tokens.dart';

/// Collapsible, syntax-highlighted JSON tree viewer with tap-to-copy leaves.
class HeroJsonTree extends StatelessWidget {
  /// Creates a [HeroJsonTree] for decoded JSON values or a raw JSON string.
  const HeroJsonTree({
    super.key,
    required this.data,
    this.onCopied,
    this.initiallyExpandedDepth = 2,
  });

  /// Decoded JSON object (`Map`, `List`, primitive) or raw text/JSON string.
  final Object? data;

  /// Optional callback invoked when a leaf value is copied to clipboard.
  final ValueChanged<String>? onCopied;

  /// Nesting depth expanded automatically on initial build.
  final int initiallyExpandedDepth;

  @override
  Widget build(BuildContext context) {
    final colors = HeroThemeScope.of(context).colors;
    final parsed = _tryDecode(data);

    if (parsed is! Map && parsed is! List) {
      final text = parsed?.toString() ?? 'null';
      return GestureDetector(
        onLongPress: () => _copyValue(text),
        child: Text(
          text,
          style: HeroTokens.monoStyle(
            fontSize: 12,
            color: colors.foreground,
            height: 1.45,
          ),
        ),
      );
    }

    return _JsonNodeTile(
      nodeKey: null,
      value: parsed,
      depth: 0,
      initiallyExpandedDepth: initiallyExpandedDepth,
      onCopy: _copyValue,
    );
  }

  Object? _tryDecode(Object? input) {
    if (input is! String) {
      return input;
    }
    final trimmed = input.trim();
    if (!trimmed.startsWith('{') && !trimmed.startsWith('[')) {
      return input;
    }
    try {
      return jsonDecode(trimmed);
    } catch (_) {
      return input;
    }
  }

  void _copyValue(String value) {
    Clipboard.setData(ClipboardData(text: value));
    onCopied?.call(value);
  }
}

class _JsonNodeTile extends StatefulWidget {
  const _JsonNodeTile({
    required this.nodeKey,
    required this.value,
    required this.depth,
    required this.initiallyExpandedDepth,
    required this.onCopy,
  });

  final String? nodeKey;
  final Object? value;
  final int depth;
  final int initiallyExpandedDepth;
  final ValueChanged<String> onCopy;

  @override
  State<_JsonNodeTile> createState() => _JsonNodeTileState();
}

class _JsonNodeTileState extends State<_JsonNodeTile> {
  late bool _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = widget.depth < widget.initiallyExpandedDepth;
  }

  @override
  Widget build(BuildContext context) {
    final colors = HeroThemeScope.of(context).colors;
    final value = widget.value;
    final indent = widget.depth * 14.0;

    if (value is Map || value is List) {
      final isMap = value is Map;
      final count = isMap ? value.length : (value as List).length;
      final summary = isMap ? '{$count}' : '[$count]';
      final entries = isMap
          ? value.entries
                .map(
                  (e) => MapEntry<String?, Object?>(e.key.toString(), e.value),
                )
                .toList(growable: false)
          : (value as List)
                .asMap()
                .entries
                .map((e) => MapEntry<String?, Object?>('[${e.key}]', e.value))
                .toList(growable: false);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          GestureDetector(
            onTap: count > 0
                ? () => setState(() => _expanded = !_expanded)
                : null,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: EdgeInsets.only(left: indent, top: 2, bottom: 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  if (count > 0)
                    Icon(
                      _expanded
                          ? Icons.keyboard_arrow_down_rounded
                          : Icons.keyboard_arrow_right_rounded,
                      size: 15,
                      color: colors.foregroundSubtle,
                    )
                  else
                    const SizedBox(width: 15),
                  if (widget.nodeKey != null) ...<Widget>[
                    Text(
                      '${widget.nodeKey}: ',
                      style: HeroTokens.monoStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: colors.foreground,
                      ),
                    ),
                  ],
                  Text(
                    summary,
                    style: HeroTokens.monoStyle(
                      fontSize: 11,
                      color: colors.foregroundMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_expanded)
            for (final entry in entries)
              _JsonNodeTile(
                nodeKey: entry.key,
                value: entry.value,
                depth: widget.depth + 1,
                initiallyExpandedDepth: widget.initiallyExpandedDepth,
                onCopy: widget.onCopy,
              ),
        ],
      );
    }

    final (String formatted, Color valueColor) = _formatPrimitive(
      value,
      colors,
    );

    return GestureDetector(
      onTap: () => widget.onCopy(value?.toString() ?? 'null'),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: EdgeInsets.only(left: indent + 15, top: 2, bottom: 2),
        child: RichText(
          text: TextSpan(
            style: HeroTokens.monoStyle(fontSize: 12, height: 1.4),
            children: <InlineSpan>[
              if (widget.nodeKey != null)
                TextSpan(
                  text: '${widget.nodeKey}: ',
                  style: TextStyle(
                    color: colors.foregroundMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              TextSpan(
                text: formatted,
                style: TextStyle(color: valueColor),
              ),
            ],
          ),
        ),
      ),
    );
  }

  (String, Color) _formatPrimitive(Object? value, dynamic colors) {
    if (value == null) {
      return ('null', colors.foregroundSubtle as Color);
    }
    if (value is String) {
      return ('"$value"', colors.success as Color);
    }
    if (value is num) {
      return ('$value', colors.primary as Color);
    }
    if (value is bool) {
      return ('$value', colors.secondary as Color);
    }
    return (value.toString(), colors.foreground as Color);
  }
}
