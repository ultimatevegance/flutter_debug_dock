import 'dart:io' show Directory;

import 'package:flutter/foundation.dart' show kDebugMode, kIsWeb, listEquals;
import 'package:material_ui/material_ui.dart'
    show Material, MaterialType, Theme, ThemeData;
import 'package:flutter/widgets.dart';

import '../collectors/console_collector.dart' show LogLevel;
import '../collectors/network_collector.dart' show DebugHttpOverrides;
import '../core/debug_collector.dart';
import '../core/debug_env_option.dart';
import '../core/debug_kit_controller.dart';
import '../core/debug_quick_action.dart';
import '../core/debug_storage_adapter.dart';
import '../core/debug_tool.dart';
import '../l10n/dock_locale.dart';
import '../theme/hero_theme.dart';
import '../tools/channel/channel_tool.dart';
import '../tools/console/console_tool.dart';
import '../tools/network/network_tool.dart';
import '../tools/performance/performance_tool.dart';
import '../tools/state/state_inspector_tool.dart';
import '../tools/system/storage_tool.dart';
import '../tools/system/system_controls_tool.dart';
import '../tools/ui_inspector/alignment_ruler_tool.dart';
import '../tools/ui_inspector/color_loupe_tool.dart';
import '../tools/ui_inspector/widget_inspector_tool.dart';
import '../ui/hero_toast.dart';
import 'debug_dock_sheet.dart';
import 'debug_hud_pill.dart';
import 'dock_builder.dart';
import 'floating_overlay_bar.dart';
import 'touch_indicator_overlay.dart';

/// Root HeroUI-styled in-app debugging overlay wrapping a Flutter host widget
/// subtree.
class DebugKit extends StatefulWidget {
  /// Creates a [DebugKit] wrapper around [child].
  const DebugKit({
    super.key,
    required this.child,
    this.enabled = kDebugMode,
    this.controller,
    this.locale,
    this.customTools = const <DebugTool>[],
    this.environments = const <DebugEnvOption>[],
    this.initialEnvironment,
    this.onEnvironmentChanged,
    this.storageAdapters = const <DebugStorageAdapter>[],
    this.sandboxDirectories = const <Directory>[],
    this.quickActions = const <DebugQuickAction>[],
    this.enableHttpOverrides = true,
    this.initialPillOffset,
  });

  /// Convenience accessor for the global [DebugKitController] singleton.
  static DebugKitController get I => DebugKitController.instance;

  /// Available panel languages, with English first.
  static const supportedLocales = DockLocalizations.supportedLocales;

  /// Returns the native language name used in the panel's language picker.
  static String languageName(Locale locale) => dockLanguageName(locale);

