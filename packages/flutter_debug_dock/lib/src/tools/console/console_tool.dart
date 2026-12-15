import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Icons;

import '../../collectors/console_collector.dart';
import '../../core/debug_kit_controller.dart';
import '../../core/debug_tool.dart';
import '../../l10n/dock_locale.dart';
import '../../theme/hero_color_scheme.dart';
import '../../theme/hero_theme.dart';
import '../../theme/hero_tokens.dart';
import '../../ui/hero_button.dart';
import '../../ui/hero_chip.dart';
import '../../ui/hero_pressable.dart';
import '../../ui/hero_search_field.dart';
import '../../ui/hero_surface.dart';
import '../../ui/hero_toast.dart';
import '../../ui/toolbar_action.dart';

/// Diagnostic sheet panel inspecting captured `debugPrint`, Flutter framework,
/// platform errors, and programmatic logs.
class ConsoleTool extends DebugTool {
  /// Creates a [ConsoleTool], optionally wired to [badgeListenable].
  const ConsoleTool({this.badgeListenable});

  @override
  final ValueListenable<DebugBadge?>? badgeListenable;

  @override
  String get id => 'console';

  @override
  String get title => 'Console';

  @override
  String get subtitle => 'Logs and exceptions';

  @override
  IconData get icon => Icons.terminal_rounded;

  @override
  DebugToolCategory get category => DebugToolCategory.logs;

  @override
  List<String> get keywords => const <String>[
    'log',
    'console',
    'debugprint',
    'error',
    'exception',
    'stack',
  ];

  @override
  void onOpen(DebugKitController controller) {
    controller.consoleCollector.markErrorsRead();
  }

  @override
  Widget buildPanel(BuildContext context, DebugKitController controller) {
    return _ConsolePanel(controller: controller);
  }
}

enum _ConsoleFilter {
  all,
  debug,
  info,
  warn,
  error;

  String label(DockLocalizations strings) => switch (this) {
    all => strings.all,
    debug => strings.debugLevel,
    info => strings.infoLevel,
    warn => strings.warnLevel,
    error => strings.errorLevel,
  };
}

extension on LogLevel {
  String displayLabel(DockLocalizations strings) => switch (this) {
    LogLevel.debug => strings.debugLevel,
    LogLevel.info => strings.infoLevel,
    LogLevel.warning => strings.warnLevel,
    LogLevel.error => strings.errorLevel,
    LogLevel.fatal => strings.fatalLevel,
  };
}

class _ConsolePanel extends StatefulWidget {
  const _ConsolePanel({required this.controller});

  final DebugKitController controller;

  @override
  State<_ConsolePanel> createState() => _ConsolePanelState();
}

