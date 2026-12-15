import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Icons;

import '../../collectors/performance_collector.dart';
import '../../core/debug_kit_controller.dart';
import '../../core/debug_tool.dart';
import '../../l10n/dock_locale.dart';
import '../../theme/hero_theme.dart';
import '../../theme/hero_tokens.dart';
import '../../ui/hero_button.dart';
import '../../ui/hero_chip.dart';
import '../../ui/hero_surface.dart';
import '../../ui/hero_switch.dart';
import '../../ui/hero_toast.dart';

/// Diagnostic sheet panel rendering live FPS, UI/Raster frame-time sparkline,
/// RSS memory usage, jank counts, and PerformanceOverlay controls.
class PerformanceTool extends DebugTool {
  /// Creates a [PerformanceTool].
  const PerformanceTool();

  @override
  String get id => 'performance';

  @override
  String get title => 'Performance';

  @override
  String get subtitle => 'Frame times and memory';

  @override
  IconData get icon => Icons.speed_rounded;

  @override
  DebugToolCategory get category => DebugToolCategory.performance;

  @override
  List<String> get keywords => const <String>[
    'fps',
    'jank',
    'frame',
    'memory',
    'rss',
    'impeller',
    'raster',
    'perf',
  ];

  @override
  Widget buildPanel(BuildContext context, DebugKitController controller) {
    return _PerformancePanel(controller: controller);
  }
}

class _PerformancePanel extends StatelessWidget {
  const _PerformancePanel({required this.controller});

  final DebugKitController controller;

