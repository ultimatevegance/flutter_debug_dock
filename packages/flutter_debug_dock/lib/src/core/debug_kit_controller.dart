import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../collectors/channel_collector.dart';
import '../collectors/console_collector.dart';
import '../collectors/network_collector.dart';
import '../collectors/performance_collector.dart';
import '../collectors/state_collector.dart';
import '../l10n/dock_locale.dart';
import '../ui/hero_toast.dart';
import 'debug_collector.dart';
import 'debug_env_option.dart';
import 'debug_quick_action.dart';
import 'debug_storage_adapter.dart';
import 'debug_tool.dart';
import 'frame_safe_update.dart';

/// Central state coordinator for `flutter_debug_dock`.
///
/// Decouples long-lived background [DebugCollector]s from lazily mounted
/// HeroUI inspection panels, canvas overlays, and host runtime overrides.
class DebugKitController extends ChangeNotifier {
  /// Creates a [DebugKitController], optionally supplying custom collector
  /// instances for isolated testing.
  DebugKitController({
    ConsoleCollector? consoleCollector,
    NetworkCollector? networkCollector,
    PerformanceCollector? performanceCollector,
    ChannelCollector? channelCollector,
    StateCollector? stateCollector,
  }) : consoleCollector = consoleCollector ?? ConsoleCollector(),
       networkCollector = networkCollector ?? NetworkCollector(),
       performanceCollector = performanceCollector ?? PerformanceCollector(),
       channelCollector = channelCollector ?? ChannelCollector(),
       stateCollector = stateCollector ?? StateCollector() {
    registerCollector(this.consoleCollector);
    registerCollector(this.networkCollector);
    registerCollector(this.performanceCollector);
    registerCollector(this.channelCollector);
    registerCollector(this.stateCollector);
  }

  /// Default global singleton controller used when no explicit controller is
  /// passed to `DebugKit`.
  static final DebugKitController instance = DebugKitController();

  /// Key wrapping ONLY the host application subtree inside `RepaintBoundary`
  /// so inspectors and pixel samplers never hit or capture DebugKit's own UI.
  final GlobalKey hostBoundaryKey = GlobalKey(
    debugLabel: 'DebugKitHostBoundary',
  );

  /// Built-in console and error collector.
  final ConsoleCollector consoleCollector;

  /// Built-in HTTP network collector.
  final NetworkCollector networkCollector;

  /// Built-in frame timing and RSS memory collector.
  final PerformanceCollector performanceCollector;

  /// Built-in platform channel message collector.
  final ChannelCollector channelCollector;

  /// Bounded history shared by state management observers.
  final StateCollector stateCollector;

  final Map<String, DebugCollector> _collectors = <String, DebugCollector>{};
  final List<DebugTool> _tools = <DebugTool>[];
  final Set<String> _pinnedToolIds = <String>{
    'console',
    'network',
    'widget_inspector',
    'color_loupe',
  };

  final ValueNotifier<HeroToastMessage?> _toastNotifier =
      FrameSafeValueNotifier<HeroToastMessage?>(null);
  Timer? _toastTimer;
  int _nextToastId = 1;

  bool _isOpen = false;
  DebugTool? _activeSheetTool;
  DebugTool? _activeOverlayTool;
  DebugTool? _lastOverlayTool;
  Brightness _themeBrightness = Brightness.dark;

  Locale _locale = defaultDockLocale;

  /// Current panel language. Defaults to English independently of the host.
  Locale get locale => _locale;

  /// Changes the panel language without restarting collectors or the host.
  /// Unsupported locales fall back to English.
  void setLocale(Locale locale) {
    final resolved = resolveDockLocale(locale);
    if (_locale == resolved) return;
    _locale = resolved;
    notifyListeners();
  }

  final _updates = FrameSafeUpdate();

  // A wrapper can be configured or removed in the middle of a frame.
  // Synchronous state updates remain visible to the next build.
  @override
  void notifyListeners() => _updates.run(super.notifyListeners);

  bool? _previousPaint;
  bool? _previousRainbow;
  double? _previousDilation;
  bool _touchIndicatorEnabled = false;
  bool _layoutBoundsEnabled = false;
  bool _repaintRainbowEnabled = false;
  bool _showPerformanceOverlay = false;
  double _slowAnimationFactor = 1.0;
  double? _textScaleOverride;
  Brightness? _hostBrightnessOverride;

