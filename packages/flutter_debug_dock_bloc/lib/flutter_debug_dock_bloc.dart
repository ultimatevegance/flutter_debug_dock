/// Optional Bloc and Cubit observer for Debug Dock's State Inspector.
library;

import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_debug_dock/flutter_debug_dock.dart';

/// Records Bloc and Cubit activity without storing events or Bloc instances.
///
/// Install once before constructing any Blocs. Pass your controller's
/// [StateCollector] when using a custom DebugKit controller.
final class DebugKitBlocObserver extends BlocObserver {
  /// Creates a passive observer for use with [MultiBlocObserver].
  DebugKitBlocObserver({StateCollector? collector, bool enabled = kDebugMode})
    : _collector = enabled
          ? WeakReference(collector ?? DebugKit.I.stateCollector)
          : null;

  WeakReference<StateCollector>? _collector;
  final _transition = Expando<String>();

  /// Adds the dock alongside the current observer. Call the returned function
  /// to disconnect existing Blocs and restore the previous observer if owned.
  /// Do this once at application startup, outside of widget build methods.
  static VoidCallback install({
    StateCollector? collector,
    bool enabled = kDebugMode,
  }) {
    if (!enabled) return () {};
    final previous = Bloc.observer;
    final observer = DebugKitBlocObserver(collector: collector, enabled: true);
    final combined = MultiBlocObserver(observers: [previous, observer]);
    Bloc.observer = combined;
    return () {
      observer.detach();
      if (identical(Bloc.observer, combined)) Bloc.observer = previous;
    };
  }

  /// Stops forwarding, including from Blocs that cached this observer.
  void detach() => _collector = null;

  void _record(
    BlocBase<dynamic> bloc,
    StateActivity activity, {
    Object? previous,
    Object? current,
    String? eventType,
    String? errorType,
  }) {
    final collector = _collector?.target;
    if (collector == null || !collector.isRecording) return;
    collector.record(
      source: bloc is Cubit<dynamic> ? StateSource.cubit : StateSource.bloc,
      instance: bloc,
      name: StateSnapshot.typeNameOf(bloc),
      activity: activity,
      current: current,
      previous: previous,
      eventType: eventType,
      errorType: errorType,
    );
  }

  @override
  void onCreate(BlocBase<dynamic> bloc) {
    super.onCreate(bloc);
    if (_collector?.target?.isRecording != true) return;
    // BlocBase invokes this during construction. A subclass may have an
    // overridden getter that relies on fields initialized by its constructor.
    final Object? initial;
    try {
      initial = bloc.state;
    } catch (_) {
      return;
    }
    _record(bloc, StateActivity.created, current: initial);
  }

  @override
  void onEvent(Bloc<dynamic, dynamic> bloc, Object? event) {
    super.onEvent(bloc, event);
    if (_collector?.target?.isRecording != true) return;
    _record(
      bloc,
      StateActivity.event,
      eventType: StateSnapshot.typeNameOf(event),
    );
  }

  @override
  void onTransition(
    Bloc<dynamic, dynamic> bloc,
    Transition<dynamic, dynamic> transition,
  ) {
    super.onTransition(bloc, transition);
    // A transition is immediately followed by its change. Use the transition's
    // actual event, never the most recently dispatched (possibly async) event.
    if (_collector?.target?.isRecording ?? false) {
      _transition[bloc] = StateSnapshot.typeNameOf(transition.event);
    }
  }

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    final event = _transition[bloc];
    if (event != null) _transition[bloc] = null;
    _record(
      bloc,
      StateActivity.changed,
      previous: change.currentState,
      current: change.nextState,
      eventType: event,
    );
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    super.onError(bloc, error, stackTrace);
    _transition[bloc] = null;
    _record(
      bloc,
      StateActivity.error,
      errorType: StateSnapshot.typeNameOf(error),
    );
  }

  @override
  void onClose(BlocBase<dynamic> bloc) {
    super.onClose(bloc);
    _transition[bloc] = null;
    _record(bloc, StateActivity.disposed);
  }
}
