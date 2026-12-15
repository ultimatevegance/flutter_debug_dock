import 'package:flutter/gestures.dart' show kDoubleTapTimeout;
import 'package:flutter/rendering.dart';
import 'package:flutter_debug_dock/flutter_debug_dock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('DebugKit on phones', () {
    for (final tool in const [ConsoleTool(), NetworkTool(), ChannelTool()]) {
      testWidgets(
        'should keep ${tool.title} filters usable with the keyboard open',
        (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = const Size(375, 667);
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          addTearDown(tester.view.resetViewInsets);
          final controller = DebugKitController();
          addTearDown(controller.dispose);
          controller.selectTool(tool);
          await tester.pumpWidget(
            MaterialApp(
              home: Material(child: DebugDockSheet(controller: controller)),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          switch (tool) {
            case ConsoleTool():
              controller.consoleCollector.log('One entry');
            case NetworkTool():
              controller.networkCollector.recordPending(
                method: 'GET',
                uri: Uri.parse('/'),
              );
            case ChannelTool():
              controller.channelCollector.record(
                channel: 'example',
                method: 'ping',
                direction: ChannelDirection.dartToNative,
              );
          }
          await tester.pumpAndSettle();
          for (final (size, keyboard) in const [
            (Size(375, 667), 300.0),
            (Size(667, 375), 190.0),
          ]) {
            await tester.enterText(find.byType(TextField), 'missing');
            tester.view.physicalSize = size;
            tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            expect(tester.testTextInput.isVisible, isTrue);
            final reset = find.text('Reset Filters');
            await tester.ensureVisible(reset);
            await tester.pumpAndSettle();
            expect(
              tester.getBottomLeft(reset).dy,
              lessThanOrEqualTo(size.height - keyboard),
            );
            await tester.tap(reset);
            await tester.pumpAndSettle();
            expect(reset, findsNothing);
            expect(tester.takeException(), isNull);
          }
        },
      );
    }

    testWidgets('should expand and dismiss the dock by dragging its header', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final controller = DebugKitController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        DebugKit(
          controller: controller,
          enableHttpOverrides: false,
          child: const MaterialApp(home: SizedBox()),
        ),
      );
      try {
        await tester.tap(find.bySemanticsLabel('Open Debug Dock'));
        await tester.pumpAndSettle();
        final header = find.text('Debug Dock');
        final halfTop = tester.getTopLeft(header).dy;
        await tester.tap(find.bySemanticsLabel('Expand Debug Dock'));
        await tester.pump(kDoubleTapTimeout);
        await tester.pumpAndSettle();
        expect(tester.getTopLeft(header).dy, lessThan(halfTop - 250));
        await tester.tap(find.bySemanticsLabel('Collapse Debug Dock'));
        await tester.pump(kDoubleTapTimeout);
        await tester.pumpAndSettle();
        expect(tester.getTopLeft(header).dy, closeTo(halfTop, 1));
        await tester.drag(header, const Offset(0, -310));
        await tester.pumpAndSettle();
        expect(tester.getTopLeft(header).dy, lessThan(halfTop - 250));
        await tester.fling(header, const Offset(0, 540), 1500);
        await tester.pumpAndSettle();
        expect(find.byType(DebugDockSheet), findsNothing);
        expect(find.byType(DebugHudPill), findsOneWidget);
      } finally {
        await tester.pumpWidget(const SizedBox());
      }
    });

    for (final size in [
      const Size(440, 956),
      const Size(375, 812),
      const Size(320, 568),
    ]) {
      testWidgets(
        'should fit environment and console tags at ${size.width} pt',
        (tester) async {
          tester.view.devicePixelRatio = 3;
          tester.view.physicalSize = size * 3;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final controller = DebugKitController();
          addTearDown(controller.dispose);
          await tester.pumpWidget(
            DebugKit(
              controller: controller,
              enableHttpOverrides: false,
              environments: const [
                DebugEnvOption(
                  name: 'Staging',
                  baseUrl: 'https://staging.example.com',
                ),
              ],
              child: const MaterialApp(home: SizedBox()),
            ),
          );
          try {
            controller.consoleCollector.log('hello', tag: 'Storage');
            controller.consoleCollector.log(
              'Paint diagnostic',
              level: LogLevel.error,
              tag: 'rendering library with a very long label',
              stackTrace: StackTrace.current,
            );
            await tester.pump();
            await tester.tap(find.byKey(const Key('debug_kit_hud_pill')));
            await tester.pumpAndSettle();
            expect(find.text('Staging'), findsOneWidget);
            if (size.width == 440) {
              expect(_isTruncated(tester, 'Staging'), isFalse);
            }
            await tester.ensureVisible(find.text('Console').last);
            await tester.pumpAndSettle();
            await tester.tap(find.text('Console').last);
            await tester.pumpAndSettle();
            expect(controller.consoleCollector.errorBadge.value, isNull);
            expect(find.text('Paint diagnostic'), findsOneWidget);
            if (size.width == 440) {
              expect(_isTruncated(tester, 'Storage'), isFalse);
            }
            await tester.ensureVisible(find.text('Error (1)'));
            await tester.pumpAndSettle();
            await tester.tap(find.text('Error (1)'));
            await tester.pumpAndSettle();
            expect(find.text('1 of 2 logs'), findsOneWidget);
            expect(find.text('hello'), findsNothing);
            await tester.ensureVisible(find.text('Stack trace'));
            await tester.pumpAndSettle();
            await tester.tap(find.text('Stack trace'));
            await tester.pumpAndSettle();
            expect(find.text('Hide stack trace'), findsOneWidget);
            expect(controller.consoleCollector.entries, hasLength(2));
            expect(tester.takeException(), isNull);
          } finally {
            await tester.pumpWidget(const SizedBox());
          }
        },
      );
    }
  });
}

bool _isTruncated(WidgetTester tester, String label) {
  final text = tester.renderObject<RenderParagraph>(find.text(label));
  return text.didExceedMaxLines;
}
