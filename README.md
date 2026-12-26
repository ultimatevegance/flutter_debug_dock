# Debug Dock

**English** · [简体中文](README.zh-CN.md) · [Website][website] · [pub.dev][core] ·
[Dio][dio] · [Bloc & Cubit][bloc] · [Riverpod][riverpod] · [Offline demo](example)

**Inspect a Flutter app without leaving the screen you’re testing.**

Checkout fails with “Something went wrong.” Tap the floating bar, open
**Network**, and select the failed request. Read the server’s JSON response,
check the timing, or copy a filtered cURL command. Close the dock and pick up
where you left off.

| Open the dock | Find a failed request | Inspect a widget |
| :---: | :---: | :---: |
| ![Tool list][dock] | ![Request timings][network] | ![Bounds][inspector] |

## What can you check?

- **HTTP requests.** Filter by status, inspect headers and search JSON keys
  or values in request and response bodies. Long-press a field to copy its path.
  With the Dio adapter, you can replay eligible requests on the same client.
- **State changes.** Trace an event to the state it produced. Compare selected
  fields in Bloc, Cubit and Riverpod, including nested values.
- **Logs and errors.** A badge flags new errors. Search the console by level,
  tag, or keyword, then expand an exception to read its stack trace.
- **Layout and color.** Tap a widget to see its bounds, pin a reference to
  measure spacing, sample a pixel, or use a grid to check alignment.
- **Slow frames.** Compare UI and raster times, pause the graph, and check
  memory usage while the problem is still on screen.
- **Test setup.** Trace platform channel calls. Connect your own environments,
  storage adapters, and quick actions to reproduce a bug with test data.

## Try the offline demo

Run the [playground](example) on a device or simulator. It uses local sample
responses, so you can explore failed requests without a server or API key.

```sh
git clone https://github.com/ultimatevegance/flutter_debug_dock.git
cd flutter_debug_dock
flutter pub get
cd example
flutter run
```

1. Tap **POST 500 Error** to simulate a failed checkout.
1. Tap **Open Dock** → **Network** and select `/api/v1/checkout`.
1. Open **Response** and search for `timeout`. Tap the highlighted value to
   copy `PAYMENT_GATEWAY_TIMEOUT`. The next field, `retryable: true`, tells
   you the checkout can be retried.

Tap the globe in the app bar to try another language. The demo updates both
the page and the dock while keeping your requests and logs.

## Follow a checkout through State Inspector

Which part of checkout changed when the server timed out? In the demo,
scroll to **State changes**, tap **Riverpod · Add item**, **Cubit · Toggle
coupon** and **Bloc · Checkout**. Open **State Inspector**.

| See the full timeline | Inspect the cart | Isolate the failure |
| :---: | :---: | :---: |
| ![Bloc, Cubit and Riverpod entries][timeline] | ![Cart subtotal and delivery fee][cart] | ![Changed checkout fields][checkout] |

- Select `cartProvider`. Adding the second item took the subtotal past the
  free shipping threshold, so `shipping.feeCents` dropped from 499 to 0.
- Select the `PlaceOrder` change from `submitting` to `failed`. Turn on
  **Changes only**. The item count and coupon stayed the same. The status
  and `errorCode` explain the failure.

## Add Debug Dock to your app

```sh
flutter pub add flutter_debug_dock
```

Wrap the widget you already pass to `runApp`. Keep your existing navigation
and theme inside `MyApp`.

```dart
import 'package:flutter/widgets.dart';
import 'package:flutter_debug_dock/flutter_debug_dock.dart';

void main() => runApp(const DebugKit(child: MyApp()));
```

Run a debug build and tap the floating bar. The dock captures `debugPrint`,
Flutter errors, and traffic from new `dart:io` HTTP clients while enabled.
Add a tag to make an event easy to find in **Console**.

```dart
DebugKit.log('Order submitted', tag: 'Checkout');
```

### Inspect app state

Install the adapter for the state manager you use. Both can share one dock.
The core package has no dependency on either framework.

