import 'package:flutter_debug_dock/flutter_debug_dock.dart';
import 'package:flutter_debug_dock_riverpod/flutter_debug_dock_riverpod.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final controller = DebugKitController(
    stateCollector: StateCollector(
      snapshot: (state) => state is Cart ? {'items': state.items} : null,
    ),
  );
  runApp(
    DebugKit(
      controller: controller,
      child: ProviderScope(
        observers: [
          DebugKitRiverpodObserver(collector: controller.stateCollector),
        ],
        child: MaterialApp(home: CartPage(controller: controller)),
      ),
    ),
  );
}

class Cart {
  const Cart(this.items);
  final int items;
}

class CartNotifier extends Notifier<Cart> {
  @override
  Cart build() => const Cart(0);
  void addItem() => state = Cart(state.items + 1);
}

final cartProvider = NotifierProvider<CartNotifier, Cart>(
  CartNotifier.new,
  name: 'cartProvider',
);

class CartPage extends ConsumerWidget {
  const CartPage({super.key, required this.controller});
  final DebugKitController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    return Scaffold(
      body: Center(
        child: FilledButton(
          onPressed: () {
            ref.read(cartProvider.notifier).addItem();
            controller.selectTool(const StateInspectorTool());
          },
          child: Text('Add item (${cart.items}) and inspect'),
        ),
      ),
    );
  }
}
