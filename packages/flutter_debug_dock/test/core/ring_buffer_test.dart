import 'package:flutter_debug_dock/flutter_debug_dock.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RingBuffer', () {
    test('should throw RangeError when capacity is zero or negative', () {
      expect(() => RingBuffer<int>(0), throwsRangeError);
      expect(() => RingBuffer<int>(-1), throwsRangeError);
      expect(() => RingBuffer<String>(-42), throwsRangeError);
    });

    test('should start empty and update length and emptiness flags on add', () {
      final buffer = RingBuffer<String>(3);

      expect(buffer.capacity, 3);
      expect(buffer.length, 0);
      expect(buffer.isEmpty, isTrue);
      expect(buffer.isNotEmpty, isFalse);
      expect(buffer.toList(), isEmpty);
      expect(buffer.reversedList, isEmpty);
      expect(buffer.values, isEmpty);

      buffer.add('first');

      expect(buffer.length, 1);
      expect(buffer.isEmpty, isFalse);
      expect(buffer.isNotEmpty, isTrue);
      expect(buffer.toList(), <String>['first']);
    });

    test(
      'should enforce capacity by evicting oldest entries in FIFO order',
      () {
        final buffer = RingBuffer<int>(3);

        buffer.add(1);
        buffer.add(2);
        buffer.add(3);
        expect(buffer.toList(), <int>[1, 2, 3]);
        expect(buffer.length, 3);

        buffer.add(4);
        expect(buffer.toList(), <int>[2, 3, 4]);
        expect(buffer.length, 3);

        buffer.add(5);
        buffer.add(6);
        expect(buffer.toList(), <int>[4, 5, 6]);
        expect(buffer.values.toList(), <int>[4, 5, 6]);
        expect(buffer.length, 3);
      },
    );

    test(
      'should support single-slot capacity without retaining evicted items',
      () {
        final buffer = RingBuffer<String>(1);

        buffer.add('a');
        expect(buffer.toList(), <String>['a']);

        buffer.add('b');
        expect(buffer.toList(), <String>['b']);
        expect(buffer.reversedList, <String>['b']);
        expect(buffer.length, 1);
      },
    );

    test(
      'should return items in reverse chronological order via reversedList',
      () {
        final buffer = RingBuffer<int>(4);

        buffer.add(10);
        buffer.add(20);
        buffer.add(30);
        buffer.add(40);
        buffer.add(50);

        expect(buffer.toList(), <int>[20, 30, 40, 50]);
        expect(buffer.reversedList, <int>[50, 40, 30, 20]);
      },
    );

    test(
      'should remove all entries on clear and allow subsequent additions',
      () {
        final buffer = RingBuffer<int>(3);

        buffer.add(1);
        buffer.add(2);
        buffer.add(3);
        buffer.clear();

        expect(buffer.length, 0);
        expect(buffer.isEmpty, isTrue);
        expect(buffer.isNotEmpty, isFalse);
        expect(buffer.toList(), isEmpty);
        expect(buffer.reversedList, isEmpty);

        buffer.add(99);
        expect(buffer.length, 1);
        expect(buffer.toList(), <int>[99]);
        expect(buffer.reversedList, <int>[99]);
      },
    );
  });
}
