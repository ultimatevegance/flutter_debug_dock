# Debug Dock for Bloc and Cubit

**See which event changed the screen and what changed with it.**

Open **State Inspector** after a failed checkout. Find `PlaceOrder`, follow
`CheckoutBloc` from `submitting` to `failed`, then turn on **Changes only** to
see the status and error code together. A Cubit appears in the same timeline
with its own instance number.

<img src="https://raw.githubusercontent.com/ultimatevegance/flutter_debug_dock/main/packages/flutter_debug_dock_bloc/screenshots/checkout.png" width="300" alt="Two fields changed after PlaceOrder. The order failed with PAYMENT_GATEWAY_TIMEOUT.">

[Website](https://ultimatevegance.github.io/flutter_debug_dock/) · [Debug Dock](https://pub.dev/packages/flutter_debug_dock) · [Cubit example](https://github.com/ultimatevegance/flutter_debug_dock/blob/main/packages/flutter_debug_dock_bloc/example/main.dart) · [Try the offline checkout](https://github.com/ultimatevegance/flutter_debug_dock/tree/main/example)

## Connect your existing app

```sh
flutter pub add bloc flutter_debug_dock flutter_debug_dock_bloc
```

Install the observer once, after setting up any existing `Bloc.observer` and
before constructing your Blocs or Cubits. This also covers instances created
by `flutter_bloc`.

```dart
import 'package:flutter/widgets.dart';
import 'package:flutter_debug_dock/flutter_debug_dock.dart';
import 'package:flutter_debug_dock_bloc/flutter_debug_dock_bloc.dart';

void main() {
  DebugKitBlocObserver.install();
  runApp(const DebugKit(child: MyApp()));
}
```

`install()` preserves the previous observer using `MultiBlocObserver`.
The returned callback disconnects the dock from existing instances and
restores the previous observer if the dock still owns the registration.
If you manage your own `MultiBlocObserver`, add `DebugKitBlocObserver()` to
its list once and skip `install()`.

Capture starts when `DebugKit` mounts. Open **State Inspector** and filter
by **Bloc**, **Cubit** or **Errors**. An event can lead to zero or more
changes. The observer records each emission once and uses the transition
to identify the triggering event. A Cubit emits changes directly.

## Compare selected fields

By default the dock records metadata such as instance names, timestamps,
event types, state types and error types. To see values, use a selector
with your own state class and pass the same collector to the observer.

```dart
void main() {
  final controller = DebugKitController(
    stateCollector: StateCollector(
      snapshot: (state) => state is CheckoutState
          ? {'status': state.status.name, 'items': state.itemCount}
          : null,
    ),
  );
  DebugKitBlocObserver.install(collector: controller.stateCollector);
  runApp(DebugKit(controller: controller, child: const MyApp()));
}
```

Return small JSON-compatible maps. Select only fields safe to display and
copy. Common credential keys are masked, and exceptions are recorded by
type. Review records before sharing. The default history holds 200 entries
in memory and clears when the collector stops.

Requires Debug Dock 0.2.x, Bloc 9.2+ within 9.x, Flutter 3.47+ and Dart 3.13+.
The observer and the dock default to debug builds.
