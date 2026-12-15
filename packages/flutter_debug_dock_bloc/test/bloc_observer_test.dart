import 'dart:async';
import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:flutter_debug_dock/flutter_debug_dock.dart';
import 'package:flutter_debug_dock_bloc/flutter_debug_dock_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

class _Counter extends Cubit<int> {
  _Counter() : super(0);
  void fail() => addError(StateError('private'));
  void increment() => emit(state + 1);
}

class _LateCounter extends Cubit<int> {
  _LateCounter() : super(0) {
    offset = 0;
  }
  late final int offset;

  @override
  int get state => super.state + offset;
  void increment() => emit(state + 1);
}

class _Slow {}

class _Fast {}

class _Orders extends Bloc<Object, int> {
  _Orders(Future<void> gate) : super(0) {
    on<_Slow>((event, emit) async {
      await gate;
      emit(state + 10);
      emit(state + 1);
    });
    on<_Fast>((event, emit) => emit(state + 1));
  }
}

class _Existing extends BlocObserver {
  int changes = 0;
  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    changes++;
  }
}

void main() {
  final previous = Bloc.observer;
  late StateCollector collector;
  late _Existing existing;
  setUp(() {
    existing = _Existing();
    Bloc.observer = existing;
    collector = StateCollector(snapshot: (state) => {'count': state})..start();
  });
  tearDown(() {
    Bloc.observer = previous;
    collector.dispose();
  });

  test('a state getter that is not ready during construction does not break the host', () async {
    final detach = DebugKitBlocObserver.install(collector: collector);
    addTearDown(detach);
    final counter = _LateCounter();
    addTearDown(counter.close);
    counter.increment();
    expect(counter.state, 1);
    expect(collector.entries.single.activity, StateActivity.changed);
    expect(collector.entries.single.before!.fields!['count'], 0);
    expect(collector.entries.single.after!.fields!['count'], 1);
  });

  test(
    'preserves the host, handles errors and detaches from cached observers',
    () async {
      final detach = DebugKitBlocObserver.install(collector: collector);
      final counter = _Counter();
      addTearDown(counter.close);
      counter.increment();
      counter.fail();
      expect(collector.entries.map((entry) => entry.activity), [
        StateActivity.created,
        StateActivity.changed,
        StateActivity.error,
      ]);
      expect(collector.entries[1].source, StateSource.cubit);
      expect(collector.entries[1].before!.fields!['count'], 0);
      expect(collector.entries[1].after!.fields!['count'], 1);
      expect(collector.entries.last.errorType, 'StateError');
      expect(
        jsonEncode(collector.entries.last.toJson()),
        isNot(contains('private')),
      );
      detach();
      expect(Bloc.observer, same(existing));
      counter.increment();
      expect(existing.changes, 2);
      expect(collector.entries, hasLength(3));
    },
  );

  test(
    'one change per emission with correct concurrent event attribution',
    () async {
      final detach = DebugKitBlocObserver.install(collector: collector);
      addTearDown(detach);
      final gate = Completer<void>();
      final orders = _Orders(gate.future);
      final fast = orders.stream.first;
      orders.add(_Slow());
      orders.add(_Fast());
      await fast;
      gate.complete();
      await orders.close();
      final events = collector.entries.where(
        (e) => e.activity == StateActivity.event,
      );
      final changes = collector.entries.where(
        (e) => e.activity == StateActivity.changed,
      );
      expect(events.map((e) => e.eventType), ['_Slow', '_Fast']);
      expect(changes.map((e) => e.eventType), ['_Fast', '_Slow', '_Slow']);
      expect(changes.map((e) => e.after!.fields!['count']), [1, 11, 12]);
      expect(collector.entries.last.activity, StateActivity.disposed);
      expect(collector.entries.map((e) => e.instanceId).toSet(), hasLength(1));
      expect(existing.changes, 3);
    },
  );

  test('does not overwrite a newer observer, including a disabled install', () {
    DebugKitBlocObserver.install(enabled: false, collector: collector)();
    expect(Bloc.observer, same(existing));
    final detach = DebugKitBlocObserver.install(collector: collector);
    final newer = _Existing();
    Bloc.observer = newer;
    detach();
    expect(Bloc.observer, same(newer));
  });

  test(
    'stopped and paused collectors are inert, instance IDs stay distinct',
    () async {
      final detach = DebugKitBlocObserver.install(collector: collector);
      addTearDown(detach);
      final first = _Counter();
      final second = _Counter();
      expect(collector.entries.map((e) => e.instanceId).toSet(), hasLength(2));
      collector.setPaused(true);
      first.increment();
      expect(collector.entries, hasLength(2));
      collector.setPaused(false);
      first.increment();
      expect(collector.entries.last.before!.fields!['count'], 1);
      collector.stop();
      second.increment();
      await first.close();
      await second.close();
      expect(collector.entries, isEmpty);
      expect(existing.changes, 3);
    },
  );
}