| Integration | Package | Setup |
| --- | --- | --- |
| Bloc and Cubit | [`flutter_debug_dock_bloc`][bloc] | [Install the observer](packages/flutter_debug_dock_bloc/README.md) once before creating Blocs. |
| Riverpod 3 | [`flutter_debug_dock_riverpod`][riverpod] | [Add the observer](packages/flutter_debug_dock_riverpod/README.md) to your root `ProviderScope`. |

The read-only timeline keeps the latest 200 entries in memory by default.
Search for an event, isolate an instance, filter errors or pause recording.
Copy a single record as JSON when you need to share it.

Default capture includes names and types only for state data. To compare
values, select safe fields and pass the same collector to your observer
and controller. See [the demo selector](example/lib/state_playground.dart)
and [observer setup](example/lib/main.dart).

```dart
final controller = DebugKitController(
  stateCollector: StateCollector(
    snapshot: (value) => value is Cart ? {'items': value.items} : null,
  ),
);
```

### Choose a language

The dock starts in **English**. Tap the [globe in the tool list][languages]
to switch to Simplified Chinese, Traditional Chinese, Japanese, French,
German, Spanish, Korean, or Portuguese. You can search for tools in English
or in the selected language.

Changing the dock language leaves your app’s locale, logs, request data,
and custom labels intact. Your app needs no extra localization delegates.

```dart
// Start the dock in Japanese.
void main() => runApp(const DebugKit(locale: Locale('ja'), child: MyApp()));

// Switch to French at runtime.
void switchToFrench() => DebugKit.I.setLocale(const Locale('fr'));
```

If you pass your own controller to `DebugKit`, call `setLocale` on it.
To remember a selection across sessions, save it in your app and pass it
as `locale` at startup.

`zh` selects Simplified Chinese. `zh-TW`, `zh-HK`, and `zh-MO` select
Traditional Chinese. An explicit script such as
`Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant')` takes precedence.
Unsupported languages fall back to English.

### Capture Dio requests

```sh
flutter pub add dio flutter_debug_dock flutter_debug_dock_dio
```

Add the interceptor to the Dio client your app uses. Turn off global HTTP
capture to avoid recording each request twice.

```dart
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_debug_dock/flutter_debug_dock.dart';
import 'package:flutter_debug_dock_dio/flutter_debug_dock_dio.dart';

final dio = Dio();

void main() {
  if (kDebugMode) {
    dio.interceptors.add(DebugKitDioInterceptor(dio: dio));
  }
  runApp(const DebugKit(enableHttpOverrides: false, child: MyApp()));
}
```

For inspection only, use `DebugKitDioInterceptor()`. Pass `dio: dio` to
[replay eligible requests](packages/flutter_debug_dock_dio/README.md).

## Compatibility and privacy

Debug Dock requires Flutter 3.47+ and Dart 3.13+. It runs on Android, iOS,
macOS, Windows, and Linux. It uses `dart:io`, so it doesn’t support Flutter
web. For the tool icons, set `uses-material-design: true` under `flutter`
in your app’s `pubspec.yaml`.

`DebugKit` runs only in debug mode by default. It keeps history in memory
and masks common credentials, cookies, and sensitive fields in network
previews. Review logs, files, screenshots, and custom fields before sharing.
Replay sends a real request, and storage edits change app data. Use a test
account and endpoint.

[Full example](example/lib/main.dart) · [Contributing](CONTRIBUTING.md) ·
[MIT license](LICENSE)

[website]: https://ultimatevegance.github.io/flutter_debug_dock/
[core]: https://pub.dev/packages/flutter_debug_dock
[dio]: https://pub.dev/packages/flutter_debug_dock_dio
[bloc]: https://pub.dev/packages/flutter_debug_dock_bloc
[riverpod]: https://pub.dev/packages/flutter_debug_dock_riverpod
[timeline]: packages/flutter_debug_dock/screenshots/state.png
[cart]: packages/flutter_debug_dock_riverpod/screenshots/cart.png
[checkout]: packages/flutter_debug_dock_bloc/screenshots/checkout.png
[dock]: packages/flutter_debug_dock/screenshots/dock.png
[network]: packages/flutter_debug_dock/screenshots/network.png
[inspector]: packages/flutter_debug_dock/screenshots/inspector.png
[languages]: packages/flutter_debug_dock/screenshots/languages.png
