import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart' show Icons;
import 'package:flutter/widgets.dart';

import '../../core/debug_env_option.dart';
import '../../core/debug_kit_controller.dart';
import '../../core/debug_quick_action.dart';
import '../../core/debug_tool.dart';
import '../../theme/hero_theme.dart';
import '../../theme/hero_tokens.dart';
import '../../ui/hero_button.dart';
import '../../ui/hero_chip.dart';
import '../../ui/hero_surface.dart';
import '../../ui/hero_switch.dart';
import '../../ui/hero_toast.dart';

/// Built-in system toggles, environment switcher, quick actions, and device
/// telemetry inspector.
class SystemControlsTool extends DebugTool {
  /// Creates a [SystemControlsTool].
  const SystemControlsTool();

  @override
  String get id => 'system_controls';

  @override
  String get title => 'System & Env';

  @override
  String get subtitle => 'Device and display';

  @override
  IconData get icon => Icons.tune_rounded;

  @override
  DebugToolCategory get category => DebugToolCategory.system;

  @override
  List<String> get keywords => const <String>[
    'system',
    'device',
    'env',
    'environment',
    'slow',
    'bounds',
    'rainbow',
    'text',
    'theme',
    'touch',
  ];

  @override
  Widget buildPanel(BuildContext context, DebugKitController controller) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, _) {
        final theme = HeroThemeScope.of(context);
        final colors = theme.colors;

        return ListView(
          padding: const EdgeInsets.fromLTRB(
            HeroTokens.space3,
            HeroTokens.space3,
            HeroTokens.space3,
            HeroTokens.space5,
          ),
          children: <Widget>[
            _SectionHeader(
              title: 'Visual & Animation Toggles',
              trailing: HeroChip(
                label: '${controller.slowAnimationFactor.toStringAsFixed(0)}x',
                tone: controller.slowAnimationFactor > 1.01
                    ? HeroChipTone.warning
                    : HeroChipTone.neutral,
                compact: true,
              ),
            ),
            const SizedBox(height: HeroTokens.space2),
            HeroCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _ToggleRow(
                    icon: Icons.touch_app_rounded,
                    title: 'Touch Indicators',
                    subtitle: 'Show live pointer rings & coordinates',
                    value: controller.touchIndicatorEnabled,
                    onChanged: controller.setTouchIndicatorEnabled,
                  ),
                  _DividerLine(color: colors.divider),
                  _ToggleRow(
                    icon: Icons.border_all_rounded,
                    title: 'Layout Bounds',
                    subtitle: 'Paint Flutter widget layout boxes',
                    value: controller.layoutBoundsEnabled,
                    onChanged: controller.setLayoutBoundsEnabled,
                  ),
                  _DividerLine(color: colors.divider),
                  _ToggleRow(
                    icon: Icons.gradient_rounded,
                    title: 'Repaint Rainbow',
                    subtitle: 'Rotate border hue on each layer repaint',
                    value: controller.repaintRainbowEnabled,
                    onChanged: controller.setRepaintRainbowEnabled,
                  ),
                  _DividerLine(color: colors.divider),
                  _ToggleRow(
                    icon: Icons.speed_rounded,
                    title: 'Native Perf Overlay',
                    subtitle: 'Overlay GPU & UI rasterizer bars',
                    value: controller.showPerformanceOverlay,
                    onChanged: controller.setShowPerformanceOverlay,
                  ),
                  _DividerLine(color: colors.divider),
                  _ChipSelectorGroup<double>(
                    label: 'Slow Animations',
                    selectedValue: controller.slowAnimationFactor,
                    options: const <_ChipOption<double>>[
                      _ChipOption<double>(value: 1.0, label: '1x'),
                      _ChipOption<double>(value: 2.0, label: '2x'),
                      _ChipOption<double>(value: 5.0, label: '5x'),
                      _ChipOption<double>(value: 10.0, label: '10x'),
                    ],
                    equals: (double a, double b) => (a - b).abs() < 0.01,
                    onSelected: controller.setSlowAnimationFactor,
                  ),
                  _DividerLine(color: colors.divider),
                  _ChipSelectorGroup<double?>(
                    label: 'Host Text Scale',
                    selectedValue: controller.textScaleOverride,
                    options: const <_ChipOption<double?>>[
                      _ChipOption<double?>(value: null, label: 'Host'),
                      _ChipOption<double?>(value: 0.85, label: '0.85x'),
                      _ChipOption<double?>(value: 1.0, label: '1.0x'),
                      _ChipOption<double?>(value: 1.2, label: '1.2x'),
                      _ChipOption<double?>(value: 1.4, label: '1.4x'),
                    ],
                    equals: (double? a, double? b) {
                      if (a == null || b == null) {
                        return a == b;
                      }
                      return (a - b).abs() < 0.01;
                    },
                    onSelected: controller.setTextScaleOverride,
                  ),
                  _DividerLine(color: colors.divider),
                  _ChipSelectorGroup<Brightness?>(
                    label: 'Host Brightness',
                    selectedValue: controller.hostBrightnessOverride,
                    options: const <_ChipOption<Brightness?>>[
                      _ChipOption<Brightness?>(value: null, label: 'System'),
                      _ChipOption<Brightness?>(
                        value: Brightness.light,
                        label: 'Light',
                      ),
                      _ChipOption<Brightness?>(
                        value: Brightness.dark,
                        label: 'Dark',
                      ),
                    ],
                    equals: (Brightness? a, Brightness? b) => a == b,
                    onSelected: controller.setHostBrightnessOverride,
                  ),
                  _DividerLine(color: colors.divider),
                  _ChipSelectorGroup<Brightness>(
                    label: 'Debug Dock theme',
                    selectedValue: controller.themeBrightness,
                    options: const <_ChipOption<Brightness>>[
                      _ChipOption<Brightness>(
                        value: Brightness.dark,
                        label: 'Dark',
                      ),
                      _ChipOption<Brightness>(
                        value: Brightness.light,
                        label: 'Light',
                      ),
                    ],
                    equals: (Brightness a, Brightness b) => a == b,
                    onSelected: controller.setThemeBrightness,
                  ),
                  const SizedBox(height: HeroTokens.space3),
                  HeroButton(
                    label: 'Reset All Flags',
                    icon: Icons.restart_alt_rounded,
                    variant: HeroButtonVariant.danger,
                    size: HeroButtonSize.sm,
                    isFullWidth: true,
                    onPressed: () {
                      controller.resetRuntimeFlags();
                      controller.showToast(
                        'All runtime flags reset',
                        tone: HeroToastTone.info,
                      );
                    },
                  ),
                ],
              ),
            ),
            if (controller.environments.isNotEmpty) ...<Widget>[
              const SizedBox(height: HeroTokens.space4),
              _SectionHeader(
                title: 'Environment Switcher',
                trailing: HeroChip(
                  label: '${controller.environments.length}',
                  compact: true,
                ),
              ),
              const SizedBox(height: HeroTokens.space2),
              for (
                var i = 0;
                i < controller.environments.length;
                i++
              ) ...<Widget>[
                _EnvironmentCard(
                  option: controller.environments[i],
                  selected:
                      controller.selectedEnvironment ==
                      controller.environments[i],
                  onTap: () =>
                      controller.selectEnvironment(controller.environments[i]),
                ),
                if (i < controller.environments.length - 1)
                  const SizedBox(height: HeroTokens.space2),
              ],
            ],
            if (controller.quickActions.isNotEmpty) ...<Widget>[
              const SizedBox(height: HeroTokens.space4),
              _SectionHeader(
                title: 'Quick Actions',
                trailing: HeroChip(
                  label: '${controller.quickActions.length}',
                  compact: true,
                ),
              ),
              const SizedBox(height: HeroTokens.space2),
              for (
                var i = 0;
                i < controller.quickActions.length;
                i++
              ) ...<Widget>[
                _QuickActionCard(
                  action: controller.quickActions[i],
                  onInvoke: () => _invokeQuickAction(
                    context,
                    controller,
                    controller.quickActions[i],
                  ),
                ),
                if (i < controller.quickActions.length - 1)
                  const SizedBox(height: HeroTokens.space2),
              ],
            ],
            const SizedBox(height: HeroTokens.space4),
            const _SectionHeader(title: 'Device & Display Metrics'),
            const SizedBox(height: HeroTokens.space2),
            const _DeviceMetricsCard(),
          ],
        );
      },
    );
  }

  Future<void> _invokeQuickAction(
    BuildContext context,
    DebugKitController controller,
    DebugQuickAction action,
  ) async {
    try {
      await action.onInvoke(context);
    } catch (error) {
      controller.showToast(
        'Action "${action.title}" failed: $error',
        tone: HeroToastTone.danger,
      );
    }
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = HeroThemeScope.of(context);
    return Row(
      children: <Widget>[
        Expanded(child: Text(title, style: theme.titleSm)),
        ?trailing,
      ],
    );
  }
}

