import 'package:bloc/bloc.dart';
import 'package:flutter_debug_dock/flutter_debug_dock.dart';
import 'package:flutter_debug_dock_example/main.dart';
import 'package:flutter_debug_dock_example/state_playground.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'one offline checkout connects real Bloc, Cubit and Riverpod changes to the shared dock',
    (tester) async {
      final original = Bloc.observer;
      final controller = DebugKitController(
        stateCollector: StateCollector(snapshot: demoSnapshot),
      );
      addTearDown(controller.dispose);
      addTearDown(() => Bloc.observer = original);
      await tester.pumpWidget(DebugKitPlaygroundApp(controller: controller));
      await tester.pumpAndSettle();

      Future<void> tap(String id) async {
        final target = find.byKey(Key(id));
        await tester.scrollUntilVisible(
          target,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      await tap('demo_cart');
      await tap('demo_coupon');
      controller.setLocale(const Locale('zh'));
      await tester.pumpAndSettle();
      await tap('demo_checkout');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      final entries = controller.stateCollector.entries;
      final changes = entries.where((e) => e.activity == StateActivity.changed);
      expect(changes.map((e) => e.source), [
        StateSource.riverpod,
        StateSource.cubit,
        StateSource.bloc,
        StateSource.bloc,
      ]);
      final cart = changes.first;
      expect(cart.after!.fields!['items'], 2);
      final shipping = StateFieldDiff.compare(
        cart.before!.fields!,
        cart.after!.fields!,
      ).singleWhere((field) => field.path == 'shipping.feeCents');
      expect([shipping.before, shipping.after], [499, 0]);
      expect(changes.last.before!.fields!['status'], 'submitting');
      expect(changes.last.eventType, 'PlaceOrder');
      expect(changes.last.after!.fields, {
        'status': 'failed',
        'items': 2,
        'coupon': true,
        'errorCode': 'PAYMENT_GATEWAY_TIMEOUT',
      });
      expect(entries.last.errorType, 'DioException');
      expect(controller.networkCollector.entries.last.statusCode, 500);
      await tap('demo_state_open');
      expect(controller.activeSheetTool, isA<StateInspectorTool>());
      expect(find.text('状态检查器'), findsWidgets);
      await tester.tap(find.byKey(ValueKey('state_entry_${changes.last.id}')));
      await tester.pumpAndSettle();
      expect(find.textContaining('字段变化'), findsWidgets);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      expect(Bloc.observer, same(original));
      expect(controller.stateCollector.isActive, isFalse);
    },
  );

  testWidgets(
    'the default playground owns its controller and unregisters observers on exit',
    (tester) async {
      final original = Bloc.observer;
      await tester.pumpWidget(const DebugKitPlaygroundApp());
      await tester.pumpAndSettle();
      expect(Bloc.observer, isNot(same(original)));
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      expect(Bloc.observer, same(original));
      expect(tester.takeException(), isNull);
    },
  );
}