  List<DebugEnvOption> _environments = const <DebugEnvOption>[];
  DebugEnvOption? _selectedEnvironment;
  ValueChanged<DebugEnvOption>? _onEnvironmentChanged;

  List<DebugStorageAdapter> _storageAdapters = <DebugStorageAdapter>[
    MapStorageAdapter(),
  ];
  List<Directory> _sandboxDirectories = const <Directory>[];
  List<DebugQuickAction> _quickActions = const <DebugQuickAction>[];

  /// All registered collectors.
  Iterable<DebugCollector> get collectors => _collectors.values;

  /// Registers or replaces a [DebugCollector] keyed by [DebugCollector.id].
  void registerCollector(DebugCollector collector) {
    _collectors[collector.id] = collector;
    notifyListeners();
  }

  /// Looks up a registered collector of type [T].
  T? collector<T extends DebugCollector>() {
    for (final item in _collectors.values) {
      if (item is T) {
        return item;
      }
    }
    return null;
  }

  /// Starts all registered collectors.
  void startCollectors() {
    for (final item in _collectors.values) {
      if (!item.isActive) {
        item.start();
      }
    }
  }

  /// Stops all registered collectors and restores any installed hooks.
  void stopCollectors() {
    for (final item in _collectors.values) {
      if (item.isActive) {
        item.stop();
      }
    }
  }

  /// All registered tools in display order.
  List<DebugTool> get tools => List<DebugTool>.unmodifiable(_tools);

  /// IDs of tools pinned to the Dock quick-launch strip.
  Set<String> get pinnedToolIds => Set<String>.unmodifiable(_pinnedToolIds);

  /// Whether [toolId] is currently pinned.
  bool isToolPinned(String toolId) => _pinnedToolIds.contains(toolId);

  /// Pins or unpins [toolId] in the Dock quick strip.
  void togglePinTool(String toolId) {
    if (_pinnedToolIds.contains(toolId)) {
      _pinnedToolIds.remove(toolId);
    } else {
      _pinnedToolIds.add(toolId);
    }
    notifyListeners();
  }

  /// Registers [tool] if no tool with the same [DebugTool.id] exists yet.
  void registerTool(DebugTool tool) {
    if (_tools.any((existing) => existing.id == tool.id)) {
      return;
    }
    _tools.add(tool);
    notifyListeners();
  }

  /// Registers multiple [newTools] in order, skipping duplicates by ID.
  void registerTools(Iterable<DebugTool> newTools) {
    var added = false;
    for (final tool in newTools) {
      if (!_tools.any((existing) => existing.id == tool.id)) {
        _tools.add(tool);
        added = true;
      }
    }
    if (added) {
      notifyListeners();
    }
  }

  /// Removes the exact tool instances supplied by a wrapper. A separate
  /// registration with a matching ID remains untouched.
  void unregisterTools(Iterable<DebugTool> tools) {
    final removed = Set<DebugTool>.identity()..addAll(tools);
    if (removed.isEmpty) return;
    if (removed.contains(_activeSheetTool)) {
      _activeSheetTool!.onClose(this);
      _activeSheetTool = null;
    }
    if (removed.contains(_activeOverlayTool)) {
      _activeOverlayTool!.onClose(this);
      _activeOverlayTool = null;
    }
    if (removed.contains(_lastOverlayTool)) _lastOverlayTool = null;
    _tools.removeWhere(removed.contains);
    notifyListeners();
  }

  /// Whether the dock bottom sheet is currently open.
  bool get isOpen => _isOpen;

  /// Currently open sheet tool inside the dock, or `null` on the tool grid.
  DebugTool? get activeSheetTool => _activeSheetTool;

  /// Currently active full-screen canvas overlay tool, or `null`.
  DebugTool? get activeOverlayTool => _activeOverlayTool;

  /// Most recently opened canvas overlay tool for quick HUD long-press toggle.
  DebugTool? get lastOverlayTool => _lastOverlayTool;

  /// Opens the HeroUI dock sheet.
  void openDock() {
    if (_isOpen) {
      return;
    }
    if (_activeOverlayTool != null) {
      _activeOverlayTool!.onClose(this);
      _activeOverlayTool = null;
    }
    _isOpen = true;
    notifyListeners();
  }

