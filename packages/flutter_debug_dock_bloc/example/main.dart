import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:flutter_debug_dock/flutter_debug_dock.dart';
import 'package:flutter_debug_dock_bloc/flutter_debug_dock_bloc.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final controller = DebugKitController(
    stateCollector: StateCollector(
      snapshot: (state) => state is Cart ? {'items': state.items} : null,
    ),
  );
  // Install once, before creating your Blocs and Cubits.
  DebugKitBlocObserver.install(collector: controller.stateCollector);
  runApp(
    DebugKit(
      controller: controller,
      child: MaterialApp(home: CartPage(controller: controller)),
    ),
  );
}

class Cart {
  const Cart(this.items);
  final int items;
}

class CartCubit extends Cubit<Cart> {
  CartCubit() : super(const Cart(0));
  void addItem() => emit(Cart(state.items + 1));
}

class CartPage extends StatefulWidget {
  const CartPage({super.key, required this.controller});
  final DebugKitController controller;

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final cart = CartCubit();

  @override
  void dispose() {
    unawaited(cart.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: StreamBuilder<Cart>(
          stream: cart.stream,
          initialData: cart.state,
          builder: (context, snapshot) => FilledButton(
            onPressed: () {
              cart.addItem();
              widget.controller.selectTool(const StateInspectorTool());
            },
            child: Text('Add item (${snapshot.requireData.items}) and inspect'),
          ),
        ),
      ),
    );
  }
}
