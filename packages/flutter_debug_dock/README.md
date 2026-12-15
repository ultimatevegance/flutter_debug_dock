# Debug Dock for Flutter

**Inspect a running Flutter app without leaving the screen you’re testing.**

A checkout button shows “Something went wrong.” Tap the floating bar, open **Network** and pick the last request. You can read the server’s JSON response, check how long it took and copy a filtered cURL command. Close the dock and continue from the same screen.

[中文介绍](https://github.com/ultimatevegance/flutter_debug_dock#readme) · [Try the offline demo](https://github.com/ultimatevegance/flutter_debug_dock/tree/main/example) · [Dio integration](https://pub.dev/packages/flutter_debug_dock_dio)

| Open the dock | Find a failed request | Inspect a widget |
| :--: | :--: | :--: |
| ![Debug Dock floating over a Flutter app](screenshots/dock.png) | ![HTTP requests and timings](screenshots/network.png) | ![Selected widget and its bounds](screenshots/inspector.png) |

## What can I check?

- **Network and console** — Filter requests by status, explore JSON, search tagged logs and expand exception stacks. Badges on the floating bar flag new errors.
- **Layout and color** — Tap a widget to inspect its bounds. Pin a reference to measure gaps, sample a pixel or overlay a grid to check alignment.
- **Slow frames** — Compare UI and raster timings, pause the graph and check the process memory footprint.
- **Device and app state** — Adjust text size, slow down animations and trace platform channel calls. Connect your own storage adapters, environment presets and quick actions.

## Add the dock

```sh
flutter pub add flutter_debug_dock
```

Wrap the app you already pass to `runApp`. Your existing navigation and theme stay inside `MyApp`.

```dart
import 'package:flutter/widgets.dart';
import 'package:flutter_debug_dock/flutter_debug_dock.dart';

void main() => runApp(const DebugKit(child: MyApp()));
```

Run a debug build and tap the floating bar. The dock captures `debugPrint` and Flutter errors while enabled. To make an event easier to find in **Console**, add a tag.

```dart
DebugKit.log('Order submitted', tag: 'Checkout');
```

## Choose how to capture traffic

By default, Debug Dock observes new `dart:io` HTTP clients created while the dock is enabled. It cannot see clients that were already open or requests made in native code.

For Dio, add [flutter_debug_dock_dio](https://pub.dev/packages/flutter_debug_dock_dio) to the client your app uses. Set `enableHttpOverrides: false` on `DebugKit` to avoid collecting the same request twice.

## Make it yours

Pass `environments` and `onEnvironmentChanged` to switch your API client, `storageAdapters` to inspect a key-value store, or `quickActions` to expose common test steps. For platform calls, use `ChannelCollector.traceInvoke` or initialize `DebugKitWidgetsBinding` before creating another binding. See the [full playground](https://github.com/ultimatevegance/flutter_debug_dock/blob/main/example/lib/main.dart) for working examples.

## Compatibility and privacy

Flutter 3.47+ and Dart 3.13+ are required. This package uses `dart:io` on Android, iOS, macOS, Windows and Linux. Web builds are unsupported. For the dock icons, keep `uses-material-design: true` in your app’s `flutter` section.

`DebugKit` defaults to `kDebugMode`. Keep it disabled in production. History lives in memory. Network previews mask common credential headers, cookies, URL credentials and sensitive query, form and JSON fields. Extend the names with `NetworkRedactor(extraKeys: {'X-Internal-Key'})` on your `NetworkCollector`. Logs, screenshots, files and arbitrary payloads may contain private data. Review them before sharing. Replay sends a real request, and storage edits can change app data.
