import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_debug_dock/flutter_debug_dock.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ConsoleCollector', () {
    late DebugPrintCallback savedDebugPrint;
    late FlutterExceptionHandler? savedFlutterError;
    late ErrorCallback? savedPlatformError;

    setUp(() {
      savedDebugPrint = debugPrint;
      savedFlutterError = FlutterError.onError;
      savedPlatformError = PlatformDispatcher.instance.onError;
    });

    tearDown(() {
      debugPrint = savedDebugPrint;
      FlutterError.onError = savedFlutterError;
      PlatformDispatcher.instance.onError = savedPlatformError;
    });

    test('should intercept debugPrint, forward to prior callback, and restore on stop', () {
      final forwarded = <(String?, int?)>[];
      void priorDebugPrint(String? message, {int? wrapWidth}) {
        forwarded.add((message, wrapWidth));
      }

      debugPrint = priorDebugPrint;
      final collector = ConsoleCollector();
      addTearDown(collector.dispose);

      collector.start();
      expect(collector.isActive, isTrue);
      expect(debugPrint, isNot(equals(priorDebugPrint)));

      debugPrint('Application booted', wrapWidth: 120);
      debugPrint('[warn] Slow response');
      debugPrint('', wrapWidth: 80);

      expect(forwarded, <(String?, int?)>[
        ('Application booted', 120),
        ('[warn] Slow response', null),
        ('', 80),
      ]);
      expect(collector.entries, hasLength(2));
      expect(collector.entries[0].message, 'Application booted');
      expect(collector.entries[0].level, LogLevel.info);
      expect(collector.entries[0].tag, 'debugPrint');
      expect(collector.entries[1].message, '[warn] Slow response');
      expect(collector.entries[1].level, LogLevel.warning);

      collector.stop();
      expect(collector.isActive, isFalse);
      expect(debugPrint, equals(priorDebugPrint));

      debugPrint('After stop');
      expect(collector.entries, hasLength(2));
      expect(forwarded, hasLength(4));
    });

    test('should capture FlutterError.onError, forward to prior handler, and restore on stop', () {
      final forwardedErrors = <FlutterErrorDetails>[];
      void priorFlutterError(FlutterErrorDetails details) {
        forwardedErrors.add(details);
      }

      FlutterError.onError = priorFlutterError;
      final collector = ConsoleCollector();
      addTearDown(collector.dispose);

      collector.start();
      expect(FlutterError.onError, isNot(equals(priorFlutterError)));

      final stack = StackTrace.current;
      final details = FlutterErrorDetails(
        exception: StateError('RenderBox overflow'),
        library: 'rendering library',
        stack: stack,
      );

      FlutterError.reportError(details);

      expect(forwardedErrors, <FlutterErrorDetails>[details]);
      expect(collector.entries, hasLength(1));

      final entry = collector.entries.single;
      expect(entry.level, LogLevel.error);
      expect(entry.tag, 'rendering library');
      expect(entry.message, contains('RenderBox overflow'));
      expect(entry.stackTrace, stack);
      expect(
        collector.errorBadge.value,
        const DebugBadge(count: 1, isError: true),
      );

      collector.stop();
      expect(FlutterError.onError, equals(priorFlutterError));

      FlutterError.reportError(
        FlutterErrorDetails(exception: ArgumentError('after stop')),
      );
      expect(forwardedErrors, hasLength(2));
      expect(collector.entries, hasLength(1));
    });

    test('should increment errorBadge on error and fatal logs and reset on markErrorsRead', () {
      final collector = ConsoleCollector();
      addTearDown(collector.dispose);

      collector.log('debug detail', level: LogLevel.debug);
      collector.log('info message', level: LogLevel.info);
      collector.log('warning message', level: LogLevel.warning);
      expect(collector.errorBadge.value, isNull);

      collector.log(
        'request failed',
        level: LogLevel.error,
        tag: 'network',
        error: const FormatException('bad json'),
      );
      expect(
        collector.errorBadge.value,
        const DebugBadge(count: 1, isError: true),
      );

      collector.log('unhandled crash', level: LogLevel.fatal);
      expect(
        collector.errorBadge.value,
        const DebugBadge(count: 2, isError: true),
      );
      expect(
        collector.entries[3].message,
        'request failed\nFormatException: bad json',
      );
      expect(collector.reversedEntries.first.level, LogLevel.fatal);

      collector.markErrorsRead();
      expect(collector.errorBadge.value, isNull);
      expect(collector.entries, hasLength(5));

      collector.log('[error] inferred from debugPrint', level: LogLevel.error);
      expect(
        collector.errorBadge.value,
        const DebugBadge(count: 1, isError: true),
      );
    });

    test(
      'should remove all entries and reset errorBadge when clear is called',
      () {
        final collector = ConsoleCollector(capacity: 3);
        addTearDown(collector.dispose);

        var notifications = 0;
        collector.addListener(() {
          notifications++;
        });

        collector.log('one');
        collector.log('two', level: LogLevel.error);
        collector.log('three');
        collector.log('four', level: LogLevel.fatal);

        expect(collector.entries, hasLength(3));
        expect(collector.entries.map((e) => e.message).toList(), <String>[
          'two',
          'three',
          'four',
        ]);
        expect(
          collector.errorBadge.value,
          const DebugBadge(count: 2, isError: true),
        );

        final countBeforeClear = notifications;
        collector.clear();

        expect(collector.entries, isEmpty);
        expect(collector.reversedEntries, isEmpty);
        expect(collector.errorBadge.value, isNull);
        expect(notifications, greaterThan(countBeforeClear));
      },
    );
  });
}
