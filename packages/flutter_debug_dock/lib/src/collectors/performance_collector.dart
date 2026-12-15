import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

import '../core/debug_collector.dart';
import '../core/frame_safe_update.dart';
import '../core/ring_buffer.dart';

/// Single frame timing sample emitted by [SchedulerBinding].
@immutable
class FrameSample {
  /// Creates a [FrameSample].
  const FrameSample({
    required this.timestamp,
    required this.uiMs,
    required this.rasterMs,
    required this.totalMs,
    required this.isJank,
  });

  /// Capture time.
  final DateTime timestamp;

  /// Build/layout/paint time on the UI thread in milliseconds.
  final double uiMs;

  /// Rasterization time on the Raster/Impeller thread in milliseconds.
  final double rasterMs;

  /// Combined frame duration in milliseconds.
  final double totalMs;

  /// Whether this frame exceeded the frame budget threshold.
  final bool isJank;
}

/// Throttled snapshot surfaced by the floating HUD pill and perf header cards.
@immutable
class HudMetrics {
  /// Creates a [HudMetrics] snapshot.
  const HudMetrics({
    this.fps = 60,
    this.uiMs = 0,
    this.rasterMs = 0,
    this.memoryMb = 0,
    this.jankCount = 0,
  });

  /// Rolling frames-per-second estimate.
  final int fps;

  /// Latest rolling UI thread duration in milliseconds.
  final double uiMs;

  /// Latest rolling Raster thread duration in milliseconds.
  final double rasterMs;

  /// Resident set size in megabytes when available on this platform.
  final double memoryMb;

  /// Total jank frames recorded in the current session.
  final int jankCount;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is HudMetrics &&
            other.fps == fps &&
            other.uiMs == uiMs &&
            other.rasterMs == rasterMs &&
            other.memoryMb == memoryMb &&
            other.jankCount == jankCount;
  }

  @override
  int get hashCode => Object.hash(fps, uiMs, rasterMs, memoryMb, jankCount);
}

/// Collects [FrameTiming] metrics, Jank counts, and RSS memory snapshots
/// without creating background timers that interfere with widget tests.
class PerformanceCollector extends DebugCollector {
  /// Creates a [PerformanceCollector] retaining [capacity] recent frames.
  PerformanceCollector({this.capacity = 120, this.frameBudgetMs = 16.7})
    : _samples = RingBuffer<FrameSample>(capacity);

  /// Maximum number of frame samples kept for the sparkline.
  final int capacity;

  /// Threshold in milliseconds above which a frame counts as jank.
  final double frameBudgetMs;

  final RingBuffer<FrameSample> _samples;

  /// Throttled metrics published to the HUD pill (~4Hz max).
  final ValueNotifier<HudMetrics> hudMetrics =
      FrameSafeValueNotifier<HudMetrics>(const HudMetrics());

  bool _callbackAttached = false;
  bool _isPaused = false;
  int _jankCount = 0;
  DateTime _lastHudEmit = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastRssRead = DateTime.fromMillisecondsSinceEpoch(0);
  double _cachedMemoryMb = 0;

  @override
  String get id => 'performance';

  /// Whether live frame recording is paused in the Performance panel.
  bool get isPaused => _isPaused;

  /// Recent frame timing samples in chronological order.
  List<FrameSample> get samples => _samples.toList();

  /// Total jank frames recorded since launch or last [clear].
  int get jankCount => _jankCount;

  /// Pauses or resumes adding incoming [FrameTiming] samples.
  void setPaused(bool paused) {
    if (_isPaused == paused) {
      return;
    }
    _isPaused = paused;
    notifySafe();
  }

  /// Refreshes RSS memory reading immediately (safe on non-IO platforms).
  void sampleMemoryNow() {
    _readRss(force: true);
    _emitHud(force: true);
    notifySafe();
  }

  @override
  void start() {
    super.start();
    if (_callbackAttached) {
      return;
    }
    try {
      SchedulerBinding.instance.addTimingsCallback(_onTimings);
      _callbackAttached = true;
      _readRss(force: true);
      _emitHud(force: true);
    } catch (_) {
      // Plain Dart unit tests may run without a SchedulerBinding.
    }
  }

  @override
  void stop() {
    if (_callbackAttached) {
      try {
        SchedulerBinding.instance.removeTimingsCallback(_onTimings);
      } catch (_) {
        // Ignore if binding already torn down.
      }
      _callbackAttached = false;
    }
    super.stop();
  }

  @override
  void clear() {
    _samples.clear();
    _jankCount = 0;
    _readRss(force: true);
    _emitHud(force: true);
    notifySafe();
  }

  void _onTimings(List<FrameTiming> timings) {
    if (!isActive || _isPaused || timings.isEmpty) {
      return;
    }

    for (final timing in timings) {
      final uiMs = timing.buildDuration.inMicroseconds / 1000.0;
      final rasterMs = timing.rasterDuration.inMicroseconds / 1000.0;
      final totalMs = timing.totalSpan.inMicroseconds / 1000.0;
      final isJank =
          uiMs > frameBudgetMs ||
          rasterMs > frameBudgetMs ||
          totalMs > (frameBudgetMs * 1.15);
      if (isJank) {
        _jankCount++;
      }
      _samples.add(
        FrameSample(
          timestamp: DateTime.now(),
          uiMs: uiMs,
          rasterMs: rasterMs,
          totalMs: totalMs,
          isJank: isJank,
        ),
      );
    }

    _readRss(force: false);
    // The panel reads the same sampling window as the HUD. Notifying on
    // every engine callback would make it schedule more frames on idle apps.
    if (_emitHud(force: false)) notifySafe();
  }

  void _readRss({required bool force}) {
    final now = DateTime.now();
    if (!force && now.difference(_lastRssRead).inMilliseconds < 1000) {
      return;
    }
    _lastRssRead = now;
    try {
      _cachedMemoryMb = ProcessInfo.currentRss / (1024 * 1024);
    } catch (_) {
      _cachedMemoryMb = 0;
    }
  }

  bool _emitHud({required bool force}) {
    final now = DateTime.now();
    if (!force && now.difference(_lastHudEmit).inMilliseconds < 250) {
      return false;
    }
    _lastHudEmit = now;

    final list = _samples.toList();
    if (list.isEmpty) {
      hudMetrics.value = HudMetrics(
        fps: 60,
        uiMs: 0,
        rasterMs: 0,
        memoryMb: _cachedMemoryMb,
        jankCount: _jankCount,
      );
      return true;
    }

    final window = list.length > 24 ? list.sublist(list.length - 24) : list;
    double uiSum = 0;
    double rasterSum = 0;
    double totalSum = 0;
    for (final s in window) {
      uiSum += s.uiMs;
      rasterSum += s.rasterMs;
      totalSum += s.totalMs > 0 ? s.totalMs : (s.uiMs + s.rasterMs);
    }
    final avgUi = uiSum / window.length;
    final avgRaster = rasterSum / window.length;
    final avgTotal = totalSum / window.length;
    final estimatedFps = avgTotal <= frameBudgetMs
        ? 60
        : (1000.0 / avgTotal).round().clamp(1, 120);

    hudMetrics.value = HudMetrics(
      fps: estimatedFps,
      uiMs: double.parse(avgUi.toStringAsFixed(1)),
      rasterMs: double.parse(avgRaster.toStringAsFixed(1)),
      memoryMb: double.parse(_cachedMemoryMb.toStringAsFixed(1)),
      jankCount: _jankCount,
    );
    return true;
  }

  @override
  void dispose() {
    hudMetrics.dispose();
    super.dispose();
  }
}
