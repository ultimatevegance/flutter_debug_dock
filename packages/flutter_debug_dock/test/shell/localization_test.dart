import 'dart:convert';
import 'dart:io';

import 'package:flutter_debug_dock/flutter_debug_dock.dart';
import 'package:flutter_debug_dock/src/l10n/dock_locale.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const hant = Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant');
  late DebugKitController controller;

  setUp(() => controller = DebugKitController());
  tearDown(() => controller.dispose());

  Widget app({Locale? locale}) => DebugKit(
    controller: controller,
    locale: locale,
    enableHttpOverrides: false,
    environments: const [
      DebugEnvOption(name: 'QA Server', baseUrl: 'https://example.org'),
    ],
    child: const MaterialApp(home: Text('Host')),
  );

  test(
    'English default, regional variants, script precedence and fallback',
    () {
      expect(controller.locale, const Locale('en'));
      for (final (requested, resolved) in const [
        (Locale('zh', 'CN'), Locale('zh')),
        (Locale('zh', 'TW'), hant),
        (Locale('zh', 'MO'), hant),
        (Locale('zh', 'HK'), hant),
        (
          Locale.fromSubtags(
            languageCode: 'zh',
            scriptCode: 'Hans',
            countryCode: 'TW',
          ),
          Locale('zh'),
        ),
        (Locale('pt', 'BR'), Locale('pt')),
        (Locale('fr', 'CA'), Locale('fr')),
        (Locale('ja', 'JP'), Locale('ja')),
        (Locale('it', 'IT'), Locale('en')),
      ]) {
        controller.setLocale(requested);
        expect(controller.locale, resolved, reason: requested.toLanguageTag());
      }
      expect(DebugKit.supportedLocales.first, const Locale('en'));
      expect(
        DebugKit.supportedLocales.map(DebugKit.languageName).toSet(),
        hasLength(9),
      );
      expect(DebugKit.languageName(hant), '繁體中文');
      expect(DebugKit.languageName(const Locale('zh')), '简体中文');
    },
  );

  test('English count labels distinguish singular and plural', () {
    final strings = lookupDockLocalizations(const Locale('en'));
    expect(strings.hudStatus(60, 1), '60 FPS, 1 unread error');
    expect(strings.hudStatus(30, 0), '30 FPS, 0 unread errors');
    expect(strings.logsCopied(1), 'Copied 1 log');
    expect(strings.logsCopied(3), 'Copied 3 logs');
    expect(strings.samples(1), '1 sample');
    expect(strings.logCount(1, 1), '1 of 1 log');
    expect(strings.logCount(1, 2), '1 of 2 logs');
  });

  test('all catalogs have the same keys and placeholders', () {
    Map<String, String> messages(String tag) {
      final file = File('lib/src/l10n/dock_$tag.arb');
      final values =
          jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      expect(values['@@locale'], tag);
      values.removeWhere((key, _) => key.startsWith('@'));
      return values.cast<String, String>();
    }

    Set<String> placeholders(String value) =>
        RegExp(r'\{(\w+)[,}]').allMatches(value).map((m) => m[1]!).toSet();

    final english = messages('en');
    for (final locale in DebugKit.supportedLocales) {
      final values = messages(locale.toString());
      expect(values.keys, unorderedEquals(english.keys), reason: '$locale');
      for (final key in english.keys) {
        final value = values[key]!;
        expect(value.trim(), isNotEmpty, reason: '$locale $key');
        expect(
          placeholders(value),
          placeholders(english[key]!),
          reason: '$locale $key',
        );
      }
    }
  });

  testWidgets(
    'picker changes only the dock, including search and pinned tools',
    (tester) async {
      tester.platformDispatcher.localeTestValue = const Locale('zh', 'CN');
      addTearDown(tester.platformDispatcher.clearLocaleTestValue);
      controller.openDock();
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(find.text('Console'), findsWidgets);
      final host = tester.element(find.text('Host'));
      final hostLocale = Localizations.localeOf(host);
      await tester.tap(find.byKey(const Key('debug_dock_language')));
      await tester.pumpAndSettle();
      final target = find.text('简体中文');
      await tester.dragUntilVisible(
        target,
        find.byType(ListView).first,
        const Offset(0, -150),
      );
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();

      expect(controller.locale, const Locale('zh'));
      expect(Localizations.localeOf(host), hostLocale);
      expect(find.text('QA Server'), findsOneWidget);
      expect(find.text('控制台'), findsWidgets);
      expect(find.text('Console'), findsNothing);
      const search = Key('debug_kit_search_field');
      for (final term in ['网络', 'Network', 'dio']) {
        await tester.enterText(find.byKey(search), term);
        await tester.pumpAndSettle();
        expect(find.text('HTTP、JSON 和 cURL'), findsOneWidget);
      }
      await tester.tap(find.text('HTTP、JSON 和 cURL'));
      await tester.pumpAndSettle();
      expect(find.text('暂无 HTTP 请求'), findsOneWidget);

      controller.setLocale(const Locale('fr'));
      await tester.pumpAndSettle();
      expect(find.text('Réseau'), findsOneWidget);
      expect(find.text('Aucun trafic HTTP pour le moment'), findsOneWidget);
      expect(controller.activeSheetTool?.id, 'network');
      expect(Localizations.localeOf(host), hostLocale);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'wrapper updates locale and restores the previous controller state',
    (tester) async {
      controller.setLocale(const Locale('de'));
      await tester.pumpWidget(app(locale: const Locale('zh', 'HK')));
      await tester.pumpAndSettle();
      expect(controller.locale, hant);
      expect(find.bySemanticsLabel('開啟 Debug Dock'), findsOneWidget);
      await tester.pumpWidget(app(locale: const Locale('ja')));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Debug Dock を開く'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      expect(controller.locale, const Locale('de'));
    },
  );

  testWidgets('log text and search state survive a language change', (
    tester,
  ) async {
    controller.consoleCollector.log('raw log 123', level: LogLevel.warning);
    controller.selectTool(const ConsoleTool());
    await tester.pumpWidget(app(locale: const Locale('ja')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '警告');
    await tester.pumpAndSettle();
    expect(find.text('raw log 123'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'raw');
    controller.setLocale(const Locale('es'));
    await tester.pumpAndSettle();
    expect(find.text('raw'), findsOneWidget);
    expect(find.text('raw log 123'), findsOneWidget);
    expect(find.text('AVISO'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('localized confirmation keeps adapter names and keys intact', (
    tester,
  ) async {
    final store = MapStorageAdapter(
      name: 'Prod KV',
      initialData: {'Raw_ID': 42},
    );
    controller.configureStorageAdapters([store]);
    controller.selectTool(const StorageTool());
    await tester.pumpWidget(app(locale: const Locale('zh')));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('删除键'));
    await tester.pumpAndSettle();
    expect(find.text('要从Prod KV中删除“Raw_ID”吗？'), findsOneWidget);
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(await store.readAll(), {'Raw_ID': 42});
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'a standalone sheet follows its controller without host delegates',
    (tester) async {
      controller.registerTools(const [NetworkTool(), _CustomTool()]);
      controller.setLocale(const Locale('ja'));
      controller.openDock();
      await tester.pumpWidget(
        MaterialApp(
          home: Material(child: DebugDockSheet(controller: controller)),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('ネットワーク'), findsWidgets);
      expect(find.text('Custom probe'), findsWidgets);
      await tester.tap(find.byKey(const Key('debug_dock_language')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Deutsch'));
      await tester.pumpAndSettle();
      expect(controller.locale, const Locale('de'));
      expect(find.text('Netzwerk'), findsWidgets);
      expect(find.text('Custom probe'), findsWidgets);
      expect(find.text('My custom label'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

  for (final locale in DebugKit.supportedLocales) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('built-in tools at 320pt in $locale with ${scale}x text', (
        tester,
      ) async {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(320, 568);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        controller.openDock();
        await tester.pumpWidget(app(locale: locale));
        await tester.pumpAndSettle();
        final strings = lookupDockLocalizations(locale);
        expect(find.text(strings.layoutBounds), findsOneWidget);
        expect(tester.takeException(), isNull, reason: '$locale launcher');
        if (scale > 1) {
          await tester.drag(find.text('Debug Dock'), const Offset(0, -275));
          await tester.pumpAndSettle();
        }
        expect(find.text(strings.console), findsWidgets);
        controller.channelCollector.record(
          channel: 'test',
          method: 'ping',
          durationMs: 25,
          direction: ChannelDirection.dartToNative,
        );
        controller.consoleCollector.log('raw log', level: LogLevel.error);
        controller.networkCollector.recordPending(
          method: 'GET',
          uri: Uri.parse('/test'),
        );

        for (final tool in controller.tools) {
          controller.selectTool(tool);
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull, reason: '$locale ${tool.id}');
          final title = switch (tool) {
            ConsoleTool() => strings.console,
            NetworkTool() => strings.network,
            StateInspectorTool() => strings.stateInspector,
            PerformanceTool() => strings.performance,
            ChannelTool() => strings.channels,
            StorageTool() => strings.storage,
            SystemControlsTool() => strings.systemEnv,
            WidgetInspectorTool() => strings.inspector,
            AlignmentRulerTool() => strings.ruler,
            ColorLoupeTool() => strings.loupe,
            _ => fail('Unexpected tool ${tool.id}'),
          };
          expect(find.text(title), findsWidgets, reason: '$locale ${tool.id}');
        }
        await tester.pumpWidget(const SizedBox());
      });
    }
  }
}

class _CustomTool extends DebugTool {
  const _CustomTool();

  @override
  String get id => 'console';

  @override
  String get title => 'Custom probe';

  @override
  String get subtitle => 'My custom label';

  @override
  IconData get icon => Icons.bug_report_rounded;

  @override
  DebugToolCategory get category => DebugToolCategory.logs;
}
