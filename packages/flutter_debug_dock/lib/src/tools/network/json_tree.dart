import 'dart:convert';

/// One row of a decoded network preview. Array indices are distinct from keys
/// like "0" or "[0]". Construct paths only when the user asks to copy one.
class JsonNode {
  JsonNode(this.value, {this.parent, this.key})
    : depth = parent == null ? 0 : parent.depth + 1;

  final JsonNode? parent;
  final Object? key;
  final Object? value;
  final int depth;

  int? get childCount => switch (value) {
    final Map<String, Object?> map => map.length,
    final List<Object?> list => list.length,
    _ => null,
  };

  String get label => switch (key) {
    final int index => '[$index]',
    final String name => name,
    _ => '',
  };

  String get prefix => key == null ? '' : '$label: ';

  String get displayValue => switch (value) {
    final Map<String, Object?> map => '{${map.length}}',
    final List<Object?> list => '[${list.length}]',
    final String text => '"$text"',
    _ => '$value',
  };

  String? get clipboardValue {
    if (childCount == null) return '$value';
    // A valid preview can contain e.g. 1e999, which decodes to infinity.
    // Never silently change a number or copy a partial object.
    try {
      return jsonEncode(value);
    } on JsonUnsupportedObjectError {
      return null;
    } on StackOverflowError {
      return null;
    }
  }

  static final _identifier = RegExp(r'^[a-zA-Z_][a-zA-Z0-9_]*$');

  String get path {
    final segments = <String>[];
    for (JsonNode? node = this; node != null; node = node.parent) {
      final part = node.key;
      if (part is String && _identifier.hasMatch(part)) {
        segments.add(node.depth == 1 ? part : '.$part');
      } else if (part != null) {
        segments.add('[${jsonEncode(part)}]');
      }
    }
    return segments.reversed.join();
  }
}

/// Offsets are in the rendered row (including the key and string delimiters).
typedef JsonHit = ({JsonNode node, int start, int end});

/// Flat pre-order keeps scrolling and expand-all independent of widget depth.
/// Only the selected tab's already filtered preview is ever indexed.
class JsonTree {
  JsonTree(Object data) {
    final pending = [JsonNode(data)];
    while (pending.isNotEmpty) {
      final node = pending.removeLast();
      _nodes.add(node);
      if (node.depth < 2 && node.childCount != null) _expanded.add(node);
      switch (node.value) {
        case final Map<String, Object?> map:
          for (final entry in map.entries.toList().reversed) {
            pending.add(JsonNode(entry.value, parent: node, key: entry.key));
          }
        case final List<Object?> list:
          for (var i = list.length - 1; i >= 0; i--) {
            pending.add(JsonNode(list[i], parent: node, key: i));
          }
      }
    }
    _updateVisible();
  }

  final _nodes = <JsonNode>[];
  final _expanded = <JsonNode>{};
  Set<JsonNode>? _searchExpanded;
  Set<JsonNode> get _open => _searchExpanded ?? _expanded;
  final visible = <JsonNode>[];

  final _hits = <JsonHit>[];
  final _ranges = <JsonNode, ({int start, int end})>{};
  int _current = 0;

  int get nodeCount => _nodes.length;
  bool get searching => _searchExpanded != null;
  int get count => _hits.length;
  int get current => _current;
  JsonHit? get active => _hits.isEmpty ? null : _hits[_current];
  bool isExpanded(JsonNode node) => _open.contains(node);

  // Keep every match navigable, but bound the number of TextSpans needed
  // for a single line such as a large base64 string.
  Iterable<JsonHit> hitsFor(JsonNode node, {int? limit}) {
    final range = _ranges[node];
    if (range == null) return const [];
    if (limit == null || range.end - range.start <= limit) {
      return _hits.getRange(range.start, range.end);
    }
    final start = active?.node == node
        ? (_current - limit ~/ 2).clamp(range.start, range.end - limit)
        : range.start;
    return _hits.getRange(start, start + limit);
  }

  void _updateVisible() {
    visible.clear();
    var maxDepth = 0;
    for (final node in _nodes) {
      if (node.depth > maxDepth) continue;
      visible.add(node);
      maxDepth = node.depth + (isExpanded(node) ? 1 : 0);
    }
  }

  void toggle(JsonNode node) {
    if (!_open.remove(node)) _open.add(node);
    _updateVisible();
  }

  void expandAll(bool expand) {
    _open.clear();
    if (expand) _open.addAll(_nodes.where((node) => node.childCount != null));
    _updateVisible();
  }

  void search(String query) {
    _current = 0;
    _hits.clear();
    _ranges.clear();
    // Temporary expansion never changes the user's pre-search folds.
    _searchExpanded = query.isEmpty ? null : <JsonNode>{};
    if (query.isNotEmpty) {
      final pattern = RegExp(
        RegExp.escape(query),
        caseSensitive: false,
        unicode: true,
      );
      for (final node in _nodes) {
        final start = _hits.length;
        void scan(String text, int offset) {
          for (final match in pattern.allMatches(text)) {
            _hits.add((
              node: node,
              start: offset + match.start,
              end: offset + match.end,
            ));
          }
        }

        if (node.key is String) scan(node.label, 0);
        if (node.childCount == null) {
          scan(
            '${node.value}',
            node.prefix.length + (node.value is String ? 1 : 0),
          );
        }
        if (_hits.length > start) {
          _ranges[node] = (start: start, end: _hits.length);
          // Each ancestor only needs opening once, even for many sibling hits.
          for (var p = node.parent; p != null && _open.add(p); p = p.parent) {}
        }
      }
      _open.addAll(_expanded);
    }
    _updateVisible();
  }

  void move(int delta) {
    if (_hits.isEmpty) return;
    _current = (_current + delta) % count;
    // The user may have folded this branch after typing the query.
    var changed = false;
    for (var p = active!.node.parent; p != null; p = p.parent) {
      if (_open.add(p)) changed = true;
    }
    if (changed) _updateVisible();
  }
}
