# Debug Dock Lab

Explore Debug Dock with an offline Flutter app. Its Dio adapter returns sample data for every environment, so no server or API key is needed.

Run these commands from the repository root with a simulator or device connected.

```sh
flutter pub get
cd example
flutter run
```

## Try the language picker

Start in English, send a sample request and tap the globe in the app bar or the dock. Change to **简体中文**, **日本語** or **Français** and inspect the same request. Your selected environment, edited preferences and collected data stay in place.

The playground listens to `DebugKitController.locale` and mirrors it in its own `MaterialApp`. Other apps can use the dock in any supported language without changing the app language.

## Trace a failed checkout

Scroll to **State changes**. This example runs real state managers against
the same offline Dio adapter used by **Network**.

1. Tap **Riverpod · Add item**. The second item qualifies the cart for free shipping.
2. Tap **Cubit · Toggle coupon**, then **Bloc · Checkout**. The local endpoint returns HTTP 500.
3. Open **State Inspector**. Tap the `cartProvider` update to see `shipping.feeCents` drop to zero.
4. Return to the timeline. Select `CheckoutBloc` for `submitting → failed` and turn on **Changes only**. The changed fields are `status` and `errorCode`.
5. Open **Network** and select `/api/v1/checkout` to read the response. Both panels show `PAYMENT_GATEWAY_TIMEOUT`.

[main.dart](lib/main.dart) connects the observers and Dio to one controller.
[state_playground.dart](lib/state_playground.dart) contains the cart provider,
coupon Cubit, checkout Bloc and the selector that opts in to displaying
specific fields. The adapters also work independently. See the smaller
[Bloc and Cubit](../packages/flutter_debug_dock_bloc/example/main.dart) and
[Riverpod](../packages/flutter_debug_dock_riverpod/example/main.dart) examples.

## More things to try

1. Tap **GET 200 JSON**, **Slow 320ms** and **POST 500 Error**. Open **Open Dock → Network** to compare the requests. Select `/api/v1/profile` → **Response** and search for `network`. Long-press the matching array element and choose **Copy path** to copy `permissions[1]`.
2. Tap **Emit Console Logs**, then open **Console**. Filter by severity and expand the stack trace.
3. Open **Widget Inspector**, tap a color swatch and pin a reference to measure a gap. Try **Color Loupe** on the same swatch.

The playground explicitly enables the overlay. Use the default debug-only settings in your own apps.
