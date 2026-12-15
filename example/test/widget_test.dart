import 'package:material_ui/material_ui.dart';
import 'package:flutter_debug_dock/flutter_debug_dock.dart';
import 'package:flutter_debug_dock_example/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DebugKitPlaygroundApp', () {
    late DebugKitController controller;

    setUp(() {
      controller = DebugKitController();
    });

    tearDown(() {
      controller.resetRuntimeFlags();
      controller.dispose();
    });

    testWidgets(
      'should capture simulated Dio traffic and console logs into DebugKit',
      (WidgetTester tester) async {
        await tester.pumpWidget(DebugKitPlaygroundApp(controller: controller));
        await tester.pumpAndSettle();

        expect(find.text('Debug Dock Lab'), findsOneWidget);

        await tester.tap(find.text('GET 200 JSON'));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('GET /api/v1/profile -> 200'),
          findsOneWidget,
        );

        await tester.tap(find.text('Emit Console Logs'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Emitted 4 console logs'), findsOneWidget);

        await tester.tap(find.byKey(const Key('debug_kit_hud_pill')));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const Key('debug_kit_search_field')),
          'Network',
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Network').last);
        await tester.pumpAndSettle();

        expect(find.textContaining('/api/v1/profile'), findsOneWidget);
        expect(find.text('200'), findsWidgets);
      },
    );
  });
}
