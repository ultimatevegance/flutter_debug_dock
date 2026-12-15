import 'package:flutter/gestures.dart' show kDoubleTapTimeout;
import 'package:flutter_debug_dock/flutter_debug_dock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late DebugKitController controller;

  setUp(() => controller = DebugKitController());
  tearDown(() => controller.dispose());

  Future<void> open(WidgetTester tester, DebugTool tool) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(440, 956);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    controller.selectTool(tool);
    await tester.pumpWidget(
      DebugKit(
        controller: controller,
        enableHttpOverrides: false,
        child: const MaterialApp(home: SizedBox()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Expand Debug Dock'));
    await tester.pump(kDoubleTapTimeout);
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    final target = find.text(text);
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  testWidgets('cancel and confirm apply only to the displayed storage action', (
    tester,
  ) async {
    final adapter = MapStorageAdapter(
      initialData: {'region': 'west', 'mode': 'test'},
    );
    controller.configureStorageAdapters([adapter]);
    await open(tester, const StorageTool());
    await tap(tester, 'Clear All');
    expect(await adapter.readAll(), hasLength(2));
    await tap(tester, 'Cancel');
    expect(await adapter.readAll(), hasLength(2));
    await tester.tap(find.bySemanticsLabel('Delete key').first);
    await tester.pumpAndSettle();
    await tap(tester, 'Delete');
    expect(await adapter.readAll(), {'region': 'west'});
    await tap(tester, 'Clear All');
    await tap(tester, 'Delete all');
    expect(await adapter.readAll(), isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a failed rename preserves the source value', (tester) async {
    final data = {'region': 'west'};
    final adapter = CallbackStorageAdapter(
      name: 'Test',
      onReadAll: () => data,
      onWrite: (key, value) async => throw StateError('Rejected by adapter'),
      onDelete: (key) => data.remove(key),
      onClear: data.clear,
    );
    controller.configureStorageAdapters([adapter]);
    await open(tester, const StorageTool());
    await tap(tester, 'region');
    final input = find.byType(TextField).at(1);
    await tester.enterText(input, 'new-key');
    await tester.pumpAndSettle();
    await tap(tester, 'Save');
    expect(find.textContaining('Rejected by adapter'), findsOneWidget);
    expect(data, {'region': 'west'});
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('replay requires a second deliberate action', (tester) async {
    var sent = 0;
    final collector = controller.networkCollector;
    final id = collector.recordPending(
      method: 'POST',
      uri: Uri.parse('https://example.com/orders'),
      replayCallback: () async {
        sent++;
      },
    );
    collector.recordComplete(id, statusCode: 201);
    await open(tester, const NetworkTool());
    await tap(tester, '/orders');
    await tap(tester, 'Replay');
    expect(sent, 0);
    await tap(tester, 'Cancel');
    expect(sent, 0);
    await tap(tester, 'Replay');
    await tap(tester, 'Send again');
    expect(sent, 1);
    await tester.pumpWidget(const SizedBox());
  });
}
