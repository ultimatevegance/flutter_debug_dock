import 'dart:convert';

import 'package:flutter/gestures.dart'
    show PointerDeviceKind, kDoubleTapTimeout, kSecondaryMouseButton;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_debug_dock/flutter_debug_dock.dart';
import 'package:flutter_debug_dock/src/l10n/dock_locale.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late DebugKitController controller;
  late List<String> clipboard;

  setUp(() {
    controller = DebugKitController();
    clipboard = [];
  });
  tearDown(() => controller.dispose());

  Future<void> tap(WidgetTester tester, Finder target) async {
    expect(target.hitTestable(), findsOneWidget);
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> open(
    WidgetTester tester, {
    String? request,
    String? response,
    String tab = 'Response',
    Size size = const Size(440, 956),
    bool expandDock = true,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          clipboard.add(call.arguments['text'] as String);
        }
        return null;
      },
    );
    controller.selectTool(const NetworkTool());
    final collector = controller.networkCollector;
    final id = collector.recordPending(
      method: 'POST',
      uri: Uri.parse('https://example.com/checkout'),
      requestBody: request,
    );
    collector.recordComplete(id, statusCode: 500, responseBody: response);
    await tester.pumpWidget(
      DebugKit(
        controller: controller,
        enableHttpOverrides: false,
        child: const MaterialApp(home: SizedBox()),
      ),
    );
    await tester.pumpAndSettle();
    if (expandDock) {
      await tester.tap(find.bySemanticsLabel('Expand Debug Dock'));
      await tester.pump(kDoubleTapTimeout);
    } else {
      await tester.ensureVisible(find.text('/checkout'));
    }
    await tester.pumpAndSettle();
    await tap(tester, find.text('/checkout'));
    await tap(tester, find.text(tab));
  }

  Future<void> search(WidgetTester tester, String query) async {
    await tester.enterText(find.byType(TextField), query);
    await tester.pumpAndSettle();
  }

  Finder row(String text) => find.text(text, findRichText: true);

  Future<void> clearSearch(WidgetTester tester) => tap(
    tester,
    find.descendant(
      of: find.byType(HeroSearchField),
      matching: find.byIcon(Icons.close_rounded),
    ),
  );

  testWidgets(
    'keys and values highlight, wrap and restore the original folds',
    (tester) async {
      await open(
        tester,
        request: '{"cart":1}',
        response: '{"data":{"order":{"status":"STATUS failed"}},"ok":false}',
      );
      final target = row('status: "STATUS failed"');
      expect(target, findsNothing);
      await tap(tester, row('data: {1}'));
      expect(row('order: {1}'), findsNothing);
      await search(tester, 'staTUS');
      expect(find.text('1/2'), findsOneWidget);
      expect(target.hitTestable(), findsOneWidget);
      List<Color?> highlights() {
        final span = tester.widget<RichText>(target).text as TextSpan;
        return span.children!
            .map((s) => s.style?.backgroundColor)
            .whereType<Color>()
            .toList();
      }

      final first = highlights();
      expect(first.toSet(), hasLength(2));
      await tap(tester, find.bySemanticsLabel('Previous match'));
      expect(find.text('2/2'), findsOneWidget);
      expect(highlights(), first.reversed.toList());
      controller.networkCollector.recordPending(
        method: 'GET',
        uri: Uri.parse('/other'),
      );
      await tester.pumpAndSettle();
      expect(find.text('2/2'), findsOneWidget);
      await tap(tester, find.bySemanticsLabel('Next match'));
      expect(find.text('1/2'), findsOneWidget);
      await clearSearch(tester);
      expect(row('order: {1}'), findsNothing);
      await tap(tester, find.bySemanticsLabel('Expand all'));
      expect(target, findsOneWidget);
      await tap(tester, find.bySemanticsLabel('Collapse all'));
      expect(row('data: {1}'), findsNothing);
      await search(tester, 'missing');
      expect(find.text('No matches'), findsOneWidget);
      await tap(tester, find.text('Request'));
      expect(row('cart: 1'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );
      expect(find.text('No matches'), findsNothing);
    },
  );

  testWidgets('tap copies a value; long press offers key, path and value', (
    tester,
  ) async {
    await open(
      tester,
      tab: 'Request',
      request: r'{"items":[{"a.b":"line\nbreak"}],"flags":[true]}',
    );
    await search(tester, 'break');
    final target = row('a.b: "line↵break"');
    await tap(tester, target);
    expect(clipboard, ['line\nbreak']);
    for (final (label, expected) in [
      ('Copy key', 'a.b'),
      ('Copy path', 'items[0]["a.b"]'),
      ('Copy value', 'line\nbreak'),
    ]) {
      await tester.longPress(target);
      await tester.pumpAndSettle();
      expect(find.text('items[0]["a.b"]'), findsOneWidget);
      await tap(tester, find.text(label));
      expect(clipboard.last, expected);
      expect(find.text('Copy path'), findsNothing);
    }
    await tester.longPress(row('[0]: true'));
    await tester.pumpAndSettle();
    expect(find.text('Copy key'), findsNothing);
    await tap(tester, find.text('Copy path'));
    expect(clipboard.last, 'flags[0]');
    await tester.longPress(target);
    await tester.pumpAndSettle();
    await tap(tester, find.text('Cancel'));
    expect(clipboard, hasLength(5));
  });

  testWidgets(
    'search, leaf, subtree and raw copies use only the masked preview',
    (tester) async {
      await open(
        tester,
        response: '{"user":{"password":"must-stay-private","id":23}}',
      );
      await search(tester, 'must-stay-private');
      expect(find.text('No matches'), findsOneWidget);
      await search(tester, 'redacted');
      expect(find.text('1/1'), findsOneWidget);
      await tap(tester, row('password: "[redacted]"'));
      await tester.longPress(row('user: {2}'));
      await tester.pumpAndSettle();
      await tap(tester, find.text('Copy value'));
      await tap(tester, find.text('Copy Raw'));
      expect(clipboard.first, '[redacted]');
      expect(jsonDecode(clipboard[1]), {'password': '[redacted]', 'id': 23});
      expect(
        clipboard.last,
        controller.networkCollector.reversedEntries.first.responseBody,
      );
      expect(clipboard.join(), isNot(contains('must-stay-private')));
    },
  );

  testWidgets('plain text and absent bodies keep the old preview controls', (
    tester,
  ) async {
    await open(tester, response: 'service unavailable');
    expect(find.byType(TextField), findsNothing);
    expect(find.text('service unavailable'), findsOneWidget);
    await tap(tester, find.text('Copy Raw'));
    expect(clipboard, ['service unavailable']);
    await tap(tester, find.text('Request'));
    expect(find.text('No request body'), findsOneWidget);
    expect(find.text('Copy Raw'), findsNothing);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('an unencodable subtree leaves path and raw copying available', (
    tester,
  ) async {
    const raw = '{"data":{"amount":1e999}}';
    await open(tester, response: raw);
    await tester.longPress(row('data: {1}'));
    await tester.pumpAndSettle();
    expect(find.text('Copy value'), findsNothing);
    expect(
      find.text('Cannot copy this value as JSON. Use Copy Raw.'),
      findsOneWidget,
    );
    expect(clipboard, isEmpty);
    await tap(tester, find.text('Copy path'));
    await tap(tester, find.text('Copy Raw'));
    expect(clipboard, ['data', raw]);
  });

  testWidgets(
    'right-click opens a menu that closes when its request disappears',
    (tester) async {
      await open(tester, response: '{"ready":true}');
      await tester.tap(
        row('ready: true'),
        buttons: kSecondaryMouseButton,
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(find.text('Copy key'), findsOneWidget);
      controller.networkCollector.clear();
      await tester.pumpAndSettle();
      expect(find.text('Copy key'), findsNothing);
      expect(find.text('No HTTP traffic yet'), findsOneWidget);
      expect(clipboard, isEmpty);
    },
  );

  testWidgets(
    'short responses keep the search field and match visible in a half sheet',
    (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await open(
        tester,
        size: const Size(320, 568),
        expandDock: false,
        response: '{"id":1,"ref":"ID"}',
      );
      final field = find.byType(TextField);
      await tester.ensureVisible(field);
      await tester.pumpAndSettle();
      await tester.showKeyboard(field);
      for (final query in ['i', 'id']) {
        tester.testTextInput.enterText(query);
        await tester.pumpAndSettle();
        expect(tester.testTextInput.isVisible, isTrue);
        expect(field.hitTestable(), findsOneWidget);
        expect(row('id: 1').hitTestable(), findsOneWidget);
      }
      await tap(tester, find.bySemanticsLabel('Next match'));
      expect(find.text('2/2'), findsOneWidget);
      expect(row('ref: "ID"').hitTestable(), findsOneWidget);
      await clearSearch(tester);
      expect(field.hitTestable(), findsOneWidget);
      expect(
        find.bySemanticsLabel('Collapse all').hitTestable(),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'narrow search controls and highlighted rows fit above the keyboard',
    (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(tester.view.resetViewInsets);
      await open(
        tester,
        size: const Size(320, 568),
        response: jsonEncode(['first', ...List.filled(30, 'filler'), 'final']),
      );
      final field = find.byType(TextField);
      await tester.ensureVisible(field);
      await tester.pumpAndSettle();
      await tester.showKeyboard(field);
      tester.view.viewInsets = const FakeViewPadding(bottom: 250);
      await tester.pumpAndSettle();
      await search(tester, 'fi');
      await tap(tester, find.bySemanticsLabel('Previous match'));
      expect(find.text('32/32'), findsOneWidget);
      expect(row('[31]: "final"').hitTestable(), findsOneWidget);
      expect(
        tester.getBottomLeft(row('[31]: "final"')).dy,
        lessThanOrEqualTo(318),
      );
      expect(tester.testTextInput.isVisible, isTrue);
      expect(field.hitTestable(), findsOneWidget);
    },
  );

  testWidgets(
    'JSON controls track the dock language without changing the preview',
    (tester) async {
      await open(
        tester,
        size: const Size(320, 640),
        response: '{"ready":true}',
      );
      await search(tester, 'true');
      for (final locale in DebugKit.supportedLocales) {
        controller.setLocale(locale);
        await tester.pumpAndSettle();
        final strings = lookupDockLocalizations(locale);
        expect(find.bySemanticsLabel(strings.nextJsonMatch), findsOneWidget);
        expect(find.text('1/1'), findsOneWidget);
        await tester.longPress(row('ready: true'));
        await tester.pumpAndSettle();
        expect(find.text(strings.copyJsonPath), findsOneWidget);
        await tap(tester, find.text(strings.cancel));
        await search(tester, 'missing');
        expect(find.text(strings.noJsonMatches), findsOneWidget);
        await search(tester, 'true');
      }
    },
  );

  testWidgets(
    'navigation reveals a distant row and multiple hits in a long value',
    (tester) async {
      final long = 'needle${'x' * 180}needle';
      await open(
        tester,
        response: jsonEncode(['needle', ...List.filled(450, 'padding'), long]),
      );
      final distant = row('[451]: "$long"');
      expect(distant, findsNothing);
      await search(tester, 'needle');
      expect(find.text('1/3'), findsOneWidget);
      expect(row('[0]: "needle"').hitTestable(), findsOneWidget);
      await tap(tester, find.bySemanticsLabel('Previous match'));
      expect(find.text('3/3'), findsOneWidget);
      void expectHitVisible(int start) {
        final text = tester.renderObject<RenderParagraph>(distant);
        final box = text
            .getBoxesForSelection(
              TextSelection(baseOffset: start, extentOffset: start + 6),
            )
            .first
            .toRect();
        final rect = box.shift(text.localToGlobal(Offset.zero));
        expect(rect.left, greaterThanOrEqualTo(0));
        expect(rect.right, lessThanOrEqualTo(440));
        expect(
          rect.top,
          greaterThan(tester.getBottomLeft(find.byType(TextField)).dy),
        );
        expect(rect.bottom, lessThanOrEqualTo(956));
      }

      expectHitVisible('[451]: "$long"'.lastIndexOf('needle'));
      await tap(tester, find.bySemanticsLabel('Previous match'));
      expectHitVisible('[451]: "$long"'.indexOf('needle'));
      await tap(tester, find.bySemanticsLabel('Previous match'));
      expect(row('[0]: "needle"').hitTestable(), findsOneWidget);
      await tap(tester, find.text('Request'));
      expect(find.text('No request body').hitTestable(), findsOneWidget);
    },
  );

  testWidgets('dense highlights stay bounded and preserve the whole value', (
    tester,
  ) async {
    final value = 'ab' * 2500;
    await open(tester, response: jsonEncode({'notes': value}));
    await search(tester, 'a');
    final target = row('notes: "$value"');
    void checkHighlight(int index) {
      final text = tester.widget<RichText>(target).text as TextSpan;
      expect(text.children!.length, lessThan(300));
      final box = tester.renderObject<RenderParagraph>(target);
      final rect = box
          .getBoxesForSelection(
            TextSelection(baseOffset: index, extentOffset: index + 1),
          )
          .single
          .toRect()
          .shift(box.localToGlobal(Offset.zero));
      expect(rect.left, greaterThanOrEqualTo(0));
      expect(rect.right, lessThanOrEqualTo(440));
      final span = text.getSpanForPosition(TextPosition(offset: index))!;
      expect(span.style!.backgroundColor, isNotNull);
    }

    expect(find.text('1/2500'), findsOneWidget);
    checkHighlight('notes: "'.length);
    await tap(tester, find.bySemanticsLabel('Previous match'));
    expect(find.text('2500/2500'), findsOneWidget);
    checkHighlight('notes: "'.length + value.length - 2);
    await tester.tapAt(Offset(200, tester.getCenter(target).dy));
    await tester.pumpAndSettle();
    expect(clipboard, [value]);
  });
}
