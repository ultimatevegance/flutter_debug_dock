import 'package:flutter/foundation.dart';

import '../core/debug_collector.dart';
import '../core/ring_buffer.dart';
import 'network_redactor.dart';
import 'state_snapshot.dart';

/// Origin of an entry in State Inspector.
enum StateSource {
  /// A Bloc with explicit events.
  bloc('Bloc'),

  /// A Cubit with direct state changes.
  cubit('Cubit'),

  /// A Riverpod provider.
  riverpod('Riverpod');

  const StateSource(this.label);

  /// Framework name, independent of the panel locale.
  final String label;
}

/// Activity reported by a state management observer.
enum StateActivity {
  /// The instance was initialized.
  created,

  /// A Bloc received an event, which need not cause a state change.
  event,

  /// The instance emitted a state.
  changed,

  /// The framework reported an error.
  error,

  /// The instance or provider state was disposed.
  disposed,
}

/// Immutable timeline entry. No Bloc, provider, application state, exception,
/// or event object is kept alive by this record.
@immutable
final class StateRecord {
  const StateRecord._({
    required this.id,
    required this.timestamp,
    required this.source,
    required this.instanceId,
    required this.name,
    required this.activity,
    this.eventType,
    this.errorType,
    this.before,
    this.after,
  });

  /// Monotonically increasing record number.
  final int id;

  /// Local observation time.
  final DateTime timestamp;

  /// Framework that produced this entry.
  final StateSource source;

  /// Stable identity for this instance and container, even when names match.
  final int instanceId;

  /// Bloc type or provider name.
  final String name;

  /// Kind of lifecycle event or change.
  final StateActivity activity;

  /// Event type for a Bloc event or an associated transition.
  final String? eventType;

  /// Error type, excluding the error message and stack.
  final String? errorType;

  /// Earlier snapshot, absent when unavailable.
  final StateSnapshot? before;

  /// New snapshot for creation or updates.
  final StateSnapshot? after;

  /// Safe record for copy or export. The original state is never serialized.
  Map<String, Object?> toJson() => {
    'id': id,
    'time': timestamp.toIso8601String(),
    'source': source.label,
    'instance': instanceId,
    'name': name,
    'activity': activity.name,
    if (eventType != null) 'event': eventType,
    if (errorType != null) 'error': errorType,
    if (before != null) 'before': before!.toJson(),
    if (after != null) 'after': after!.toJson(),
  };
}

/// Read-only, bounded history shared by the optional state observers.
///
/// Recording starts with DebugKit. Supply [snapshot] to opt in to field
/// previews. Keep the selector fast and choose only non-sensitive fields.
class StateCollector extends DebugCollector {
  /// Retains at most [capacity] events, defaulting to metadata only.
  StateCollector({
    int capacity = 200,
    this.snapshot,
    this.redactor = const NetworkRedactor(),
  }) : _records = RingBuffer(capacity);

  /// Selects fields synchronously on each captured state.
  final StateSnapshotBuilder? snapshot;

  /// Masks common credentials and any application-specific keys.
  final NetworkRedactor redactor;
  final RingBuffer<StateRecord> _records;
  // Keys are weak. Never key a normal map by a Bloc or a provider container.
  final _instances = Expando<int>();
  final _scopes = Expando<Expando<int>>();
  final _latest = <int, StateRecord>{};
  int _nextInstance = 1;
  int _nextId = 1;
  bool _paused = false;
  bool _capturing = false;

  @override
  String get id => 'state_inspector';

  /// Maximum number of retained records.
  int get capacity => _records.capacity;

  /// Captured entries in chronological order.
  List<StateRecord> get entries => _records.toList();

  /// Captured entries, newest first.
  List<StateRecord> get reversedEntries => _records.reversedList;

  /// Whether capture has been manually paused.
  bool get isPaused => _paused;

  /// Whether an observer can submit an entry right now.
  bool get isRecording => isActive && !_paused && !_capturing;

  /// Keeps visible history during a pause without collecting new states.
  void setPaused(bool paused) {
    if (_paused == paused) return;
    _paused = paused;
    // A mutable state could change any number of times while paused.
    _latest.clear();
    notifySafe();
  }

  @override
  void clear() {
    _records.clear();
    _latest.clear();
    notifySafe();
  }

  @override
  void stop() {
    super.stop();
    _paused = false;
    clear();
  }

  /// Called by adapters. Use the instance object itself and, for Riverpod,
  /// its container as [scope]. Only identifiers and selected fields survive.
  /// Use type names for [eventType] and [errorType], never payloads.
  void record({
    required StateSource source,
    required Object instance,
    Object? scope,
    required String name,
    required StateActivity activity,
    Object? previous,
    Object? current,
    String? eventType,
    String? errorType,
  }) {
    if (!isRecording) return;
    _capturing = true;
    try {
      final identities = scope == null
          ? _instances
          : (_scopes[scope] ??= Expando<int>());
      final instanceId = identities[instance] ??= _nextInstance++;
      StateSnapshot? before;
      StateSnapshot? after;
      if (activity == StateActivity.changed) {
        // On an in-place mutation both arguments can point at the same
        // already-mutated object. Never invent a "before" from that value.
        before = _latest[instanceId]?.after;
        if (before == null && !identical(previous, current)) {
          before = StateSnapshot.capture(previous, snapshot, redactor);
        }
      }
      if (activity == StateActivity.created ||
          activity == StateActivity.changed) {
        after = StateSnapshot.capture(current, snapshot, redactor);
      }
      if (!isActive || _paused) return;
      final entry = StateRecord._(
        id: _nextId++,
        timestamp: DateTime.now(),
        instanceId: instanceId,
        source: source,
        name: _label(name),
        activity: activity,
        before: before,
        after: after,
        eventType: eventType == null ? null : _label(eventType),
        errorType: errorType == null ? null : _label(errorType),
      );
      if (_records.length == capacity) {
        final oldest = _records.values.first;
        if (identical(_latest[oldest.instanceId], oldest)) {
          _latest.remove(oldest.instanceId);
        }
      }
      _records.add(entry);
      if (after != null) _latest[instanceId] = entry;
      if (activity == StateActivity.disposed) _latest.remove(instanceId);
      notifySafe();
    } finally {
      _capturing = false;
    }
  }

  String _label(String label) => redactor.message(
    label.length <= 160 ? label : '${label.substring(0, 160)}…',
  );
}
