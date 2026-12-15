# Debug Dock for Riverpod

**Follow a provider update from the action you took to the values on screen.**

Add an item to a cart and open **State Inspector**. The subtotal went up,
the delivery fee dropped to zero and the free shipping threshold stayed
the same. Tap **Changes only** to focus on the values that moved.

<img src="https://raw.githubusercontent.com/ultimatevegance/flutter_debug_dock/main/packages/flutter_debug_dock_riverpod/screenshots/cart.png" width="300" alt="Riverpod cart update with a subtotal change and a nested delivery fee dropping to zero">

[Website](https://ultimatevegance.github.io/flutter_debug_dock/) · [Debug Dock](https://pub.dev/packages/flutter_debug_dock) · [Notifier example](https://github.com/ultimatevegance/flutter_debug_dock/blob/main/packages/flutter_debug_dock_riverpod/example/main.dart) · [Try the offline cart](https://github.com/ultimatevegance/flutter_debug_dock/tree/main/example)

## Connect your root scope

```sh
flutter pub add flutter_riverpod flutter_debug_dock flutter_debug_dock_riverpod
```

Add the observer once to your existing `ProviderScope`. Keep your other
observers and overrides in place.

```dart
import 'package:flutter/widgets.dart';
import 'package:flutter_debug_dock/flutter_debug_dock.dart';
import 'package:flutter_debug_dock_riverpod/flutter_debug_dock_riverpod.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  runApp(
    DebugKit(
      child: ProviderScope(
        observers: [DebugKitRiverpodObserver()],
        child: const MyApp(),
      ),
    ),
  );
}
```

Capture starts when `DebugKit` mounts. Open **State Inspector** and filter
by **Riverpod** or **Errors**. Select a record and tap **Only this instance**
to isolate a provider within its container.

The observer also works in the `observers` list of an independent
`ProviderContainer`. It adds no subscriptions, so auto-dispose still works.
Call `detach()` to stop forwarding events from a long-lived container.

## Compare selected fields

The default view shows lifecycle events, names, types, timestamps and
instance numbers. Family arguments and exception messages are omitted.
Give your providers short, non-sensitive names to make them easy to find.

Use a custom controller to select values. For example, if your provider
exposes a `Cart`, choose a few JSON-compatible fields.

```dart
final controller = DebugKitController(
  stateCollector: StateCollector(
    snapshot: (state) => state is Cart
        ? {'items': state.items, 'subtotalCents': state.subtotalCents}
        : null,
  ),
);

void main() {
  runApp(
    DebugKit(
      controller: controller,
      child: ProviderScope(
        observers: [
          DebugKitRiverpodObserver(collector: controller.stateCollector),
        ],
        child: const MyApp(),
      ),
    ),
  );
}
```

For asynchronous providers, match the emitted `AsyncValue` in your selector.
For mutable values the dock uses its last saved copy. If the earlier value
is unavailable after a pause or eviction, the panel says so. Only updates
reported by Riverpod appear in the timeline.

The default history holds 200 records in memory. Common credential keys
are masked. Choose fields safe to display and review records before sharing.

Requires Debug Dock 0.2.x, Riverpod 3.5+ within 3.x, Flutter 3.47+ and Dart
3.13+. The observer and the dock default to debug builds.
