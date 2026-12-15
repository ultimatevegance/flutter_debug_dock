import 'package:material_ui/material_ui.dart';
import 'package:flutter_debug_dock/flutter_debug_dock.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DebugKit', () {
    late DebugKitController controller;

    setUp(() {
      controller = DebugKitController();
    });

    tearDown(() {
      controller.resetRuntimeFlags();
      controller.dispose();
    });

    testWidgets('should return child directly when enabled is false', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        DebugKit(
          enabled: false,
          controller: controller,
          enableHttpOverrides: false,
          child: const MaterialApp(home: Scaffold(body: Text('Host Only'))),
        ),
      );

      expect(find.text('Host Only'), findsOneWidget);
      expect(find.byKey(const Key('debug_kit_hud_pill')), findsNothing);
      expect(controller.consoleCollector.isActive, isFalse);
    });

    testWidgets('should mount around MaterialApp and navigate dock panels', (
      WidgetTester tester,
    ) async {
      controller.consoleCollector.log(
        'Boot diagnostics ok',
        level: LogLevel.info,
        tag: 'Test',
      );
      controller.networkCollector.recordDirect(
        HttpTransactionRecord(
          id: 'tx_1',
          method: 'GET',
          uri: Uri.parse('https://api.example.com/v1/health'),
          startTime: DateTime.now(),
          endTime: DateTime.now(),
          durationMs: 18,
          statusCode: 200,
          responseBody: '{"status":"healthy"}',
          state: HttpTransactionState.completed,
        ),
      );

      await tester.pumpWidget(
        DebugKit(
          enabled: true,
          controller: controller,
          enableHttpOverrides: false,
          environments: const <DebugEnvOption>[
            DebugEnvOption(name: 'Dev', baseUrl: 'https://dev.example.com'),
            DebugEnvOption(name: 'Prod', baseUrl: 'https://api.example.com'),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: Center(
                child: SizedBox(
                  key: Key('host_target_box'),
                  width: 140,
                  height: 60,
                  child: Text('Host Box'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pump();
      expect(find.byKey(const Key('debug_kit_hud_pill')), findsOneWidget);

      await tester.tap(find.byKey(const Key('debug_kit_hud_pill')));
      await tester.pumpAndSettle();

      expect(find.text('Debug Dock'), findsOneWidget);
      expect(find.byKey(const Key('debug_kit_search_field')), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('debug_kit_search_field')),
        'Console',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Console').last);
      await tester.pumpAndSettle();
      expect(find.textContaining('Boot diagnostics ok'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('debug_kit_search_field')),
        'Network',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Network').last);
      await tester.pumpAndSettle();
      expect(find.textContaining('/v1/health'), findsOneWidget);
    });

    testWidgets('should work cleanly when mounted inside MaterialApp.builder', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          builder: (BuildContext context, Widget? child) {
            return DebugKit(
              enabled: true,
              controller: controller,
              enableHttpOverrides: false,
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: const Scaffold(body: Text('Builder Host')),
        ),
      );

      await tester.pump();
      expect(find.text('Builder Host'), findsOneWidget);
      expect(find.byKey(const Key('debug_kit_hud_pill')), findsOneWidget);

      await tester.tap(find.byKey(const Key('debug_kit_hud_pill')));
      await tester.pumpAndSettle();
      expect(find.text('Debug Dock'), findsOneWidget);
    });

    testWidgets(
      'should activate WidgetInspectorTool overlay and hit-test host subtree',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          DebugKit(
            enabled: true,
            controller: controller,
            enableHttpOverrides: false,
            child: const MaterialApp(
              home: Scaffold(
                body: Center(
                  child: SizedBox(
                    key: Key('inspect_target'),
                    width: 120,
                    height: 80,
                    child: ColoredBox(color: Color(0xFF006FEE)),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.pump();
        final inspectorTool = controller.tools.firstWhere(
          (tool) => tool.id == 'widget_inspector',
        );
        controller.selectTool(inspectorTool);
        await tester.pumpAndSettle();

        expect(controller.activeOverlayTool?.id, 'widget_inspector');
        final targetCenter = tester.getCenter(
          find.byKey(const Key('inspect_target')),
        );
        await tester.tapAt(targetCenter);
        await tester.pumpAndSettle();

        expect(find.text('Exit'), findsOneWidget);

        await tester.tap(find.text('Exit'));
        await tester.pumpAndSettle();
        expect(controller.activeOverlayTool, isNull);
      },
    );

    testWidgets('should render TouchIndicatorListener without errors', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        DebugKit(
          enabled: true,
          controller: controller,
          enableHttpOverrides: false,
          child: const MaterialApp(
            home: Scaffold(body: Center(child: Text('Touch Area'))),
          ),
        ),
      );

      controller.setTouchIndicatorEnabled(true);
      await tester.pump();

      final gesture = await tester.startGesture(const Offset(100, 120));
      await tester.pump();
      await gesture.moveBy(const Offset(24, 18));
      await tester.pump();
      await gesture.up();
      await tester.pump();

      expect(controller.touchIndicatorEnabled, isTrue);
    });
  });
}
