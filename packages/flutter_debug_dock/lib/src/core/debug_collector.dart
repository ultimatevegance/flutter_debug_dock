import 'package:flutter/foundation.dart';

import 'frame_safe_update.dart';

/// Base contract for background data collectors that buffer diagnostic events
/// independently from UI rendering.
abstract class DebugCollector extends ChangeNotifier {
  bool _isActive = false;
  final _notification = FrameSafeUpdate();

  /// Unique collector identifier (for example `'console'` or `'network'`).
  String get id;

  /// Whether this collector is currently attached and recording events.
  bool get isActive => _isActive;

  /// Starts capturing data. Implementations should be idempotent.
  @mustCallSuper
  void start() {
    _isActive = true;
  }

  /// Stops capturing data and restores any installed global hooks.
  @mustCallSuper
  void stop() {
    _isActive = false;
  }

  /// Clears all captured data and notifies listeners safely.
  void clear();

  /// Marks collector state changed without throwing if invoked during a frame's
  /// build, layout, or paint phase.
  @protected
  void notifySafe() => _notification.run(notifyListeners);

  @override
  void dispose() {
    _notification.dispose();
    stop();
    super.dispose();
  }
}
