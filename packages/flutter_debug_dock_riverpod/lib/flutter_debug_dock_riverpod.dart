/// Optional Riverpod 3 observer for Debug Dock's State Inspector.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_debug_dock/flutter_debug_dock.dart';
import 'package:riverpod/riverpod.dart';

/// Register once in the root ProviderScope or an independent [ProviderContainer].
/// Observing does not read or subscribe to providers and preserves auto-dispose.
final class DebugKitRiverpodObserver extends ProviderObserver {
  /// Uses the global DebugKit controller unless a [collector] is provided.
  DebugKitRiverpodObserver({
    StateCollector? collector,
    bool enabled = kDebugMode,
  }) : _collector = enabled
           ? WeakReference(collector ?? DebugKit.I.stateCollector)
           : null;

  WeakReference<StateCollector>? _collector;

  /// Stops forwarding events from existing containers.
  void detach() => _collector = null;

  void _record(
    ProviderObserverContext context,
    StateActivity activity, {
    Object? previous,
    Object? current,
    String? errorType,
  }) {
    final collector = _collector?.target;
    if (collector == null || !collector.isRecording) return;
    final provider = context.provider;
    collector.record(
      source: StateSource.riverpod,
      instance: provider,
      scope: context.container,
      // Provider.toString can include private family arguments.
      name: provider.name ?? StateSnapshot.typeNameOf(provider),
      activity: activity,
      current: current,
      previous: previous,
      errorType: errorType,
    );
  }

  @override
  void didAddProvider(ProviderObserverContext context, Object? value) =>
      _record(context, StateActivity.created, current: value);

  @override
  void didUpdateProvider(
    ProviderObserverContext context,
    Object? previousValue,
    Object? newValue,
  ) => _record(
    context,
    StateActivity.changed,
    previous: previousValue,
    current: newValue,
  );

  @override
  void providerDidFail(
    ProviderObserverContext context,
    Object error,
    StackTrace stackTrace,
  ) => _record(
    context,
    StateActivity.error,
    errorType: StateSnapshot.typeNameOf(error),
  );

  @override
  void didDisposeProvider(ProviderObserverContext context) =>
      _record(context, StateActivity.disposed);
}
