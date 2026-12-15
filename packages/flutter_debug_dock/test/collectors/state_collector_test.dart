import 'dart:convert';

import 'package:flutter_debug_dock/flutter_debug_dock.dart';
import 'package:flutter_test/flutter_test.dart';

final class _Private {
  @override
  String toString() => throw StateError('Do not stringify this object');
}

void main() {
  late StateCollector collector;
  final identity = Object();

  void record(
    Object? current, {
    Object? previous,
    Object? owner,
    StateActivity activity = StateActivity.changed,
    Object? scope,
  }) {
    collector.record(
      instance: owner ?? identity,
      source: StateSource.riverpod,
      name: 'cart',
      activity: activity,
      current: current,
      previous: previous,
      scope: scope,
    );
  }

  tearDown(() => collector.dispose());

  test('metadata only by default and no records outside a session', () {
    collector = StateCollector();
    record('sensitive');
    expect(collector.entries, isEmpty);
    collector.start();
    record(_Private(), previous: 'sensitive');
    final row = collector.entries.single;
    expect(row.after?.type, '_Private');
    expect(row.before?.type, 'String');
    expect(row.after?.fields, isNull);
    expect(jsonEncode(row.toJson()), isNot(contains('sensitive')));
    expect(collector.capacity, 200);
    collector.stop();
    record(_Private());
    expect(collector.entries, isEmpty);
  });

  test('snapshots mask nested keys and do not retain mutable lists', () {
    collector = StateCollector(
      redactor: const NetworkRedactor(extraKeys: {'user-id'}),
      snapshot: (value) => value as Map<String, Object?>?,
    )..start();
    final list = [1, 2];
    final state = <String, Object?>{
      'items': list,
      'nested': {
        'password': 'hidden',
        'userId': 13,
        'access_token': 'sensitive',
      },
      'headers': [
        {'Authorization': 'Basic private'},
      ],
      'other': _Private(),
    };
    record(state, activity: StateActivity.created);
    list.add(3);
    record(state, previous: state);
    final row = collector.entries.last;
    expect(row.before?.fields?['items'], [1, 2]);
    expect(row.after?.fields?['items'], [1, 2, 3]);
    expect(row.after!.truncated, isTrue);
    final encoded = jsonEncode(row.toJson());
    expect(encoded, contains('[redacted]'));
    for (final value in ['hidden', 'sensitive', 'private', '"userId":13']) {
      expect(encoded, isNot(contains(value)));
    }
    expect(() => row.after!.fields!['items'] = 42, throwsUnsupportedError);
    expect(
      () => (row.after!.fields!['items'] as List<Object?>).add(4),
      throwsUnsupportedError,
    );
    final diff = StateFieldDiff.compare(
      row.before!.fields!,
      row.after!.fields!,
    );
    expect(diff.where((field) => field.changed).single.path, 'items[2]');
  });

  test('previews filter encoded JSON and preserve Unicode boundaries', () {
    collector = StateCollector(
      snapshot: (v) => {'payload': v, 'emoji': '${'a' * 511}🛍️'},
    )..start();
    record('{"nested":{"apiKey":"private"}}', activity: StateActivity.created);
    final snapshot = collector.entries.single.after!;
    expect(snapshot.fields!['payload'], contains('[redacted]'));
    expect(jsonEncode(snapshot.toJson()), isNot(contains('private')));
    expect(snapshot.fields!['emoji'], '${'a' * 511}…');
    expect(snapshot.truncated, isTrue);
    record('{"password":"private${'x' * 900}"}');
    expect(
      jsonEncode(collector.entries.last.toJson()),
      isNot(contains('private')),
    );
  });

  test('last stored baseline belongs to its own instance and container', () {
    collector = StateCollector(snapshot: (value) => {'count': value})..start();
    final a = Object(), b = Object();
    record(1, scope: a, activity: StateActivity.created);
    record(9, scope: b, activity: StateActivity.created);
    record(2, scope: a, previous: 1);
    record(10, scope: b, previous: 9);
    expect(collector.entries.map((e) => e.instanceId), [1, 2, 1, 2]);
    expect(collector.entries.last.before!.fields!['count'], 9);
    expect(collector.entries[2].before!.fields!['count'], 1);
  });

  test('pause, clear and eviction discard stale mutable baselines', () {
    var calls = 0;
    collector = StateCollector(
      capacity: 2,
      snapshot: (value) {
        calls++;
        return {'value': value};
      },
    )..start();
    final items = [0];
    record(items, activity: StateActivity.created);
    collector.setPaused(true);
    items.add(1);
    record(items, previous: items);
    expect(calls, 1);
    expect(collector.entries, hasLength(1));
    collector.setPaused(false);
    record(items, previous: items);
    expect(collector.entries.last.before, isNull);
    record('x', owner: Object());
    record('y', owner: Object());
    expect(collector.reversedEntries.map((e) => e.id), [4, 3]);
    record(items, previous: items);
    expect(collector.entries.last.before, isNull);
    collector.clear();
    record(items, previous: items);
    expect(collector.entries.single.before, isNull);
    expect(collector.entries.single.id, 6);
  });

  test(
    'limits cyclic, huge, and unsupported previews without retaining errors',
    () {
      final cycle = <Object?>[];
      cycle.add(cycle);
      collector = StateCollector(
        snapshot: (value) {
          if (value == 'bad') throw StateError('private data');
          record('recursive');
          return {
            'loop': cycle,
            'huge': 'x' * 50000,
            'nan': double.nan,
            'items': List<int>.generate(1000, (i) => i),
          };
        },
      )..start();
      record('ok', activity: StateActivity.created);
      expect(collector.entries, hasLength(1));
      final data = collector.entries.first.after!;
      expect(data.truncated, isTrue);
      expect((data.fields!['items'] as List<Object?>).length, lessThan(128));
      expect(jsonEncode(data.fields).length, lessThan(4096));
      record('bad', previous: 'ok');
      expect(collector.entries.last.after!.failed, isTrue);
      expect(
        jsonEncode(collector.entries.last.toJson()),
        isNot(contains('private data')),
      );
    },
  );

  test('bounded storage and stable IDs during a burst of events', () {
    collector = StateCollector()..start();
    for (var i = 0; i < 10000; i++) {
      record(i, previous: i - 1);
    }
    expect(collector.entries, hasLength(200));
    expect(collector.entries.first.id, 9801);
    expect(collector.entries.last.id, 10000);
    expect(collector.entries.map((e) => e.instanceId).toSet(), {1});
  });

  test(
    'diff distinguishes null, removed, added, unchanged and nested paths',
    () {
      collector = StateCollector();
      final changes = StateFieldDiff.compare(
        {
          'nullable': null,
          'count': 1,
          'map': {
            'a.b': [5],
          },
        },
        {
          'added': null,
          'count': 1,
          'map': {
            'a.b': [6],
          },
        },
      );
      expect(changes.map((v) => v.path), [
        'nullable',
        'count',
        'map["a.b"][0]',
        'added',
      ]);
      expect(changes.map((v) => v.changed), [true, false, true, true]);
      expect(changes.first.hasAfter, isFalse);
      expect(changes.last.hasBefore, isFalse);
    },
  );
}
