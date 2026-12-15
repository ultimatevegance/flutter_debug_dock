import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

/// Publishes the latest update once it is safe for listeners to rebuild.
///
/// Each independently observed value owns a separate instance. Data collection
/// itself remains synchronous, even when a notification has to wait for paint.
class FrameSafeUpdate {
  VoidCallback? _pending;
  bool _disposed = false;

  void run(VoidCallback update) {
    if (_disposed) {
      return;
    }

    final binding = _binding;
    if (binding == null ||
        (binding.schedulerPhase != SchedulerPhase.persistentCallbacks &&
            binding.schedulerPhase != SchedulerPhase.midFrameMicrotasks)) {
      // A different post-frame callback may already have published newer data.
      _pending = null;
      update();
      return;
    }

    // Both phases are inside a frame. Its post-frame callbacks will run
    // without requesting another frame or racing a fallback timer.
    if (_pending == null) {
      binding.addPostFrameCallback((_) {
        final latest = _pending;
        _pending = null;
        latest?.call();
      });
    }
    _pending = update;
  }

  SchedulerBinding? get _binding {
    try {
      return SchedulerBinding.instance;
    } catch (_) {
      // Collectors can also be used before a Flutter binding is installed.
      return null;
    }
  }

  void dispose() {
    _disposed = true;
    _pending = null;
  }
}

/// A collector's secondary listenable, such as a badge or HUD metric.
class FrameSafeValueNotifier<T> extends ValueNotifier<T> {
  FrameSafeValueNotifier(super.value);

  final _update = FrameSafeUpdate();

  @override
  set value(T next) => _update.run(() => super.value = next);

  @override
  void dispose() {
    _update.dispose();
    super.dispose();
  }
}