  /// Closes the HeroUI dock sheet.
  void closeDock() {
    if (!_isOpen) {
      return;
    }
    if (_activeSheetTool != null) {
      _activeSheetTool!.onClose(this);
      _activeSheetTool = null;
    }
    _isOpen = false;
    notifyListeners();
  }

  /// Toggles the HeroUI dock sheet open or closed.
  void toggleDock() {
    if (_isOpen) {
      closeDock();
    } else {
      openDock();
    }
  }

  /// Launches [tool] either inside the dock sheet or as a canvas overlay.
  void selectTool(DebugTool tool) {
    if (tool.displayMode == DebugToolDisplayMode.sheet) {
      if (_activeOverlayTool != null) {
        _activeOverlayTool!.onClose(this);
        _activeOverlayTool = null;
      }
      if (_activeSheetTool != null && _activeSheetTool!.id != tool.id) {
        _activeSheetTool!.onClose(this);
      }
      _activeSheetTool = tool;
      _isOpen = true;
      tool.onOpen(this);
      notifyListeners();
      return;
    }

    if (_activeSheetTool != null) {
      _activeSheetTool!.onClose(this);
      _activeSheetTool = null;
    }
    if (_activeOverlayTool != null && _activeOverlayTool!.id != tool.id) {
      _activeOverlayTool!.onClose(this);
    }
    _isOpen = false;
    _activeOverlayTool = tool;
    _lastOverlayTool = tool;
    tool.onOpen(this);
    notifyListeners();
  }

  /// Returns from an open sheet tool back to the HeroUI dock tool grid.
  void closeActiveSheetTool() {
    if (_activeSheetTool == null) {
      return;
    }
    _activeSheetTool!.onClose(this);
    _activeSheetTool = null;
    notifyListeners();
  }

  /// Closes the active canvas overlay tool and optionally reopens the dock.
  void closeActiveOverlayTool({bool reopenDock = false}) {
    if (_activeOverlayTool != null) {
      _activeOverlayTool!.onClose(this);
      _activeOverlayTool = null;
    }
    if (reopenDock) {
      _isOpen = true;
    }
    notifyListeners();
  }

  /// Active brightness of DebugKit's own HeroUI shell.
  Brightness get themeBrightness => _themeBrightness;

  /// Updates DebugKit shell brightness.
  void setThemeBrightness(Brightness brightness) {
    if (_themeBrightness == brightness) {
      return;
    }
    _themeBrightness = brightness;
    notifyListeners();
  }

  /// Toggles DebugKit shell brightness between dark and light HeroUI themes.
  void toggleThemeBrightness() {
    setThemeBrightness(
      _themeBrightness == Brightness.dark ? Brightness.light : Brightness.dark,
    );
  }

  /// Whether visual touch pointer indicators are shown over the host app.
  bool get touchIndicatorEnabled => _touchIndicatorEnabled;

  /// Enables or disables visual touch pointer indicators.
  void setTouchIndicatorEnabled(bool enabled) {
    if (_touchIndicatorEnabled == enabled) {
      return;
    }
    _touchIndicatorEnabled = enabled;
    notifyListeners();
  }

  /// Whether Flutter layout paint bounds (`debugPaintSizeEnabled`) are active.
  bool get layoutBoundsEnabled => _layoutBoundsEnabled;

  /// Toggles Flutter layout paint bounds and schedules host repaint.
  void setLayoutBoundsEnabled(bool enabled) {
    if (_layoutBoundsEnabled == enabled && debugPaintSizeEnabled == enabled) {
      return;
    }
    if (_previousPaint == null ||
        debugPaintSizeEnabled != _layoutBoundsEnabled) {
      _previousPaint = debugPaintSizeEnabled;
    }
    _layoutBoundsEnabled = enabled;
    debugPaintSizeEnabled = enabled;
    _markHostNeedsPaint();
    notifyListeners();
  }

  /// Whether Flutter repaint rainbow (`debugRepaintRainbowEnabled`) is active.
  bool get repaintRainbowEnabled => _repaintRainbowEnabled;