class _DividerLine extends StatelessWidget {
  const _DividerLine({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: HeroTokens.space2),
      child: Container(height: 1, color: color),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = HeroThemeScope.of(context);
    final colors = theme.colors;

    return Row(
      children: <Widget>[
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: value ? colors.softTint(colors.primary) : colors.content2,
            borderRadius: BorderRadius.circular(HeroTokens.radiusSm),
          ),
          alignment: Alignment.center,
          child: Icon(
            icon,
            size: 16,
            color: value ? colors.primary : colors.foregroundMuted,
          ),
        ),
        const SizedBox(width: HeroTokens.space3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: theme.bodyMd.copyWith(fontWeight: FontWeight.w600),
              ),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.bodySm,
              ),
            ],
          ),
        ),
        const SizedBox(width: HeroTokens.space2),
        HeroSwitch(value: value, onChanged: onChanged),
      ],
    );
  }
}

@immutable
class _ChipOption<T> {
  const _ChipOption({required this.value, required this.label});

  final T value;
  final String label;
}

class _ChipSelectorGroup<T> extends StatelessWidget {
  const _ChipSelectorGroup({
    required this.label,
    required this.selectedValue,
    required this.options,
    required this.equals,
    required this.onSelected,
  });

  final String label;
  final T selectedValue;
  final List<_ChipOption<T>> options;
  final bool Function(T a, T b) equals;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = HeroThemeScope.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, style: theme.bodyMd.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: HeroTokens.space2),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: options
              .map((option) {
                final isSelected = equals(option.value, selectedValue);
                return HeroChip(
                  label: option.label,
                  selected: isSelected,
                  tone: isSelected
                      ? HeroChipTone.primary
                      : HeroChipTone.neutral,
                  variant: isSelected
                      ? HeroChipVariant.flat
                      : HeroChipVariant.bordered,
                  onTap: () => onSelected(option.value),
                );
              })
              .toList(growable: false),
        ),
      ],
    );
  }
}

