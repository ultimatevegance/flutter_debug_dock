import 'package:flutter/services.dart';
import 'package:flutter_debug_dock/flutter_debug_dock.dart';
import 'package:flutter_debug_dock/src/l10n/dock_locale.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late DebugKitController controller;
  late StateCollector collector;
  final first = Object();
  final second = Object();
  setUp(() {
    collector = StateCollector(
      snapshot: (state) => state as Map<String, Object?>?,
    );
    controller = DebugKitController(stateCollector: collector);
  });
  tearDown(() => controller.dispose());

  Future<void> mount(WidgetTester tester, {Locale? locale}) async {
    await tester.pumpWidget(
      DebugKit(
        controller: controller,
        locale: locale,
        enableHttpOverrides: false,
        child: const MaterialApp(home: Text('host')),
      ),
    );
    controller.selectTool(
      controller.tools.whereType<StateInspectorTool>().single,
    );
    await tester.pumpAndSettle();
  }

  void emit({bool alternate = false, bool error = false, String? longKey}) {
    collector.record(
      instance: alternate ? second : first,
      source: alternate ? StateSource.riverpod : StateSource.bloc,
      name: alternate ? 'cartProvider' : 'CheckoutBloc',
      activity: error ? StateActivity.error : StateActivity.changed,
      errorType: error ? 'StateError' : null,
      eventType: alternate || error ? null : 'PlaceOrder',
      previous: {
        'status': 'idle',
        'quantity': 2,
        'token': 'secretBefore',
        ?longKey: {
          'list': [1],
        },
      },
      current: {
        'status': 'loading',
        'quantity': 2,
        'token': 'secretAfter',
        ?longKey: {
          'list': [2],
        },
      },
    );
  }

  Finder key(String name) => find.byKey(ValueKey(name));
  Future<void> tap(WidgetTester tester, String name) async {
    final target = key(name);
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  testWidgets('search, framework, error, pause, resume and clear', (
    tester,
  ) async {
    await mount(tester);
    expect(find.text('No state changes yet'), findsOneWidget);
    emit();
    emit(alternate: true);
    emit(error: true);
    await tester.pumpAndSettle();
    await tap(tester, 'state_filter_riverpod');
    expect(find.text('cartProvider #2'), findsOneWidget);
    expect(find.text('CheckoutBloc #1'), findsNothing);
    await tap(tester, 'state_filter_errors');
    expect(find.textContaining('StateError'), findsOneWidget);
    await tap(tester, 'state_filter_all');
    await tester.enterText(find.byType(TextField), 'placeORDER');
    await tester.pumpAndSettle();
    expect(find.textContaining('PlaceOrder'), findsOneWidget);
    expect(find.textContaining('StateError'), findsNothing);
    await tap(tester, 'state_pause');
    emit();
    expect(collector.entries, hasLength(3));
    expect(find.text('Recording paused'), findsOneWidget);
    await tap(tester, 'state_pause');
    emit();
    expect(collector.entries, hasLength(4));
    await tap(tester, 'state_clear');
    expect(collector.entries, isEmpty);
    expect(find.text('No state changes yet'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    expect(collector.isActive, isFalse);
  });

  testWidgets('field diffs, safe copy and isolation by instance', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 1120);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    String? clipboard;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        clipboard = (call.arguments as Map<Object?, Object?>)['text'] as String;
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    await mount(tester);
    emit(alternate: true);
    emit();
    await tester.pumpAndSettle();
    await tap(tester, 'state_entry_2');
    expect(find.text('status'), findsOneWidget);
    expect(find.text('quantity'), findsOneWidget);
    expect(find.text('"idle"'), findsOneWidget);
    expect(find.text('"loading"'), findsOneWidget);
    await tap(tester, 'state_changes_only');
    expect(find.text('quantity'), findsNothing);
    await tap(tester, 'state_copy');
    expect(clipboard, contains('[redacted]'));
    expect(clipboard, contains('PlaceOrder'));
    expect(clipboard, isNot(contains('secret')));
    await tap(tester, 'state_focus');
    expect(find.text('CheckoutBloc #2'), findsOneWidget);
    expect(find.text('cartProvider #1'), findsNothing);
    await tap(tester, 'state_remove_instance');
    expect(find.text('cartProvider #1'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('focus keeps errors scoped and switching frameworks removes it', (
    tester,
  ) async {
    await mount(tester);
    emit(alternate: true);
    emit();
    await tester.pumpAndSettle();
    await tap(tester, 'state_entry_2');
    expect(find.bySemanticsLabel('Changes only'), findsOneWidget);
    await tap(tester, 'state_focus');
    expect(find.bySemanticsLabel('Only this instance #2'), findsOneWidget);
    await tap(tester, 'state_filter_errors');
    expect(key('state_remove_instance'), findsOneWidget);
    expect(find.bySemanticsLabel('Reset Filters'), findsOneWidget);
    emit(error: true);
    await tester.pumpAndSettle();
    expect(find.textContaining('StateError'), findsOneWidget);
    await tap(tester, 'state_filter_riverpod');
    expect(key('state_remove_instance'), findsNothing);
    expect(find.text('cartProvider #1'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('tool search, localized detail and back preserve feed filters', (
    tester,
  ) async {
    await mount(tester, locale: const Locale('zh'));
    controller.closeActiveSheetTool();
    await tester.pumpAndSettle();
    await tester.enterText(key('debug_kit_search_field'), 'riverpod');
    await tester.pumpAndSettle();
    await tester.tap(find.text('状态检查器').last);
    await tester.pumpAndSettle();
    emit();
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'checkout');
    await tester.pumpAndSettle();
    await tap(tester, 'state_entry_1');
    expect(find.textContaining('字段变化'), findsOneWidget);
    controller.setLocale(const Locale('fr'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Champs modifiés'), findsOneWidget);
    await tap(tester, 'state_back');
    expect(find.text('checkout'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  for (final locale in DebugKit.supportedLocales) {
    testWidgets(
      'nonempty timeline and diff fit at 320pt in $locale with 2x text',
      (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await mount(tester, locale: locale);
        final s = lookupDockLocalizations(locale);
        emit(longKey: 'longField' * 12);
        await tester.pumpAndSettle();
        expect(find.text(s.stateInspector), findsWidgets);
        await tester.tap(find.text('CheckoutBloc #1'));
        await tester.pumpAndSettle();
        expect(key('state_copy'), findsOneWidget);
        final list = key('state_details_1');
        for (var i = 0; i < 4; i++) {
          await tester.fling(list, const Offset(0, -320), 1450);
          await tester.pumpAndSettle();
        }
        expect(tester.takeException(), isNull);
        await tap(tester, 'state_back');
        await tester.pumpWidget(const SizedBox());
      },
    );
  }
}