  /// Toggles Flutter repaint rainbow borders and schedules host repaint.
  void setRepaintRainbowEnabled(bool enabled) {
    if (_repaintRainbowEnabled == enabled &&
        debugRepaintRainbowEnabled == enabled) {
      return;
    }
    if (_previousRainbow == null ||
        debugRepaintRainbowEnabled != _repaintRainbowEnabled) {
      _previousRainbow = debugRepaintRainbowEnabled;
    }
    _repaintRainbowEnabled = enabled;
    debugRepaintRainbowEnabled = enabled;
    _markHostNeedsPaint();
    notifyListeners();
  }

  /// Whether Flutter's native GPU/UI [PerformanceOverlay] banner is overlaid.
  bool get showPerformanceOverlay => _showPerformanceOverlay;

  /// Shows or hides Flutter's native [PerformanceOverlay] banner.
  void setShowPerformanceOverlay(bool enabled) {
    if (_showPerformanceOverlay == enabled) {
      return;
    }
    _showPerformanceOverlay = enabled;
    notifyListeners();
  }

  /// Current animation `timeDilation` multiplier (`1.0` = normal speed).
  double get slowAnimationFactor => _slowAnimationFactor;

  /// Sets Flutter's global `timeDilation` multiplier (`>= 1.0`).
  void setSlowAnimationFactor(double factor) {
    final normalized = factor.clamp(1.0, 20.0);
    if (_slowAnimationFactor == normalized && timeDilation == normalized) {
      return;
    }
    if (_previousDilation == null || timeDilation != _slowAnimationFactor) {
      _previousDilation = timeDilation;
    }
    _slowAnimationFactor = normalized;
    timeDilation = normalized;
    notifyListeners();
  }

  /// Optional text scale factor simulated on the host subtree (`null` = host).
  double? get textScaleOverride => _textScaleOverride;

  /// Overrides host text scaling, or passes `null` to restore host default.
  void setTextScaleOverride(double? scale) {
    if (_textScaleOverride == scale) {
      return;
    }
    _textScaleOverride = scale;
    notifyListeners();
  }

  /// Optional platform brightness simulated on the host subtree.
  Brightness? get hostBrightnessOverride => _hostBrightnessOverride;

  /// Overrides host `MediaQuery.platformBrightness`, or `null` for system.
  void setHostBrightnessOverride(Brightness? brightness) {
    if (_hostBrightnessOverride == brightness) {
      return;
    }
    _hostBrightnessOverride = brightness;
    notifyListeners();
  }

  /// Resets all global Flutter debug flags and host overrides to safe defaults.
  void resetRuntimeFlags() {
    _restoreHostSettings();
    _markHostNeedsPaint();
    notifyListeners();
  }

  void _restoreHostSettings() {
    // Leave changes made by another developer tool after our write intact.
    if (_previousPaint != null &&
        debugPaintSizeEnabled == _layoutBoundsEnabled) {
      debugPaintSizeEnabled = _previousPaint!;
    }
    if (_previousRainbow != null &&
        debugRepaintRainbowEnabled == _repaintRainbowEnabled) {
      debugRepaintRainbowEnabled = _previousRainbow!;
    }
    if (_previousDilation != null && timeDilation == _slowAnimationFactor) {
      timeDilation = _previousDilation!;
    }
    _previousPaint = null;
    _previousRainbow = null;
    _previousDilation = null;
    _touchIndicatorEnabled = false;
    _showPerformanceOverlay = false;
    _textScaleOverride = null;
    _hostBrightnessOverride = null;
    _layoutBoundsEnabled = debugPaintSizeEnabled;
    _repaintRainbowEnabled = debugRepaintRainbowEnabled;
    _slowAnimationFactor = timeDilation;
  }

  /// Saves the current setup so temporary widget options do not keep old
  /// host callbacks or adapters alive once the wrapper is removed.
  VoidCallback saveConfiguration() {
    final language = _locale;
    final environments = _environments;
    final selected = _selectedEnvironment;
    final onChanged = _onEnvironmentChanged;
    final adapters = _storageAdapters;
    final directories = _sandboxDirectories;
    final actions = _quickActions;
    return () {
      _locale = language;
      _environments = environments;
      _selectedEnvironment = selected;
      _onEnvironmentChanged = onChanged;
      _storageAdapters = adapters;
      _sandboxDirectories = directories;
      _quickActions = actions;
      notifyListeners();
    };
  }