class _EnvironmentCard extends StatelessWidget {
  const _EnvironmentCard({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final DebugEnvOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = HeroThemeScope.of(context);
    final colors = theme.colors;

    return HeroCard(
      onTap: onTap,
      backgroundColor: selected
          ? colors.softTint(colors.primary)
          : colors.content1,
      borderColor: selected
          ? colors.primary.withValues(alpha: 0.55)
          : colors.divider,
      child: Row(
        children: <Widget>[
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: selected ? colors.primary : colors.content2,
              borderRadius: BorderRadius.circular(HeroTokens.radiusSm),
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.dns_rounded,
              size: 16,
              color: selected
                  ? colors.primaryForeground
                  : colors.foregroundMuted,
            ),
          ),
          const SizedBox(width: HeroTokens.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        option.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.titleSm,
                      ),
                    ),
                    if (selected) ...<Widget>[
                      const SizedBox(width: HeroTokens.space2),
                      const HeroChip(
                        label: 'Active',
                        tone: HeroChipTone.success,
                        icon: Icons.check_rounded,
                        compact: true,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  option.baseUrl,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: HeroTokens.monoStyle(
                    fontSize: 11,
                    color: colors.foregroundMuted,
                  ),
                ),
                if (option.description != null &&
                    option.description!.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    option.description!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.bodySm,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({required this.action, required this.onInvoke});

  final DebugQuickAction action;
  final VoidCallback onInvoke;

  @override
  Widget build(BuildContext context) {
    final theme = HeroThemeScope.of(context);
    final colors = theme.colors;

    return HeroCard(
      onTap: onInvoke,
      child: Row(
        children: <Widget>[
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: colors.softTint(colors.secondary),
              borderRadius: BorderRadius.circular(HeroTokens.radiusSm),
            ),
            alignment: Alignment.center,
            child: Icon(action.icon, size: 17, color: colors.secondary),
          ),
          const SizedBox(width: HeroTokens.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  action.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.titleSm,
                ),
                if (action.subtitle != null &&
                    action.subtitle!.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    action.subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.bodySm,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: HeroTokens.space2),
          HeroButton(
            label: 'Run',
            icon: Icons.play_arrow_rounded,
            size: HeroButtonSize.sm,
            variant: HeroButtonVariant.flat,
            onPressed: onInvoke,
          ),
        ],
      ),
    );
  }
}

class _DeviceMetricsCard extends StatelessWidget {
  const _DeviceMetricsCard();

  @override
  Widget build(BuildContext context) {
    final theme = HeroThemeScope.of(context);
    final colors = theme.colors;
    final view = View.of(context);
    final dpr = view.devicePixelRatio;
    final physicalSize = view.physicalSize;
    final logicalSize = dpr > 0 ? physicalSize / dpr : physicalSize;
    final refreshRate = _readRefreshRate(view);
    final mqData = MediaQueryData.fromView(view);
    final vp = mqData.viewPadding;
    final vi = mqData.viewInsets;

    final osName = kIsWeb
        ? 'Web'
        : _safePlatformValue(() => Platform.operatingSystem);
    final osVersion = kIsWeb
        ? 'Browser'
        : _safePlatformValue(() => Platform.operatingSystemVersion);
    final dartVersion = kIsWeb
        ? 'Dart Web'
        : _safePlatformValue(() => Platform.version.split(' ').first);

    final rows = <(String, String)>[
      ('OS', osName),
      ('OS Version', osVersion),
      ('Dart Version', dartVersion),
      (
        'Logical Size',
        '${logicalSize.width.toStringAsFixed(0)} × ${logicalSize.height.toStringAsFixed(0)} dp',
      ),
      (
        'Physical Size',
        '${physicalSize.width.toStringAsFixed(0)} × ${physicalSize.height.toStringAsFixed(0)} px',
      ),
      ('Pixel Ratio (DPR)', '${dpr.toStringAsFixed(2)}x'),
      (
        'Refresh Rate',
        refreshRate != null
            ? '${refreshRate.toStringAsFixed(0)} Hz'
            : 'Unknown',
      ),
      ('View Padding', _formatInsets(vp)),
      ('View Insets', _formatInsets(vi)),
    ];

    return HeroCard(
      child: Column(
        children: <Widget>[
          for (var i = 0; i < rows.length; i++) ...<Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SizedBox(
                  width: 118,
                  child: Text(rows[i].$1, style: theme.bodySm),
                ),
                const SizedBox(width: HeroTokens.space2),
                Expanded(
                  child: Text(
                    rows[i].$2,
                    textAlign: TextAlign.right,
                    style: HeroTokens.monoStyle(
                      fontSize: 11.5,
                      color: colors.foreground,
                    ),
                  ),
                ),
              ],
            ),
            if (i < rows.length - 1)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Container(height: 1, color: colors.divider),
              ),
          ],
        ],
      ),
    );
  }

  static double? _readRefreshRate(dynamic view) {
    try {
      final rate = (view.display.refreshRate as num).toDouble();
      return rate > 0 ? rate : null;
    } catch (_) {
      return null;
    }
  }

  static String _safePlatformValue(String Function() reader) {
    try {
      return reader();
    } catch (_) {
      return 'Unknown';
    }
  }

  static String _formatInsets(EdgeInsets insets) {
    return 'T:${insets.top.toStringAsFixed(0)} '
        'B:${insets.bottom.toStringAsFixed(0)} '
        'L:${insets.left.toStringAsFixed(0)} '
        'R:${insets.right.toStringAsFixed(0)}';
  }
}
