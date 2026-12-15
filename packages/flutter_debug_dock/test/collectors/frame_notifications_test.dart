import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_debug_dock/flutter_debug_dock.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DebugCollector frame notifications', () {
    testWidgets('should report paint errors without rebuilding during paint', (
      tester,
    ) async {
      final console = ConsoleCollector();
      final previous = FlutterError.onError;
      final error = FlutterErrorDetails(
        exception: FlutterError('Test paint failure'),
        library: 'rendering library',
      );
      var forwarded = 0;
      FlutterError.onError = (details) {
        if (identical(details, error)) {
          forwarded++;
        } else {
          previous?.call(details);
        }
      };
      console.start();
      try {
        final phases = <SchedulerPhase>[];
        console.errorBadge.addListener(() {
          phases.add(SchedulerBinding.instance.schedulerPhase);
        });
        await tester.pumpWidget(
          ValueListenableBuilder<DebugBadge?>(
            valueListenable: console.errorBadge,
            builder: (context, badge, child) => Semantics(
              label: 'Errors: ${badge?.count ?? 0}',
              textDirection: TextDirection.ltr,
              child: child,
            ),
            child: CustomPaint(
              painter: _ReportDuringPaint(() {
                FlutterError.reportError(error);
                FlutterError.reportError(error);
              }),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(forwarded, 2);
        expect(console.entries, hasLength(2));
        expect(console.errorBadge.value?.count, 2);
        expect(phases, [SchedulerPhase.postFrameCallbacks]);
        await tester.pump();
        expect(find.bySemanticsLabel('Errors: 2'), findsOneWidget);
      } finally {
        console.dispose();
        FlutterError.onError = previous;
      }
    });

    testWidgets('should publish only the latest counts after a frame', (
      tester,
    ) async {
      final console = ConsoleCollector();
      final network = NetworkCollector();
      final channel = ChannelCollector();
      addTearDown(console.dispose);
      addTearDown(network.dispose);
      addTearDown(channel.dispose);

      final badges = [
        console.errorBadge,
        network.failureBadge,
        channel.errorBadge,
      ];
      final updates = <int?>[];
      final phases = <SchedulerPhase>[];
      for (final badge in badges) {
        badge.addListener(() {
          phases.add(SchedulerBinding.instance.schedulerPhase);
          updates.add(badge.value?.count);
        });
      }
      var consoleUpdates = 0;
      console.addListener(() => consoleUpdates++);
      void recordFailures() {
        console.log('error', level: LogLevel.error);
        final id = network.recordPending(
          method: 'POST',
          uri: Uri.parse('/checkout'),
        );
        network.recordFailure(id, error: 'failed');
        channel.record(
          channel: 'mock',
          method: 'ping',
          direction: ChannelDirection.dartToNative,
          isError: true,
        );
      }

      await tester.pumpWidget(
        Builder(
          builder: (context) {
            recordFailures();
            console.markErrorsRead();
            network.markFailuresRead();
            channel.markErrorsRead();
            recordFailures();
            recordFailures();
            return const SizedBox();
          },
        ),
      );
      expect(updates, [2, 2, 2]);
      expect(phases, everyElement(SchedulerPhase.postFrameCallbacks));
      expect(consoleUpdates, 1);
      expect(console.entries, hasLength(3));
      await tester.pumpWidget(
        Builder(
          builder: (context) {
            console.clear();
            network.clear();
            channel.clear();
            return const SizedBox();
          },
        ),
      );
      expect(updates, [2, 2, 2, null, null, null]);
      expect(phases, everyElement(SchedulerPhase.postFrameCallbacks));
      expect(consoleUpdates, 2);
    });

    testWidgets('should not restore a badge that was read before delivery', (
      tester,
    ) async {
      final console = ConsoleCollector();
      addTearDown(console.dispose);
      final counts = <int?>[];
      console.errorBadge.addListener(() {
        counts.add(console.errorBadge.value?.count);
      });

      console.log('before the frame', level: LogLevel.error);
      expect(counts, [1]);
      SchedulerBinding.instance.addPostFrameCallback((_) {
        console.markErrorsRead();
      });
      await tester.pumpWidget(
        Builder(
          builder: (context) {
            console.log('during the frame', level: LogLevel.error);
            return const SizedBox();
          },
        ),
      );
      expect(counts, [1, null]);
      expect(console.errorBadge.value, isNull);
      expect(console.entries, hasLength(2));
    });

    testWidgets('should discard queued notifications on disposal', (
      tester,
    ) async {
      final console = ConsoleCollector();
      var updates = 0;
      console.addListener(() => updates++);
      console.errorBadge.addListener(() => updates++);
      await tester.pumpWidget(
        Builder(
          builder: (context) {
            console.log('failed', level: LogLevel.error);
            console.dispose();
            return const SizedBox();
          },
        ),
      );
      await tester.pump();
      expect(updates, 0);
      expect(tester.takeException(), isNull);
    });
  });
}

class _ReportDuringPaint extends CustomPainter {
  _ReportDuringPaint(this.report);

  final VoidCallback report;

  @override
  void paint(Canvas canvas, Size size) => report();

  @override
  bool shouldRepaint(_ReportDuringPaint oldDelegate) => false;
}
