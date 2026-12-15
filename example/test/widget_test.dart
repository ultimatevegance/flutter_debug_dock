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

    testWidgets('the playground opts in to dock language changes', (
      tester,
    ) async {
      await tester.pumpWidget(DebugKitPlaygroundApp(controller: controller));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('playground_language')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Français'));
      await tester.pumpAndSettle();
      expect(controller.locale, const Locale('fr'));
      expect(find.text('Requêtes réseau'), findsOneWidget);
      await tester.tap(find.text('POST 500 Erreur'));
      await tester.pumpAndSettle();
      expect(find.textContaining('500 (enregistrée)'), findsOneWidget);

      await tester.tap(find.text('Ouvrir'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('debug_dock_language')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('日本語'));
      await tester.pumpAndSettle();
      expect(controller.locale, const Locale('ja'));
      expect(find.text('ネットワーク'), findsWidgets);
      controller.closeDock();
      await tester.pumpAndSettle();
      expect(find.text('パネルを開く'), findsOneWidget);
      expect(find.textContaining('500（記録済み）'), findsOneWidget);
      expect(controller.networkCollector.entries.last.statusCode, 500);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets(
      'all languages retain the selected server and edited preferences',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(320, 568);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(DebugKitPlaygroundApp(controller: controller));
        await tester.pumpAndSettle();
        controller.selectEnvironment(controller.environments[1]);
        await controller.storageAdapters.first.write('custom', 42);
        for (final locale in DebugKit.supportedLocales) {
          controller.setLocale(locale);
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: locale.toLanguageTag(),
          );
          final title = find.byKey(const Key('playground_language'));
          expect(Localizations.localeOf(tester.element(title)), locale);
          expect(
            controller.selectedEnvironment?.baseUrl,
            'https://staging.api.example.com',
          );
          expect(
            (await controller.storageAdapters.first.readAll())['custom'],
            42,
          );
          await tester.fling(
            find.byType(ListView).first,
            const Offset(0, -800),
            2400,
          );
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: locale.toLanguageTag(),
          );
          await tester.fling(
            find.byType(ListView).first,
            const Offset(0, 800),
            2400,
          );
          await tester.pumpAndSettle();
        }
        await tester.pumpWidget(const SizedBox());
      },
    );
  });
}
