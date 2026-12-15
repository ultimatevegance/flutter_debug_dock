import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:flutter_debug_dock/flutter_debug_dock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n/generated/demo_localizations.dart';

/// The sample opts in to specific fields. Real apps can choose their own.
Map<String, Object?>? demoSnapshot(Object? value) => switch (value) {
  Cart(:final items, :final subtotalCents, :final shippingCents) => {
    'items': items,
    'subtotalCents': subtotalCents,
    'shipping': {'feeCents': shippingCents, 'freeAtCents': Cart.freeAtCents},
  },
  Coupon(:final applied) => {'applied': applied},
  Checkout(:final status, :final order, :final errorCode) => {
    'status': status,
    'items': order.items,
    'coupon': order.coupon,
    'errorCode': errorCode,
  },
  _ => null,
};

class Cart {
  const Cart(this.items);
  static const freeAtCents = 5000;
  final int items;
  int get subtotalCents => items * 2995;
  int get shippingCents => subtotalCents >= freeAtCents ? 0 : 499;
}

class CartNotifier extends Notifier<Cart> {
  @override
  Cart build() => const Cart(1);

  void add() => state = Cart(state.items + 1);
}

final cartProvider = NotifierProvider<CartNotifier, Cart>(
  CartNotifier.new,
  name: 'cartProvider',
);

class Coupon {
  const Coupon(this.applied);
  final bool applied;
}

class CouponCubit extends Cubit<Coupon> {
  CouponCubit() : super(const Coupon(false));
  void toggle() => emit(Coupon(!state.applied));
}

class PlaceOrder {
  const PlaceOrder(this.items, this.coupon);
  final int items;
  final bool coupon;
}

class Checkout {
  const Checkout(this.status, this.order, {this.errorCode});
  final String status;
  final PlaceOrder order;
  final String? errorCode;
}

class CheckoutBloc extends Bloc<PlaceOrder, Checkout> {
  CheckoutBloc(this._dio)
    : super(const Checkout('idle', PlaceOrder(1, false))) {
    on<PlaceOrder>(_submit);
  }

  final Dio _dio;

  Future<void> _submit(PlaceOrder order, Emitter<Checkout> emit) async {
    emit(Checkout('submitting', order));
    try {
      // Uses the same offline Dio adapter as the playground's Network section.
      await _dio.post<Object?>(
        '/api/v1/checkout',
        data: {'items': order.items, 'coupon': order.coupon},
      );
      if (!isClosed && !emit.isDone) emit(Checkout('complete', order));
    } on DioException catch (error) {
      if (isClosed || emit.isDone) return;
      final data = error.response?.data;
      final code = data is Map<String, dynamic>
          ? data['error'] as String?
          : null;
      emit(Checkout('failed', order, errorCode: code));
      addError(error, error.stackTrace);
    }
  }
}

/// Runs real framework transitions with the local checkout endpoint.
class StatePlayground extends ConsumerStatefulWidget {
  const StatePlayground({
    super.key,
    required this.dio,
    required this.controller,
  });
  final Dio dio;
  final DebugKitController controller;

  @override
  ConsumerState<StatePlayground> createState() => _StatePlaygroundState();
}

class _StatePlaygroundState extends ConsumerState<StatePlayground>
    with AutomaticKeepAliveClientMixin {
  final _coupon = CouponCubit();
  late final _checkout = CheckoutBloc(widget.dio);

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    unawaited(_coupon.close());
    unawaited(_checkout.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final s = DemoLocalizations.of(context)!;
    final cart = ref.watch(cartProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.tonalIcon(
          key: const Key('demo_cart'),
          icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
          onPressed: () => ref.read(cartProvider.notifier).add(),
          label: Text('Riverpod · ${s.stateCart} (${cart.items})'),
        ),
        StreamBuilder<Coupon>(
          stream: _coupon.stream,
          initialData: _coupon.state,
          builder: (context, snapshot) => OutlinedButton.icon(
            key: const Key('demo_coupon'),
            icon: Icon(
              snapshot.requireData.applied
                  ? Icons.check_circle_rounded
                  : Icons.local_offer_outlined,
              size: 18,
            ),
            onPressed: _coupon.toggle,
            label: Text('Cubit · ${s.stateCoupon}'),
          ),
        ),
        StreamBuilder<Checkout>(
          stream: _checkout.stream,
          initialData: _checkout.state,
          builder: (context, snapshot) {
            final status = snapshot.requireData.status;
            return OutlinedButton.icon(
              key: const Key('demo_checkout'),
              icon: Icon(
                status == 'failed'
                    ? Icons.error_outline_rounded
                    : Icons.shopping_bag_outlined,
                size: 18,
              ),
              onPressed: status == 'submitting'
                  ? null
                  : () => _checkout.add(
                      PlaceOrder(cart.items, _coupon.state.applied),
                    ),
              label: Text(
                'Bloc · ${s.stateCheckout}${status == "failed" ? " (500)" : ""}',
              ),
            );
          },
        ),
        FilledButton.icon(
          key: const Key('demo_state_open'),
          onPressed: () =>
              widget.controller.selectTool(const StateInspectorTool()),
          icon: const Icon(Icons.account_tree_rounded, size: 18),
          label: Text(s.stateOpen),
        ),
      ],
    );
  }
}
