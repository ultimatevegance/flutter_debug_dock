import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_debug_dock/flutter_debug_dock.dart';
import 'package:flutter_debug_dock_dio/flutter_debug_dock_dio.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final client = Dio(BaseOptions(baseUrl: 'https://api.example.com'));
  if (kDebugMode) {
    client.interceptors.add(DebugKitDioInterceptor(dio: client));
  }

  // An offline response for this example. Omit this interceptor in your app.
  client.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        handler.resolve(
          Response<Map<String, Object>>(
            requestOptions: options,
            statusCode: 200,
            data: {'order': 42, 'status': 'shipped'},
          ),
          true,
        );
      },
    ),
  );

  runApp(
    DebugKit(
      enableHttpOverrides: false,
      child: MaterialApp(
        home: Scaffold(
          body: Center(
            child: FilledButton(
              onPressed: () async {
                await client.get<Map<String, Object>>('/orders/42');
                DebugKit.I.openDock();
              },
              child: const Text('Load a sample order, then open Network'),
            ),
          ),
        ),
      ),
    ),
  );
}