  /// Logs a structured message directly into the global DebugKit console.
  static void log(
    String message, {
    LogLevel level = LogLevel.info,
    String? tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (!kDebugMode) return;
    DebugKitController.instance.consoleCollector.log(
      message,
      level: level,
      tag: tag,
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Host application widget subtree.
  final Widget child;

  /// Whether DebugKit collectors and floating overlays are active.
  final bool enabled;

  /// Optional controller override; defaults to [DebugKitController.instance].
  final DebugKitController? controller;

  /// Initial panel language, also applied when this option changes.
  ///
  /// If omitted, the controller language is used (English by default).
  /// Calling [DebugKitController.setLocale] changes it at runtime.
  final Locale? locale;

  /// Additional developer tools appended after the built-in tool suite.
  final List<DebugTool> customTools;

  /// Optional environment switcher presets surfaced in System & Env.
  final List<DebugEnvOption> environments;

  /// Optional initially selected environment preset.
  final DebugEnvOption? initialEnvironment;

  /// Callback invoked when the user switches environment inside System & Env.
  final ValueChanged<DebugEnvOption>? onEnvironmentChanged;

  /// Storage adapters inspected by [StorageTool].
  final List<DebugStorageAdapter> storageAdapters;

  /// Extra sandbox directories listed by [StorageTool].
  final List<Directory> sandboxDirectories;

  /// Developer quick actions surfaced in System Controls and Dock search.
  final List<DebugQuickAction> quickActions;

  /// Whether to install [DebugHttpOverrides] on IO platforms while enabled.
  final bool enableHttpOverrides;

  /// Optional initial floating HUD pill screen offset.
  final Offset? initialPillOffset;

  @override
  State<DebugKit> createState() => _DebugKitState();
}

class _DebugKitState extends State<DebugKit> {
  final _collectorsStartedByMe = <DebugCollector>[];
  final _ownedTools = <DebugTool>[];
  VoidCallback? _restoreConfiguration;
  bool _httpOverridesInstalledByMe = false;
  DebugKitController? _activeController;

  DebugKitController get _controller =>
      widget.controller ?? DebugKitController.instance;

  @override
  void initState() {
    super.initState();
    if (widget.enabled) {
      _activate(_controller);
    }
  }

  @override
  void didUpdateWidget(DebugKit oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled) {
      _deactivate();
      return;
    }
    final controller = _controller;
    if (!identical(controller, _activeController)) {
      _deactivate();
      _activate(controller);
      return;
    }
    if (widget.locale != oldWidget.locale) {
      controller.setLocale(widget.locale ?? defaultDockLocale);
    }
    if (!listEquals(widget.customTools, oldWidget.customTools)) {
      _setCustomTools(controller);
    }
    if (!listEquals(widget.environments, oldWidget.environments) ||
        widget.initialEnvironment != oldWidget.initialEnvironment ||
        widget.onEnvironmentChanged != oldWidget.onEnvironmentChanged) {
      controller.configureEnvironments(
        options: widget.environments,
        initial: widget.initialEnvironment,
        onChanged: widget.onEnvironmentChanged,
      );
    }
    if (!listEquals(widget.storageAdapters, oldWidget.storageAdapters)) {
      controller.configureStorageAdapters(widget.storageAdapters);
    }
    if (!listEquals(widget.sandboxDirectories, oldWidget.sandboxDirectories)) {
      controller.configureSandboxDirectories(widget.sandboxDirectories);
    }
    if (!listEquals(widget.quickActions, oldWidget.quickActions)) {
      controller.configureQuickActions(widget.quickActions);
    }
    if (widget.enableHttpOverrides != oldWidget.enableHttpOverrides) {
      _updateHttpOverrides(controller);
    }
  }

  void _setCustomTools(DebugKitController controller) {
    controller.unregisterTools(_ownedTools);
    _ownedTools.clear();
    final ids = controller.tools.map((tool) => tool.id).toSet();
    _ownedTools.addAll(widget.customTools.where((tool) => ids.add(tool.id)));
    controller.registerTools(_ownedTools);
  }

  void _updateHttpOverrides(DebugKitController controller) {
    if (widget.enableHttpOverrides && !kIsWeb) {
      DebugHttpOverrides.install(controller.networkCollector);
      _httpOverridesInstalledByMe = true;
    } else if (_httpOverridesInstalledByMe) {
      DebugHttpOverrides.uninstall(collector: controller.networkCollector);
      _httpOverridesInstalledByMe = false;
    }
  }

  @override
  void dispose() {
    _deactivate();
    super.dispose();
  }

  void _activate(DebugKitController controller) {
    _activeController = controller;
    _restoreConfiguration = controller.saveConfiguration();
    if (widget.locale case final language?) controller.setLocale(language);
    controller.registerTools(<DebugTool>[
      ConsoleTool(badgeListenable: controller.consoleCollector.errorBadge),
      NetworkTool(badgeListenable: controller.networkCollector.failureBadge),
      const StateInspectorTool(),
      const PerformanceTool(),
      const WidgetInspectorTool(),
      const ColorLoupeTool(),
      const AlignmentRulerTool(),
      ChannelTool(badgeListenable: controller.channelCollector.errorBadge),
      const SystemControlsTool(),
      const StorageTool(),
    ]);
    _setCustomTools(controller);

    if (widget.environments.isNotEmpty ||
        widget.initialEnvironment != null ||
        widget.onEnvironmentChanged != null) {
      controller.configureEnvironments(
        options: widget.environments,
        initial: widget.initialEnvironment,
        onChanged: widget.onEnvironmentChanged,
      );
    }
    if (widget.storageAdapters.isNotEmpty) {
      controller.configureStorageAdapters(widget.storageAdapters);
    }
    if (widget.sandboxDirectories.isNotEmpty) {
      controller.configureSandboxDirectories(widget.sandboxDirectories);
    }
    if (widget.quickActions.isNotEmpty) {
      controller.configureQuickActions(widget.quickActions);
    }

    _collectorsStartedByMe.addAll(
      controller.collectors.where((item) => !item.isActive),
    );
    controller.startCollectors();
    _updateHttpOverrides(controller);
  }

  void _deactivate() {
    final controller = _activeController;
    if (controller == null) return;
    _activeController = null;
    if (_httpOverridesInstalledByMe) {
      DebugHttpOverrides.uninstall(collector: controller.networkCollector);
      _httpOverridesInstalledByMe = false;
    }
    for (final collector in _collectorsStartedByMe) {
      if (collector.isActive) collector.stop();
    }
    _collectorsStartedByMe.clear();
    controller.hideToast();
    controller.closeDock();
    controller.closeActiveOverlayTool();
    controller.unregisterTools(_ownedTools);
    _ownedTools.clear();
    controller.resetRuntimeFlags();
    _restoreConfiguration?.call();
    _restoreConfiguration = null;
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) {
      return widget.child;
    }

    final controller = _controller;

    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, _) {
        Widget host = RepaintBoundary(
          key: controller.hostBoundaryKey,
          child: widget.child,
        );

        final textScale = controller.textScaleOverride;
        final hostBrightness = controller.hostBrightnessOverride;
        if (textScale != null || hostBrightness != null) {
          final baseMq =
              MediaQuery.maybeOf(context) ??
              MediaQueryData.fromView(View.of(context));
          host = MediaQuery(
            data: baseMq.copyWith(
              textScaler: textScale != null
                  ? TextScaler.linear(textScale)
                  : null,
              platformBrightness: hostBrightness,
            ),
            child: host,
          );
        }

        host = TouchIndicatorListener(
          enabled: controller.touchIndicatorEnabled,
          child: host,
        );

        return Stack(
          fit: StackFit.passthrough,
          alignment: Alignment.topLeft,
          textDirection: TextDirection.ltr,
          children: <Widget>[
            host,
            if (controller.showPerformanceOverlay)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: IgnorePointer(child: PerformanceOverlay.allEnabled()),
              ),
            Positioned.fill(
              child: _DebugKitOverlayShell(
                controller: controller,
                initialPillOffset: widget.initialPillOffset,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ShellPropsScope extends InheritedWidget {
  const _ShellPropsScope({
    required this.controller,
    required this.initialPillOffset,
    required super.child,
  });

  final DebugKitController controller;
  final Offset? initialPillOffset;

  static _ShellPropsScope of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_ShellPropsScope>()!;
  }

  @override
  bool updateShouldNotify(_ShellPropsScope oldWidget) {
    return !identical(controller, oldWidget.controller) ||
        initialPillOffset != oldWidget.initialPillOffset;
  }
}

class _DebugKitOverlayShell extends StatefulWidget {
  const _DebugKitOverlayShell({
    required this.controller,
    required this.initialPillOffset,
  });

  final DebugKitController controller;
  final Offset? initialPillOffset;

  @override
  State<_DebugKitOverlayShell> createState() => _DebugKitOverlayShellState();
}

class _DebugKitOverlayShellState extends State<_DebugKitOverlayShell> {
  late final OverlayEntry _shellEntry;

  @override
  void initState() {
    super.initState();
    _shellEntry = OverlayEntry(
      builder: (BuildContext context) {
        final props = _ShellPropsScope.of(context);
        final controller = props.controller;
        final theme = HeroThemeScope.of(context);

        return Material(
          type: MaterialType.transparency,
          textStyle: theme.bodyMd,
          child: ListenableBuilder(
            listenable: controller,
            builder: (BuildContext context, _) {
              final overlayTool = controller.activeOverlayTool;
              return Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  if (overlayTool != null) ...<Widget>[
                    KeyedSubtree(
                      key: ValueKey<String>('overlay_${overlayTool.id}'),
                      child: overlayTool.buildOverlay(context, controller),
                    ),
                    FloatingOverlayBar(controller: controller),
                  ],
                  if (controller.isOpen) DebugDockSheet(controller: controller),
                  if (!controller.isOpen && overlayTool == null)
                    DebugHudPill(
                      controller: controller,
                      initialOffset: props.initialPillOffset,
                    ),
                  HeroToastOverlay(toastListenable: controller.toastListenable),
                ],
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery.fromView(
        view: View.of(context),
        child: Localizations(
          locale: controller.locale,
          delegates: dockDelegates,
          child: HeroThemeScope(
            data: HeroThemeData.fromBrightness(controller.themeBrightness),
            child: _ShellPropsScope(
              controller: controller,
              initialPillOffset: widget.initialPillOffset,
              child: Theme(
                data: ThemeData(
                  brightness: controller.themeBrightness,
                  useMaterial3: true,
                ),
                child: Overlay(initialEntries: <OverlayEntry>[_shellEntry]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
