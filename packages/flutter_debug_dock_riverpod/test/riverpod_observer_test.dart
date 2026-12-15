import 'dart:convert';

import 'package:flutter_debug_dock/flutter_debug_dock.dart';
import 'package:flutter_debug_dock_riverpod/flutter_debug_dock_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/riverpod.dart';

class _Items extends Notifier<List<int>> {
  @override
  List<int> build() => [1];
  void append() {
    state.add(2);
    ref.notifyListeners();
  }
}

final _items = NotifierProvider<_Items, List<int>>(_Items.new, name: 'items');

final class _Host extends ProviderObserver {
  int updates = 0;
  @override
  void didUpdateProvider(
    ProviderObserverContext context,
    Object? previousValue,
    Object? newValue,
  ) {
    updates++;
  }
}

void main() {
  late StateCollector collector;
  late DebugKitRiverpodObserver observer;
  setUp(() {
    collector = StateCollector(
      snapshot: (v) => v is List<int> ? {'items': v} : null,
    )..start();
    observer = DebugKitRiverpodObserver(collector: collector);
  });
  tearDown(() => collector.dispose());
  test(
    'captures in-place mutation from prior snapshots without affecting host',
    () {
      final host = _Host();
      final container = ProviderContainer(observers: [host, observer]);
      addTearDown(container.dispose);
      container.read(_items.notifier).append();
      final change = collector.entries.last;
      expect(change.source, StateSource.riverpod);
      expect(change.name, 'items');
      expect(change.activity, StateActivity.changed);
      expect(change.before!.fields!['items'], [1]);
      expect(change.after!.fields!['items'], [1, 2]);
      observer.detach();
      container.read(_items.notifier).append();
      expect(host.updates, 2);
      expect(collector.entries, hasLength(2));
    },
  );

  test('family members and independent containers use distinct IDs without exposing arguments', () {
    final family = Provider.family<int, String>(
      (ref, key) => key.length,
      name: 'orders',
    );
    final first = ProviderContainer(observers: [observer]);
    final second = ProviderContainer(observers: [observer]);
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    first.read(family('private0'));
    first.read(family('private1'));
    second.read(family('private0'));
    expect(collector.entries.map((e) => e.instanceId).toSet(), hasLength(3));
    expect(
      jsonEncode(collector.entries.map((e) => e.toJson()).toList()),
      isNot(contains('private')),
    );
  });

  test('observation does not retain an auto-disposed provider', () async {
    var disposed = false;
    final temp = Provider.autoDispose<int>((ref) {
      ref.onDispose(() => disposed = true);
      return 1;
    }, name: 'temp');
    final container = ProviderContainer(observers: [observer]);
    addTearDown(container.dispose);
    final sub = container.listen(temp, (previous, next) {});
    sub.close();
    await container.pump();
    expect(disposed, isTrue);
    expect(collector.entries.map((e) => e.activity), [
      StateActivity.created,
      StateActivity.disposed,
    ]);
    expect(
      collector.entries.first.instanceId,
      collector.entries.last.instanceId,
    );
  });

  test(
    'provider failure exposes the type and no private exception text',
    () async {
      final container = ProviderContainer(
        observers: [observer],
        retry: (count, error) => null,
      );
      addTearDown(container.dispose);
      final failing = FutureProvider<int>(
        (ref) async => throw StateError('secret data'),
        name: 'checkout',
      );
      await expectLater(container.read(failing.future), throwsStateError);
      await container.pump();
      final errors = collector.entries.where(
        (e) => e.activity == StateActivity.error,
      );
      expect(errors.single.errorType, 'StateError');
      expect(
        jsonEncode(collector.entries.map((e) => e.toJson()).toList()),
        isNot(contains('secret data')),
      );
    },
  );

  test('disabled observer and stopped collector do not forward events', () {
    final disabled = DebugKitRiverpodObserver(
      collector: collector,
      enabled: false,
    );
    final first = ProviderContainer(observers: [disabled]);
    first.read(_items.notifier).append();
    first.dispose();
    expect(collector.entries, isEmpty);
    collector.stop();
    final next = ProviderContainer(observers: [observer]);
    next.read(_items.notifier).append();
    next.dispose();
    expect(collector.entries, isEmpty);
  });
}
