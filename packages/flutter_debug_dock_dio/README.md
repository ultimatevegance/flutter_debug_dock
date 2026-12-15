# Debug Dock for Dio

**See what your API returned while the failure is still on screen.**

A checkout request failed. Open **Network**, select the request and expand **Response** to read the JSON error. Compare it with a successful request or copy a filtered cURL command to reproduce the issue.

<img src="https://raw.githubusercontent.com/ultimatevegance/flutter_debug_dock/main/packages/flutter_debug_dock_dio/screenshots/response.png" width="300" alt="A failed checkout response in Debug Dock">

[Website](https://ultimatevegance.github.io/flutter_debug_dock/) · [Debug Dock](https://pub.dev/packages/flutter_debug_dock) · [中文介绍](https://github.com/ultimatevegance/flutter_debug_dock/blob/main/README.zh-CN.md) · [Offline demo](https://github.com/ultimatevegance/flutter_debug_dock/tree/main/example)

## Connect your existing Dio client

```sh
flutter pub add dio flutter_debug_dock flutter_debug_dock_dio
```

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

Add the interceptor once to the instance that sends your requests. Disabling global HTTP overrides avoids duplicate entries. If you supply a custom `DebugKitController`, pass its `networkCollector` to the interceptor as `collector`.

## Follow a failed checkout

This adapter supports Debug Dock 0.1.x and 0.2.x. With 0.2.x, open
**State Inspector** in the [offline demo](https://github.com/ultimatevegance/flutter_debug_dock/tree/main/example)
to see how the checkout state changed. Then open **Network** and inspect
the same checkout request. State capture uses the optional Bloc or Riverpod
observer and does not change interceptor behavior.

## Inspect or retry

- **Inspect only** — Use `DebugKitDioInterceptor()`. Review status, timing, headers, JSON responses and errors. File uploads show metadata and binary payloads show byte counts.
- **Replay** — Pass `dio: dio` to enable replay through the same client. The request runs through its interceptors again. Replay is unavailable for pending, filtered or incomplete requests, file uploads and one-shot streams.
- **Limit previews** — Set `maxBodyLength` to cap the number of characters kept per body. Use `0` to omit body previews.

The interceptor defaults to debug mode. Common credentials are filtered from network records. App-specific values and arbitrary payloads can still contain private data. Review anything you copy. Replay sends a real request and can repeat a purchase or other state change. Use a test account and endpoint.