  /// Available environment presets.
  List<DebugEnvOption> get environments => _environments;

  /// Currently selected environment preset.
  DebugEnvOption? get selectedEnvironment => _selectedEnvironment;

  /// Configures environment presets and optional change callback.
  void configureEnvironments({
    required List<DebugEnvOption> options,
    DebugEnvOption? initial,
    ValueChanged<DebugEnvOption>? onChanged,
  }) {
    _environments = List<DebugEnvOption>.unmodifiable(options);
    _onEnvironmentChanged = onChanged;
    if (initial != null) {
      _selectedEnvironment = initial;
    } else if (_selectedEnvironment == null && _environments.isNotEmpty) {
      _selectedEnvironment = _environments.first;
    } else if (_selectedEnvironment != null &&
        !_environments.contains(_selectedEnvironment)) {
      _selectedEnvironment = _environments.isNotEmpty
          ? _environments.first
          : null;
    }
    notifyListeners();
  }

  /// Selects [env] and notifies the registered `onEnvironmentChanged` hook.
  void selectEnvironment(DebugEnvOption env) {
    _selectedEnvironment = env;
    _onEnvironmentChanged?.call(env);
    showToast(
      lookupDockLocalizations(locale).switchedEnvironment(env.name),
      tone: HeroToastTone.success,
    );
    notifyListeners();
  }

  /// Registered key-value storage adapters inspected by Storage Tools.
  List<DebugStorageAdapter> get storageAdapters => _storageAdapters;

  /// Configures inspected storage adapters, falling back to an in-memory
  /// [MapStorageAdapter] when [adapters] is empty.
  void configureStorageAdapters(List<DebugStorageAdapter> adapters) {
    if (adapters.isEmpty) {
      _storageAdapters = <DebugStorageAdapter>[MapStorageAdapter()];
    } else {
      _storageAdapters = List<DebugStorageAdapter>.unmodifiable(adapters);
    }
    notifyListeners();
  }

  /// Additional sandbox directories inspected by the Storage File Browser.
  List<Directory> get sandboxDirectories => _sandboxDirectories;

  /// Configures additional sandbox directories to inspect.
  void configureSandboxDirectories(List<Directory> directories) {
    _sandboxDirectories = List<Directory>.unmodifiable(directories);
    notifyListeners();
  }

  /// Registered developer quick actions.
  List<DebugQuickAction> get quickActions => _quickActions;

  /// Configures developer quick actions.
  void configureQuickActions(List<DebugQuickAction> actions) {
    _quickActions = List<DebugQuickAction>.unmodifiable(actions);
    notifyListeners();
  }

  /// Stream of internal DebugKit toast messages.
  ValueListenable<HeroToastMessage?> get toastListenable => _toastNotifier;

  /// Displays a non-intrusive toast pill inside DebugKit's overlay layer.
  void showToast(
    String message, {
    HeroToastTone tone = HeroToastTone.info,
    Duration duration = const Duration(milliseconds: 1800),
  }) {
    _toastTimer?.cancel();
    _toastNotifier.value = HeroToastMessage(
      id: _nextToastId++,
      message: message,
      tone: tone,
    );
    _toastTimer = Timer(duration, hideToast);
  }

  /// Dismisses a visible notification and cancels any scheduled dismissal.
  void hideToast() {
    _toastTimer?.cancel();
    _toastTimer = null;
    _toastNotifier.value = null;
  }

  void _markHostNeedsPaint() {
    try {
      final renderObject = hostBoundaryKey.currentContext?.findRenderObject();
      if (renderObject == null) {
        return;
      }
      void markRecursive(RenderObject node) {
        node.markNeedsPaint();
        node.visitChildren(markRecursive);
      }

      markRecursive(renderObject);
      WidgetsBinding.instance.ensureVisualUpdate();
    } catch (_) {
      // Ignore outside a mounted WidgetsBinding.
    }
  }

  @override
  void dispose() {
    _updates.dispose();
    _restoreHostSettings();
    DebugHttpOverrides.uninstall(collector: networkCollector);
    _toastTimer?.cancel();
    _toastTimer = null;
    _toastNotifier.dispose();
    stopCollectors();
    for (final item in _collectors.values) {
      item.dispose();
    }
    _collectors.clear();
    super.dispose();
  }
}