  @override
  Widget build(BuildContext context) {
    final collector = controller.performanceCollector;

    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[
        controller,
        collector,
        collector.hudMetrics,
      ]),
      builder: (context, _) {
        final theme = HeroThemeScope.of(context);
        final colors = theme.colors;
        final samples = collector.samples;
        final hud = collector.hudMetrics.value;
        final stats = _computeStats(samples, hud);

        final Color fpsColor = hud.fps >= 55
            ? colors.success
            : (hud.fps >= 40 ? colors.warning : colors.danger);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(HeroTokens.space3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: _MetricTile(
                      label: context.dockL10n.liveFps,
                      value: '${hud.fps}',
                      unit: 'fps',
                      subtitle: collector.isPaused
                          ? context.dockL10n.paused
                          : context.dockL10n.samples(samples.length),
                      accentColor: fpsColor,
                    ),
                  ),
                  const SizedBox(width: HeroTokens.space2),
                  Expanded(
                    child: _MetricTile(
                      label: context.dockL10n.uiThread,
                      value: stats.avgUiMs.toStringAsFixed(1),
                      unit: 'ms',
                      subtitle: context.dockL10n.maxMs(
                        stats.maxUiMs.toStringAsFixed(1),
                      ),
                      accentColor: colors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: HeroTokens.space2),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _MetricTile(
                      label: context.dockL10n.rasterThread,
                      value: stats.avgRasterMs.toStringAsFixed(1),
                      unit: 'ms',
                      subtitle: context.dockL10n.maxMs(
                        stats.maxRasterMs.toStringAsFixed(1),
                      ),
                      accentColor: colors.secondary,
                    ),
                  ),
                  const SizedBox(width: HeroTokens.space2),
                  Expanded(
                    child: _MetricTile(
                      label: context.dockL10n.memoryRss,
                      value: hud.memoryMb.toStringAsFixed(1),
                      unit: 'MB',
                      subtitle: context.dockL10n.jankCount(hud.jankCount),
                      accentColor: hud.jankCount > 0
                          ? colors.danger
                          : colors.foreground,
                      subtitleColor: hud.jankCount > 0
                          ? colors.danger
                          : colors.foregroundMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: HeroTokens.space3),
              HeroCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            context.dockL10n.frameTimes,
                            style: theme.titleSm,
                          ),
                        ),
                        HeroChip(
                          label:
                              '${collector.frameBudgetMs.toStringAsFixed(1)}ms',
                          tone: HeroChipTone.warning,
                          variant: HeroChipVariant.flat,
                          compact: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: HeroTokens.space3,
                      runSpacing: 4,
                      children: <Widget>[
                        _LegendDot(color: colors.primary, label: 'UI'),
                        _LegendDot(
                          color: colors.secondary,
                          label: context.dockL10n.raster,
                        ),
                        _LegendDot(
                          color: colors.danger,
                          label: context.dockL10n.jank,
                        ),
                      ],
                    ),
                    const SizedBox(height: HeroTokens.space2),
                    SizedBox(
                      height: 140,
                      width: double.infinity,
                      child: CustomPaint(
                        painter: _FrameSparklinePainter(
                          emptyLabel: context.dockL10n.waitingFrames,
                          samples: samples,
                          budgetMs: collector.frameBudgetMs,
                          uiColor: colors.primary,
                          rasterColor: colors.secondary,
                          jankColor: colors.danger,
                          budgetColor: colors.warning,
                          gridColor: colors.divider,
                          labelColor: colors.foregroundMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: HeroTokens.space3),
              Row(
                children: <Widget>[
                  Expanded(
                    child: HeroButton(
                      label: collector.isPaused
                          ? context.dockL10n.resume
                          : context.dockL10n.pause,
                      icon: collector.isPaused
                          ? Icons.play_arrow_rounded
                          : Icons.pause_rounded,
                      size: HeroButtonSize.sm,
                      variant: collector.isPaused
                          ? HeroButtonVariant.solid
                          : HeroButtonVariant.flat,
                      isFullWidth: true,
                      onPressed: () {
                        final nextPaused = !collector.isPaused;
                        collector.setPaused(nextPaused);
                        controller.showToast(
                          nextPaused
                              ? context.dockL10n.framesPaused
                              : context.dockL10n.framesResumed,
                          tone: HeroToastTone.info,
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: HeroTokens.space2),
                  Expanded(
                    child: HeroButton(
                      label: context.dockL10n.memory,
                      icon: Icons.memory_rounded,
                      size: HeroButtonSize.sm,
                      variant: HeroButtonVariant.flat,
                      isFullWidth: true,
                      onPressed: () {
                        collector.sampleMemoryNow();
                        controller.showToast(
                          context.dockL10n.sampled(
                            collector.hudMetrics.value.memoryMb.toStringAsFixed(
                              1,
                            ),
                          ),
                          tone: HeroToastTone.info,
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: HeroTokens.space2),
                  Expanded(
                    child: HeroButton(
                      label: context.dockL10n.reset,
                      icon: Icons.refresh_rounded,
                      size: HeroButtonSize.sm,
                      variant: HeroButtonVariant.danger,
                      isFullWidth: true,
                      onPressed: () {
                        collector.clear();
                        controller.showToast(
                          context.dockL10n.statsReset,
                          tone: HeroToastTone.info,
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: HeroTokens.space2),
              HeroCard(
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            context.dockL10n.performanceOverlay,
                            style: theme.titleSm,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            context.dockL10n.showGraphs,
                            style: theme.bodySm,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: HeroTokens.space3),
                    HeroSwitch(
                      value: controller.showPerformanceOverlay,
                      onChanged: controller.setShowPerformanceOverlay,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  _FrameAggregateStats _computeStats(
    List<FrameSample> samples,
    HudMetrics hud,
  ) {
    if (samples.isEmpty) {
      return _FrameAggregateStats(
        avgUiMs: hud.uiMs,
        maxUiMs: hud.uiMs,
        avgRasterMs: hud.rasterMs,
        maxRasterMs: hud.rasterMs,
      );
    }

    var uiSum = 0.0;
    var rasterSum = 0.0;
    var maxUi = 0.0;
    var maxRaster = 0.0;
    for (final sample in samples) {
      uiSum += sample.uiMs;
      rasterSum += sample.rasterMs;
      if (sample.uiMs > maxUi) {
        maxUi = sample.uiMs;
      }
      if (sample.rasterMs > maxRaster) {
        maxRaster = sample.rasterMs;
      }
    }

    return _FrameAggregateStats(
      avgUiMs: uiSum / samples.length,
      maxUiMs: maxUi,
      avgRasterMs: rasterSum / samples.length,
      maxRasterMs: maxRaster,
    );
  }
}

class _FrameAggregateStats {
  const _FrameAggregateStats({
    required this.avgUiMs,
    required this.maxUiMs,
    required this.avgRasterMs,
    required this.maxRasterMs,
  });

  final double avgUiMs;
  final double maxUiMs;
  final double avgRasterMs;
  final double maxRasterMs;
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.unit,
    required this.subtitle,
    required this.accentColor,
    this.subtitleColor,
  });

  final String label;
  final String value;
  final String unit;
  final String subtitle;
  final Color accentColor;
  final Color? subtitleColor;

  @override
  Widget build(BuildContext context) {
    final theme = HeroThemeScope.of(context);
    final colors = theme.colors;

    return HeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.labelXs,
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.metricValue.copyWith(color: accentColor),
                ),
              ),
              const SizedBox(width: 4),
              Text(
                unit,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: colors.foregroundMuted,
                  fontFeatures: HeroTokens.tabularFigures,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.bodySm.copyWith(
              color: subtitleColor ?? colors.foregroundMuted,
              fontFeatures: HeroTokens.tabularFigures,
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = HeroThemeScope.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Flexible(child: Text(label, style: theme.labelXs)),
      ],
    );
  }
}

class _FrameSparklinePainter extends CustomPainter {
  _FrameSparklinePainter({
    required this.emptyLabel,
    required this.samples,
    required this.budgetMs,
    required this.uiColor,
    required this.rasterColor,
    required this.jankColor,
    required this.budgetColor,
    required this.gridColor,
    required this.labelColor,
  });

  final List<FrameSample> samples;
  final double budgetMs;
  final Color uiColor;
  final Color rasterColor;
  final Color jankColor;
  final Color budgetColor;
  final Color gridColor;
  final String emptyLabel;
  final Color labelColor;

  static const int _maxSamples = 120;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) {
      return;
    }

    const topPad = 16.0;
    const bottomPad = 6.0;
    final chartHeight = math.max(1.0, size.height - topPad - bottomPad);
    final chartBottom = size.height - bottomPad;

    final visible = samples.length > _maxSamples
        ? samples.sublist(samples.length - _maxSamples)
        : samples;

    var maxSampleMs = 0.0;
    for (final sample in visible) {
      if (sample.uiMs > maxSampleMs) {
        maxSampleMs = sample.uiMs;
      }
      if (sample.rasterMs > maxSampleMs) {
        maxSampleMs = sample.rasterMs;
      }
    }

    final maxMs = math.max(24.0, math.max(budgetMs * 1.6, maxSampleMs * 1.15));

    double yForMs(double ms) {
      final normalized = (ms / maxMs).clamp(0.0, 1.0);
      return chartBottom - (normalized * chartHeight);
    }

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1.0;
    canvas.drawLine(
      Offset(0, chartBottom),
      Offset(size.width, chartBottom),
      gridPaint,
    );
    canvas.drawLine(
      const Offset(0, topPad),
      Offset(size.width, topPad),
      gridPaint,
    );

    final budgetY = yForMs(budgetMs);
    _drawDashedBudgetLine(canvas, size.width, budgetY);

    if (visible.isEmpty) {
      final emptyPainter = TextPainter(
        text: TextSpan(
          text: emptyLabel,
          style: TextStyle(fontSize: 11, color: labelColor),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: size.width);
      emptyPainter.paint(
        canvas,
        Offset(
          (size.width - emptyPainter.width) / 2,
          (size.height - emptyPainter.height) / 2,
        ),
      );
      emptyPainter.dispose();
      return;
    }

    final jankBarPaint = Paint()
      ..color = jankColor.withValues(alpha: 0.22)
      ..style = PaintingStyle.fill;
    final jankDotPaint = Paint()
      ..color = jankColor
      ..style = PaintingStyle.fill;

    final barWidth = math.max(
      2.0,
      math.min(6.0, size.width / math.max(visible.length, 24)),
    );

    final uiPath = Path();
    final uiFillPath = Path();
    final rasterPath = Path();
    final jankDots = <Offset>[];

    for (var i = 0; i < visible.length; i++) {
      final sample = visible[i];
      final x = visible.length == 1
          ? size.width / 2
          : (i / (visible.length - 1)) * size.width;
      final uiY = yForMs(sample.uiMs);
      final rasterY = yForMs(sample.rasterMs);

      if (i == 0) {
        uiPath.moveTo(x, uiY);
        uiFillPath.moveTo(x, chartBottom);
        uiFillPath.lineTo(x, uiY);
        rasterPath.moveTo(x, rasterY);
      } else {
        uiPath.lineTo(x, uiY);
        uiFillPath.lineTo(x, uiY);
        rasterPath.lineTo(x, rasterY);
      }

      if (i == visible.length - 1) {
        uiFillPath.lineTo(x, chartBottom);
        uiFillPath.close();
      }

      if (sample.isJank) {
        final left = (x - barWidth / 2).clamp(0.0, size.width - barWidth);
        canvas.drawRect(
          Rect.fromLTWH(left, topPad, barWidth, chartHeight),
          jankBarPaint,
        );
        jankDots.add(Offset(x, math.min(uiY, rasterY)));
      }
    }

    if (visible.length > 1) {
      canvas.drawPath(
        uiFillPath,
        Paint()
          ..color = uiColor.withValues(alpha: 0.14)
          ..style = PaintingStyle.fill,
      );
      canvas.drawPath(
        uiPath,
        Paint()
          ..color = uiColor
          ..strokeWidth = 1.8
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.drawPath(
        rasterPath,
        Paint()
          ..color = rasterColor
          ..strokeWidth = 1.8
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    } else {
      final single = visible.first;
      final cx = size.width / 2;
      canvas.drawCircle(
        Offset(cx, yForMs(single.uiMs)),
        3.0,
        Paint()..color = uiColor,
      );
      canvas.drawCircle(
        Offset(cx, yForMs(single.rasterMs)),
        3.0,
        Paint()..color = rasterColor,
      );
    }

    for (final dot in jankDots) {
      canvas.drawCircle(dot, 2.5, jankDotPaint);
    }
  }

  void _drawDashedBudgetLine(Canvas canvas, double width, double y) {
    final dashPaint = Paint()
      ..color = budgetColor.withValues(alpha: 0.85)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    const dashWidth = 5.0;
    const dashGap = 4.0;
    var x = 0.0;
    while (x < width) {
      final endX = math.min(x + dashWidth, width);
      canvas.drawLine(Offset(x, y), Offset(endX, y), dashPaint);
      x += dashWidth + dashGap;
    }

    final labelPainter = TextPainter(
      text: TextSpan(
        text: '${budgetMs.toStringAsFixed(1)}ms (60fps)',
        style: HeroTokens.monoStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: budgetColor,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: width);

    final labelX = math.max(0.0, width - labelPainter.width - 4);
    final labelY = math.max(0.0, y - labelPainter.height - 2);
    labelPainter.paint(canvas, Offset(labelX, labelY));
    labelPainter.dispose();
  }

  @override
  bool shouldRepaint(covariant _FrameSparklinePainter oldDelegate) {
    if (oldDelegate.emptyLabel != emptyLabel ||
        oldDelegate.samples.length != samples.length ||
        oldDelegate.budgetMs != budgetMs ||
        oldDelegate.uiColor != uiColor ||
        oldDelegate.rasterColor != rasterColor ||
        oldDelegate.jankColor != jankColor ||
        oldDelegate.budgetColor != budgetColor ||
        oldDelegate.gridColor != gridColor ||
        oldDelegate.labelColor != labelColor) {
      return true;
    }
    if (samples.isEmpty) {
      return false;
    }
    return oldDelegate.samples.last.timestamp != samples.last.timestamp ||
        oldDelegate.samples.last.uiMs != samples.last.uiMs ||
        oldDelegate.samples.last.rasterMs != samples.last.rasterMs;
  }
}