class _ConsolePanelState extends State<_ConsolePanel> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final Set<int> _expandedStackIds = <int>{};

  _ConsoleFilter _filter = _ConsoleFilter.all;
  String _query = '';
  bool _regexEnabled = false;
  bool _autoScroll = true;
  int _lastObservedEntryId = 0;

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scheduleAutoScroll(int latestEntryId) {
    if (!_autoScroll ||
        latestEntryId == 0 ||
        latestEntryId == _lastObservedEntryId) {
      _lastObservedEntryId = latestEntryId;
      return;
    }
    _lastObservedEntryId = latestEntryId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_autoScroll || !_scrollController.hasClients) {
        return;
      }
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
    });
  }

  void _toggleAutoScroll() {
    setState(() {
      _autoScroll = !_autoScroll;
    });
    if (_autoScroll) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_scrollController.hasClients) {
          return;
        }
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      });
    }
  }

  void _toggleStackTrace(int id) {
    setState(() {
      if (_expandedStackIds.contains(id)) {
        _expandedStackIds.remove(id);
      } else {
        _expandedStackIds.add(id);
      }
    });
  }

  Future<void> _copyEntry(LogEntry entry) async {
    await Clipboard.setData(ClipboardData(text: _formatLogEntry(entry)));
    if (!mounted) {
      return;
    }
    widget.controller.showToast(
      context.dockL10n.logCopied,
      tone: HeroToastTone.success,
    );
  }

  Future<void> _copyVisibleLogs(List<LogEntry> entries) async {
    final buffer = StringBuffer();
    for (var i = 0; i < entries.length; i++) {
      if (i > 0) {
        buffer.writeln();
      }
      buffer.write(_formatLogEntry(entries[i]));
    }
    await Clipboard.setData(ClipboardData(text: buffer.toString()));
    if (!mounted) {
      return;
    }
    widget.controller.showToast(
      context.dockL10n.logsCopied(entries.length),
      tone: HeroToastTone.success,
    );
  }

  void _clearLogs() {
    _expandedStackIds.clear();
    _lastObservedEntryId = 0;
    widget.controller.consoleCollector.clear();
    widget.controller.showToast(
      context.dockL10n.consoleCleared,
      tone: HeroToastTone.info,
    );
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _regexEnabled = false;
      _filter = _ConsoleFilter.all;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = HeroThemeScope.of(context);
    final colors = theme.colors;
    final collector = widget.controller.consoleCollector;

    return ListenableBuilder(
      listenable: collector,
      builder: (context, _) {
        final allEntries = collector.entries;
        final latestEntryId = allEntries.isEmpty ? 0 : allEntries.last.id;
        _scheduleAutoScroll(latestEntryId);

        final counts = _computeLevelCounts(allEntries);
        final (RegExp? compiledRegex, String? regexError) = _compileRegex(
          _query,
          _regexEnabled,
        );

        final visibleEntries = _filterEntries(
          allEntries,
          filter: _filter,
          query: _query,
          regexEnabled: _regexEnabled,
          compiledRegex: compiledRegex,
          hasRegexError: regexError != null,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                HeroTokens.space3,
                HeroTokens.space3,
                HeroTokens.space3,
                HeroTokens.space2,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  HeroSearchField(
                    controller: _searchController,
                    placeholder: _regexEnabled
                        ? context.dockL10n.regexFilter
                        : context.dockL10n.filterLogs,
                    onChanged: (value) => setState(() => _query = value),
                    trailing: _RegexTogglePill(
                      active: _regexEnabled,
                      hasError: regexError != null,
                      onTap: () =>
                          setState(() => _regexEnabled = !_regexEnabled),
                    ),
                  ),
                  if (regexError != null) ...<Widget>[
                    const SizedBox(height: HeroTokens.space2),
                    _InvalidRegexBanner(message: regexError),
                  ],
                  const SizedBox(height: HeroTokens.space2),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: <Widget>[
                        _buildFilterChip(
                          filter: _ConsoleFilter.all,
                          count: counts.all,
                          tone: HeroChipTone.primary,
                        ),
                        const SizedBox(width: HeroTokens.space2),
                        _buildFilterChip(
                          filter: _ConsoleFilter.debug,
                          count: counts.debug,
                          tone: HeroChipTone.neutral,
                        ),
                        const SizedBox(width: HeroTokens.space2),
                        _buildFilterChip(
                          filter: _ConsoleFilter.info,
                          count: counts.info,
                          tone: HeroChipTone.primary,
                        ),
                        const SizedBox(width: HeroTokens.space2),
                        _buildFilterChip(
                          filter: _ConsoleFilter.warn,
                          count: counts.warn,
                          tone: HeroChipTone.warning,
                        ),
                        const SizedBox(width: HeroTokens.space2),
                        _buildFilterChip(
                          filter: _ConsoleFilter.error,
                          count: counts.error,
                          tone: HeroChipTone.danger,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: HeroTokens.space2),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final compact = ToolbarAction.useIcons(
                        context,
                        constraints.maxWidth,
                      );
                      return Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              context.dockL10n.logCount(
                                visibleEntries.length,
                                allEntries.length,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.bodySm.copyWith(
                                fontFeatures: HeroTokens.tabularFigures,
                              ),
                            ),
                          ),
                          HeroIconButton(
                            icon: Icons.vertical_align_bottom_rounded,
                            size: 30,
                            iconSize: 16,
                            active: _autoScroll,
                            tooltip: context.dockL10n.autoScroll,
                            onPressed: _toggleAutoScroll,
                          ),
                          const SizedBox(width: HeroTokens.space2),
                          ToolbarAction(
                            compact: compact,
                            label: context.dockL10n.copy,
                            icon: Icons.copy_all_rounded,
                            onPressed: visibleEntries.isEmpty
                                ? null
                                : () => _copyVisibleLogs(visibleEntries),
                          ),
                          const SizedBox(width: HeroTokens.space2),
                          ToolbarAction(
                            compact: compact,
                            label: context.dockL10n.clear,
                            icon: Icons.delete_outline_rounded,
                            destructive: true,
                            onPressed: allEntries.isEmpty ? null : _clearLogs,
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
            Container(height: 1, color: colors.divider),
            Expanded(
              child: visibleEntries.isEmpty
                  ? _ConsoleEmptyState(
                      hasLogs: allEntries.isNotEmpty,
                      hasRegexError: regexError != null,
                      onResetFilters: _resetFilters,
                    )
                  : ListView.separated(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(HeroTokens.space3),
                      itemCount: visibleEntries.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: HeroTokens.space2),
                      itemBuilder: (context, index) {
                        final entry = visibleEntries[index];
                        return _LogEntryCard(
                          entry: entry,
                          isExpanded: _expandedStackIds.contains(entry.id),
                          onCopy: () => _copyEntry(entry),
                          onToggleStack: entry.stackTrace == null
                              ? null
                              : () => _toggleStackTrace(entry.id),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFilterChip({
    required _ConsoleFilter filter,
    required int count,
    required HeroChipTone tone,
  }) {
    final selected = _filter == filter;
    return HeroChip(
      label: '${filter.label(context.dockL10n)} ($count)',
      tone: selected ? tone : HeroChipTone.neutral,
      variant: selected ? HeroChipVariant.flat : HeroChipVariant.bordered,
      selected: selected,
      compact: true,
      onTap: () => setState(() => _filter = filter),
    );
  }

  _ConsoleCounts _computeLevelCounts(List<LogEntry> entries) {
    var debug = 0;
    var info = 0;
    var warn = 0;
    var error = 0;
    for (final entry in entries) {
      switch (entry.level) {
        case LogLevel.debug:
          debug++;
        case LogLevel.info:
          info++;
        case LogLevel.warning:
          warn++;
        case LogLevel.error:
        case LogLevel.fatal:
          error++;
      }
    }
    return _ConsoleCounts(
      all: entries.length,
      debug: debug,
      info: info,
      warn: warn,
      error: error,
    );
  }

  (RegExp?, String?) _compileRegex(String query, bool enabled) {
    if (!enabled || query.isEmpty) {
      return (null, null);
    }
    try {
      return (RegExp(query, caseSensitive: false), null);
    } on FormatException catch (error) {
      return (null, error.message);
    }
  }

  List<LogEntry> _filterEntries(
    List<LogEntry> entries, {
    required _ConsoleFilter filter,
    required String query,
    required bool regexEnabled,
    required RegExp? compiledRegex,
    required bool hasRegexError,
  }) {
    final strings = context.dockL10n;
    if (hasRegexError) {
      return const <LogEntry>[];
    }

    final trimmed = query.trim();
    final lowerQuery = trimmed.toLowerCase();

    return entries
        .where((entry) {
          if (!_matchesFilter(entry.level, filter)) {
            return false;
          }
          if (trimmed.isEmpty) {
            return true;
          }
          if (regexEnabled && compiledRegex != null) {
            return compiledRegex.hasMatch(entry.message) ||
                (entry.tag != null && compiledRegex.hasMatch(entry.tag!)) ||
                (entry.stackTrace != null &&
                    compiledRegex.hasMatch(entry.stackTrace.toString()));
          }
          return entry.message.toLowerCase().contains(lowerQuery) ||
              (entry.tag != null &&
                  entry.tag!.toLowerCase().contains(lowerQuery)) ||
              entry.level.label.toLowerCase().contains(lowerQuery) ||
              entry.level
                  .displayLabel(strings)
                  .toLowerCase()
                  .contains(lowerQuery) ||
              (entry.stackTrace != null &&
                  entry.stackTrace.toString().toLowerCase().contains(
                    lowerQuery,
                  ));
        })
        .toList(growable: false);
  }

  bool _matchesFilter(LogLevel level, _ConsoleFilter filter) {
    return switch (filter) {
      _ConsoleFilter.all => true,
      _ConsoleFilter.debug => level == LogLevel.debug,
      _ConsoleFilter.info => level == LogLevel.info,
      _ConsoleFilter.warn => level == LogLevel.warning,
      _ConsoleFilter.error => level.isFailure,
    };
  }
}

class _ConsoleCounts {
  const _ConsoleCounts({
    required this.all,
    required this.debug,
    required this.info,
    required this.warn,
    required this.error,
  });

  final int all;
  final int debug;
  final int info;
  final int warn;
  final int error;
}

class _RegexTogglePill extends StatelessWidget {
  const _RegexTogglePill({
    required this.active,
    required this.hasError,
    required this.onTap,
  });

  final bool active;
  final bool hasError;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = HeroThemeScope.of(context).colors;
    final Color accent = hasError ? colors.danger : colors.primary;

    return HeroPressable(
      onTap: onTap,
      child: Semantics(
        label: context.dockL10n.toggleRegex,
        selected: active,
        excludeSemantics: true,
        child: AnimatedContainer(
          duration: HeroMotion.micro,
          curve: HeroMotion.easeOut,
          height: 24,
          padding: const EdgeInsets.symmetric(horizontal: 7),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? colors.softTint(accent) : colors.content3,
            borderRadius: BorderRadius.circular(HeroTokens.radiusSm),
            border: Border.all(
              color: active ? accent.withValues(alpha: 0.6) : colors.divider,
              width: 1,
            ),
          ),
          child: Text(
            '.*',
            style: HeroTokens.monoStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: active ? accent : colors.foregroundMuted,
            ),
          ),
        ),
      ),
    );
  }
}

class _InvalidRegexBanner extends StatelessWidget {
  const _InvalidRegexBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = HeroThemeScope.of(context).colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.softTint(colors.danger),
        borderRadius: BorderRadius.circular(HeroTokens.radiusSm),
        border: Border.all(
          color: colors.danger.withValues(alpha: 0.4),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: HeroTokens.space2,
          vertical: 6,
        ),
        child: Row(
          children: <Widget>[
            Icon(Icons.error_outline_rounded, size: 14, color: colors.danger),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                context.dockL10n.invalidRegex(message),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: colors.danger,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LogEntryCard extends StatelessWidget {
  const _LogEntryCard({
    required this.entry,
    required this.isExpanded,
    required this.onCopy,
    this.onToggleStack,
  });

  final LogEntry entry;
  final bool isExpanded;
  final VoidCallback onCopy;
  final VoidCallback? onToggleStack;

  @override
  Widget build(BuildContext context) {
    final colors = HeroThemeScope.of(context).colors;
    final (Color levelColor, HeroChipTone levelTone) = _levelAppearance(
      entry.level,
      colors,
    );

    return HeroCard(
      padding: EdgeInsets.zero,
      borderRadius: HeroTokens.radiusMd,
      backgroundColor: entry.level.isFailure
          ? colors.danger.withValues(alpha: 0.06)
          : colors.content1,
      borderColor: entry.level.isFailure
          ? colors.danger.withValues(alpha: 0.28)
          : colors.divider,
      onTap: onCopy,
      child: Stack(
        children: <Widget>[
          Positioned(
            left: 0,
            top: 8,
            bottom: 8,
            width: 3,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: levelColor,
                borderRadius: BorderRadius.circular(HeroTokens.radiusPill),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              HeroTokens.space3,
              HeroTokens.space2,
              HeroTokens.space3,
              HeroTokens.space2,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: HeroTokens.space1,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          HeroChip(
                            label: entry.level
                                .displayLabel(context.dockL10n)
                                .toUpperCase(),
                            tone: levelTone,
                            variant: entry.level == LogLevel.fatal
                                ? HeroChipVariant.solid
                                : HeroChipVariant.flat,
                            compact: true,
                          ),
                          Text(
                            _formatTimestamp(entry.timestamp),
                            style: HeroTokens.monoStyle(
                              fontSize: 11,
                              color: colors.foregroundSubtle,
                            ),
                          ),
                          if (entry.tag != null && entry.tag!.isNotEmpty)
                            HeroChip(
                              label: entry.tag!,
                              variant: HeroChipVariant.bordered,
                              compact: true,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      Icons.copy_rounded,
                      size: 13,
                      color: colors.foregroundSubtle,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  entry.message,
                  style: HeroTokens.monoStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: entry.level.isFailure
                        ? colors.danger
                        : colors.foreground,
                    height: 1.4,
                  ),
                ),
                if (entry.stackTrace != null) ...<Widget>[
                  const SizedBox(height: 6),
                  HeroPressable(
                    onTap: onToggleStack,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colors.content2,
                        borderRadius: BorderRadius.circular(
                          HeroTokens.radiusSm,
                        ),
                        border: Border.all(color: colors.divider, width: 1),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            isExpanded
                                ? Icons.keyboard_arrow_down_rounded
                                : Icons.keyboard_arrow_right_rounded,
                            size: 15,
                            color: colors.foregroundMuted,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isExpanded
                                ? context.dockL10n.hideStack
                                : context.dockL10n.stack,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: colors.foregroundMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (isExpanded) ...<Widget>[
                    const SizedBox(height: 6),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(HeroTokens.space2),
                      decoration: BoxDecoration(
                        color: colors.content2,
                        borderRadius: BorderRadius.circular(
                          HeroTokens.radiusSm,
                        ),
                        border: Border.all(color: colors.divider, width: 1),
                      ),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Text(
                          entry.stackTrace.toString().trimRight(),
                          style: HeroTokens.monoStyle(
                            fontSize: 11,
                            color: colors.foregroundMuted,
                            height: 1.45,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  (Color, HeroChipTone) _levelAppearance(
    LogLevel level,
    HeroColorScheme colors,
  ) {
    return switch (level) {
      LogLevel.debug => (colors.foregroundMuted, HeroChipTone.neutral),
      LogLevel.info => (colors.primary, HeroChipTone.primary),
      LogLevel.warning => (colors.warning, HeroChipTone.warning),
      LogLevel.error => (colors.danger, HeroChipTone.danger),
      LogLevel.fatal => (colors.danger, HeroChipTone.danger),
    };
  }
}

class _ConsoleEmptyState extends StatelessWidget {
  const _ConsoleEmptyState({
    required this.hasLogs,
    required this.hasRegexError,
    required this.onResetFilters,
  });

  final bool hasLogs;
  final bool hasRegexError;
  final VoidCallback onResetFilters;

  @override
  Widget build(BuildContext context) {
    final theme = HeroThemeScope.of(context);
    final colors = theme.colors;

    final String titleText;
    final String bodyText;
    if (hasRegexError) {
      titleText = context.dockL10n.regexError;
      bodyText = context.dockL10n.fixRegex;
    } else if (hasLogs) {
      titleText = context.dockL10n.noLogMatches;
      bodyText = context.dockL10n.adjustLogs;
    } else {
      titleText = context.dockL10n.emptyConsole;
      bodyText = context.dockL10n.consoleHelp;
    }

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(HeroTokens.space5),
        child: HeroCard(
          backgroundColor: colors.content2,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                hasRegexError ? Icons.rule_rounded : Icons.terminal_rounded,
                size: 28,
                color: hasRegexError ? colors.danger : colors.foregroundSubtle,
              ),
              const SizedBox(height: HeroTokens.space2),
              Text(titleText, style: theme.titleSm),
              const SizedBox(height: HeroTokens.space1),
              Text(bodyText, textAlign: TextAlign.center, style: theme.bodySm),
              if (hasLogs || hasRegexError) ...<Widget>[
                const SizedBox(height: HeroTokens.space3),
                HeroButton(
                  label: context.dockL10n.resetFilters,
                  size: HeroButtonSize.sm,
                  variant: HeroButtonVariant.flat,
                  onPressed: onResetFilters,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

String _formatTimestamp(DateTime timestamp) {
  final h = timestamp.hour.toString().padLeft(2, '0');
  final m = timestamp.minute.toString().padLeft(2, '0');
  final s = timestamp.second.toString().padLeft(2, '0');
  final ms = timestamp.millisecond.toString().padLeft(3, '0');
  return '$h:$m:$s.$ms';
}

String _formatLogEntry(LogEntry entry) {
  final buffer = StringBuffer()
    ..write('[${_formatTimestamp(entry.timestamp)}] ')
    ..write('[${entry.level.label}]');
  if (entry.tag != null && entry.tag!.isNotEmpty) {
    buffer.write(' [${entry.tag}]');
  }
  buffer.write(' ${entry.message}');
  if (entry.stackTrace != null) {
    buffer
      ..writeln()
      ..write(entry.stackTrace.toString().trimRight());
  }
  return buffer.toString();
}
