import 'dart:async';

/// Storage backend abstraction inspected and edited inside Storage Tools.
abstract interface class DebugStorageAdapter {
  /// Display label shown in the Storage tab switcher (for example `Prefs`).
  String get name;

  /// Loads all key-value entries currently stored in this backend.
  Future<Map<String, Object?>> readAll();

  /// Inserts or updates a [value] under [key].
  Future<void> write(String key, Object? value);

  /// Deletes the entry identified by [key].
  Future<void> delete(String key);

  /// Clears all entries managed by this backend.
  Future<void> clear();
}

/// Built-in in-memory [DebugStorageAdapter] for instant debugging, feature
/// flags, and zero-dependency playground inspection.
class MapStorageAdapter implements DebugStorageAdapter {
  /// Creates a [MapStorageAdapter], optionally seeded with [initialData].
  MapStorageAdapter({this._name, Map<String, Object?>? initialData})
    : _store = Map<String, Object?>.from(initialData ?? const {});

  final String? _name;

  @override
  String get name => _name ?? 'Memory Store';

  final Map<String, Object?> _store;

  @override
  Future<Map<String, Object?>> readAll() async {
    return Map<String, Object?>.unmodifiable(_store);
  }

  @override
  Future<void> write(String key, Object? value) async {
    _store[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    _store.remove(key);
  }

  @override
  Future<void> clear() async {
    _store.clear();
  }
}

/// Provides a localized fallback without interpreting application labels.
extension MapStorageLabel on MapStorageAdapter {
  /// Keeps an explicitly supplied name intact, including "Memory Store".
  String nameOr(String fallback) => _name ?? fallback;
}

/// Callback-based [DebugStorageAdapter] allowing apps to wire
/// `SharedPreferences`, `Hive`, or secure storage in a few lines without
/// introducing extra package dependencies into `flutter_debug_dock`.
class CallbackStorageAdapter implements DebugStorageAdapter {
  /// Creates a [CallbackStorageAdapter].
  const CallbackStorageAdapter({
    required this.name,
    required this.onReadAll,
    required this.onWrite,
    required this.onDelete,
    required this.onClear,
  });

  @override
  final String name;

  /// Loader callback returning all key-value entries.
  final FutureOr<Map<String, Object?>> Function() onReadAll;

  /// Persistence callback invoked when updating or adding a key.
  final FutureOr<void> Function(String key, Object? value) onWrite;

  /// Deletion callback invoked for a single key.
  final FutureOr<void> Function(String key) onDelete;

  /// Reset callback invoked when clearing the adapter store.
  final FutureOr<void> Function() onClear;

  @override
  Future<Map<String, Object?>> readAll() async => onReadAll();

  @override
  Future<void> write(String key, Object? value) async => onWrite(key, value);

  @override
  Future<void> delete(String key) async => onDelete(key);

  @override
  Future<void> clear() async => onClear();
}
