# Debug Dock

**English** · [简体中文](README.zh-CN.md) · [pub.dev][core] ·
[Dio adapter][dio] · [Offline demo](example)

**Inspect a Flutter app without leaving the screen you’re testing.**

Checkout fails with “Something went wrong.” Tap the floating bar, open
**Network**, and select the failed request. Read the server’s JSON response,
check the timing, or copy a filtered cURL command. Close the dock and pick up
where you left off.

| Open the dock | Find a failed request | Inspect a widget |
| :---: | :---: | :---: |
| ![Tool list][dock] | ![Request timings][network] | ![Bounds][inspector] |

## What can you check?

- **HTTP requests.** Filter by status and inspect headers and JSON bodies.
  With the Dio adapter, you can replay eligible requests on the same client.
- **Logs and errors.** A badge flags new errors. Search the console by level,
  tag, or keyword, then expand an exception to read its stack trace.
- **Layout and color.** Tap a widget to see its bounds, pin a reference to
  measure spacing, sample a pixel, or use a grid to check alignment.
- **Slow frames.** Compare UI and raster times, pause the graph, and check
  memory usage while the problem is still on screen.
- **App state.** Trace platform channel calls. Connect your own environments,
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
1. Open **Response** to find `PAYMENT_GATEWAY_TIMEOUT` and `retryable: true`.

Tap the globe in the app bar to try another language. The demo updates both
the page and the dock while keeping your requests and logs.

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

[core]: https://pub.dev/packages/flutter_debug_dock
[dio]: https://pub.dev/packages/flutter_debug_dock_dio
[dock]: packages/flutter_debug_dock/screenshots/dock.png
[network]: packages/flutter_debug_dock/screenshots/network.png
[inspector]: packages/flutter_debug_dock/screenshots/inspector.png
[languages]: packages/flutter_debug_dock/screenshots/languages.png
