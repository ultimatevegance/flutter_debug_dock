# Debug Dock for Flutter

**Inspect a running Flutter app without leaving the screen you’re testing.**

A checkout button shows “Something went wrong.” Tap the floating bar, open **Network** and pick the last request. You can read the server’s JSON response, check how long it took and copy a filtered cURL command. Close the dock and continue from the same screen.

[Website](https://ultimatevegance.github.io/flutter_debug_dock/) · [中文介绍](https://github.com/ultimatevegance/flutter_debug_dock/blob/main/README.zh-CN.md) · [Try the offline demo](https://github.com/ultimatevegance/flutter_debug_dock/tree/main/example) · [Dio integration](https://pub.dev/packages/flutter_debug_dock_dio)

| Open the dock | Find a failed request | Inspect a widget |
| :--: | :--: | :--: |
| ![Debug Dock floating over a Flutter app](screenshots/dock.png) | ![HTTP requests and timings](screenshots/network.png) | ![Selected widget and its bounds](screenshots/inspector.png) |

## What can I check?

- **Network and console** — Filter requests by status, explore JSON, search tagged logs and expand exception stacks. Badges on the floating bar flag new errors.
- **State changes** — Follow Bloc transitions, Cubit updates and Riverpod provider lifecycles. Search for the event that led to an error and see which fields changed.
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

## Pick a language

The dock starts in **English**. Tap the globe in the tool list to choose English, 简体中文, 繁體中文, 日本語, Français, Deutsch, Español, 한국어 or Português. You can still find tools by their English names. Log messages, request data and labels supplied by your app keep their original text.

The dock manages its own language. Your app keeps its locale and needs no additional localization delegates.

```dart
// Start the dock in Japanese.
void main() => runApp(const DebugKit(locale: Locale('ja'), child: MyApp()));

// Switch to French while the app is running.
void switchToFrench() => DebugKit.I.setLocale(const Locale('fr'));
```

Use `setLocale` on your own controller if you passed one to `DebugKit`. Selections last for the session. To remember a preference, save it in your app and supply it as `locale` at startup. `DebugKit.supportedLocales` and `DebugKit.languageName(locale)` are available for custom pickers.

Regional variants use the matching language. Chinese defaults to Simplified Chinese. Taiwan, Hong Kong and Macao use Traditional Chinese unless an explicit script takes precedence. Unsupported languages fall back to English.

## Choose how to capture traffic

By default, Debug Dock observes new `dart:io` HTTP clients created while the dock is enabled. It cannot see clients that were already open or requests made in native code.

For Dio, add [flutter_debug_dock_dio](https://pub.dev/packages/flutter_debug_dock_dio) to the client your app uses. Set `enableHttpOverrides: false` on `DebugKit` to avoid collecting the same request twice.

## Find a JSON field

Open **Network**, select a request and choose **Request** or **Response**. In a JSON object or array, search for a key or value. The arrows move between matches, including those inside collapsed branches. Clear the search to restore the branches you had open.

Tap a value to copy it. Long-press or right-click a field to copy its key, value or path. For example, `items[0].id` identifies the first item's `id`. Array elements have an index instead of a key. **Copy Raw** copies the full filtered preview, even during a search.

## Inspect state changes

Use **State Inspector** to follow one instance through creation, changes,
errors and disposal. Search by event or type, pause the timeline and copy
one record as JSON. The latest 200 entries stay in memory by default.

<img src="https://raw.githubusercontent.com/ultimatevegance/flutter_debug_dock/main/packages/flutter_debug_dock/screenshots/state.png" width="300" alt="Checkout changes and an error alongside cart and coupon updates">

Connect one or both optional adapters. Each adapter has an example that
shows how to share the dock’s collector.

- [Bloc and Cubit](https://pub.dev/packages/flutter_debug_dock_bloc) — Call `DebugKitBlocObserver.install()` once before creating your Blocs. Existing observers continue to receive events.
- [Riverpod 3](https://pub.dev/packages/flutter_debug_dock_riverpod) — Add `DebugKitRiverpodObserver()` to your root `ProviderScope` or `ProviderContainer`. The observer adds no subscriptions.

State values are private by default. To compare fields, create a
`StateCollector` with a selector, give it to `DebugKitController` and pass
`controller.stateCollector` to each observer. Select small JSON-compatible
values and return `null` for other state types.

```dart
final controller = DebugKitController(
  stateCollector: StateCollector(
    snapshot: (value) => value is Cart ? {'items': value.items} : null,
    redactor: const NetworkRedactor(extraKeys: {'accountId'}),
  ),
);
```

Run the [offline checkout](https://github.com/ultimatevegance/flutter_debug_dock/tree/main/example)
to compare nested fields and try **Changes only**. The inspector is read-only.

## Make it yours

Pass `environments` and `onEnvironmentChanged` to switch your API client, `storageAdapters` to inspect a key-value store, or `quickActions` to expose common test steps. For platform calls, use `ChannelCollector.traceInvoke` or initialize `DebugKitWidgetsBinding` before creating another binding. See the [full playground](https://github.com/ultimatevegance/flutter_debug_dock/blob/main/example/lib/main.dart) for working examples.

## Compatibility and privacy

Flutter 3.47+ and Dart 3.13+ are required. This package uses `dart:io` on Android, iOS, macOS, Windows and Linux. Web builds are unsupported. For the dock icons, keep `uses-material-design: true` in your app’s `flutter` section.

`DebugKit` defaults to `kDebugMode`. Keep it disabled in production. History lives in memory. Network previews mask common credential headers, cookies, URL credentials and sensitive query, form and JSON fields. Extend the names with `NetworkRedactor(extraKeys: {'X-Internal-Key'})` on your `NetworkCollector`. Logs, screenshots, files and arbitrary payloads may contain private data. Review them before sharing. Replay sends a real request, and storage edits can change app data.
