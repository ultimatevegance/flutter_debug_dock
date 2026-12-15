import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'network_redactor.dart';

/// Select fields to record from one application state. Return null to record
/// only its type. The callback runs synchronously and should remain inexpensive.
typedef StateSnapshotBuilder = Map<String, Object?>? Function(Object? state);

/// Immutable, bounded representation of a state. Never retains the source.
@immutable
final class StateSnapshot {
  const StateSnapshot._(
    this.type,
    this.fields, {
    this.truncated = false,
    this.failed = false,
  });

  /// The state type, even when no fields were selected.
  final String type;

  /// Sanitized, deeply immutable JSON fields, or null for metadata only.
  final Map<String, Object?>? fields;

  /// A preview limit was reached or a non-JSON value was omitted.
  final bool truncated;

  /// The application's selector threw or could not be read.
  final bool failed;

  /// Metadata for adapter callbacks, including objects with custom getters.
  /// The value itself is never stringified.
  static String typeNameOf(Object? value) {
    try {
      final name = value.runtimeType.toString();
      return name.length <= 160 ? name : '${name.substring(0, 160)}…';
    } catch (_) {
      return 'Object';
    }
  }

  /// Creates a safe copy before returning control to the state manager.
  static StateSnapshot capture(
    Object? value,
    StateSnapshotBuilder? select,
    NetworkRedactor redactor,
  ) {
    final type = typeNameOf(value);
    if (select == null) return StateSnapshot._(type, null);
    try {
      final data = select(value);
      if (data == null) return StateSnapshot._(type, null);
      final copy = _SnapshotCopy(redactor);
      final fields = copy.map(data, 0);
      return StateSnapshot._(type, fields, truncated: copy.truncated);
    } catch (_) {
      // Debug instrumentation must never fail a business update. The exception
      // may contain private data, so only retain the failure flag.
      return StateSnapshot._(type, null, failed: true);
    }
  }

  /// Redacted data suitable for clipboard export.
  Map<String, Object?> toJson() => {
    'type': type,
    if (fields != null) 'fields': fields,
    if (truncated) 'truncated': true,
    if (failed) 'snapshotFailed': true,
  };
}

class _SnapshotCopy {
  _SnapshotCopy(this.redactor);
  final NetworkRedactor redactor;
  int _remaining = 128;
  int _characters = 4096;
  bool truncated = false;

  bool _take() {
    if (_remaining <= 0 || _characters <= 0) {
      truncated = true;
      return false;
    }
    _remaining--;
    return true;
  }

  Map<String, Object?> map(Map<Object?, Object?> input, int depth) {
    final result = <String, Object?>{};
    for (final entry in input.entries) {
      if (!_take()) break;
      final key = entry.key;
      // Never stringify map keys or values that belong to the application.
      if (key is! String || key.length > 128 || key.length > _characters) {
        truncated = true;
        continue;
      }
      _characters -= key.length;
      result[key] = redactor.isSensitive(key)
          ? NetworkRedactor.mask
          : _value(entry.value, depth + 1);
    }
    return Map<String, Object?>.unmodifiable(result);
  }

  Object? _value(Object? value, int depth) {
    if (value == null || value is bool || value is int) return value;
    if (value is double && value.isFinite) return value;
    if (value is String) {
      final limit = _characters.clamp(0, 512);
      final short = value.length > limit;
      if (short) truncated = true;
      var end = short ? limit : value.length;
      // Do not split a UTF-16 surrogate pair at the preview boundary.
      if (short && end > 0 && (value.codeUnitAt(end - 1) & 0xfc00) == 0xd800) {
        end--;
      }
      final excerpt = short ? value.substring(0, end) : value;
      final start = excerpt.trimLeft();
      final text = redactor.message(
        start.startsWith('{') || start.startsWith('[')
            ? redactor.body(excerpt) ?? ''
            : excerpt,
      );
      _characters -= text.length;
      return short ? '$text…' : text;
    }
    if (depth < 6) {
      if (value is Map<Object?, Object?>) return map(value, depth);
      if (value is List<Object?>) {
        final result = <Object?>[];
        for (final item in value) {
          if (!_take()) break;
          result.add(_value(item, depth + 1));
        }
        return List<Object?>.unmodifiable(result);
      }
    }
    truncated = true;
    return '…';
  }
}

/// A leaf in two captured snapshots. Missing fields differ from explicit null.
@immutable
final class StateFieldDiff {
  const StateFieldDiff._(
    this.path,
    this.before,
    this.after,
    this.hasBefore,
    this.hasAfter,
  );

  /// Nested field name or list index.
  final String path;

  /// Displayable previous value.
  final Object? before;

  /// Displayable next value.
  final Object? after;

  /// Whether the previous snapshot contained the key.
  final bool hasBefore;

  /// Whether the next snapshot contained the key.
  final bool hasAfter;

  /// Whether the field was added, removed, or modified.
  bool get changed => hasBefore != hasAfter || before != after;

  /// Compares safe JSON copies only, on demand when a record is opened.
  static List<StateFieldDiff> compare(
    Map<String, Object?> previous,
    Map<String, Object?> next,
  ) {
    final output = <StateFieldDiff>[];
    void visit(
      String path,
      Object? left,
      Object? right,
      bool hasLeft,
      bool hasRight,
    ) {
      if (left is Map<String, Object?> && right is Map<String, Object?>) {
        for (final key in {...left.keys, ...right.keys}) {
          final field = key.isEmpty || key.contains(RegExp(r'[.\[\]]'))
              ? '$path[${jsonEncode(key)}]'
              : path.isEmpty
              ? key
              : '$path.$key';
          visit(
            field,
            left[key],
            right[key],
            left.containsKey(key),
            right.containsKey(key),
          );
        }
      } else if (left is List<Object?> && right is List<Object?>) {
        for (var i = 0; i < left.length || i < right.length; i++) {
          visit(
            '$path[$i]',
            i < left.length ? left[i] : null,
            i < right.length ? right[i] : null,
            i < left.length,
            i < right.length,
          );
        }
      } else {
        output.add(StateFieldDiff._(path, left, right, hasLeft, hasRight));
      }
    }

    visit('', previous, next, true, true);
    return List.unmodifiable(output);
  }
}
