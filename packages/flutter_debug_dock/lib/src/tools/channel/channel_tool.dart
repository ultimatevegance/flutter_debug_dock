import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Icons;

import '../../collectors/channel_collector.dart';
import '../../core/debug_kit_controller.dart';
import '../../core/debug_tool.dart';
import '../../l10n/dock_locale.dart';
import '../../theme/hero_theme.dart';
import '../../theme/hero_tokens.dart';
import '../../ui/hero_button.dart';
import '../../ui/hero_chip.dart';
import '../../ui/hero_json_tree.dart';
import '../../ui/hero_search_field.dart';
import '../../ui/hero_surface.dart';
import '../../ui/hero_toast.dart';

/// Diagnostic sheet panel inspecting `BinaryMessenger` and `MethodChannel`
/// traffic, payloads, round-trip timings, and platform exceptions.
class ChannelTool extends DebugTool {
  /// Creates a [ChannelTool], optionally wired to [badgeListenable].
  const ChannelTool({this.badgeListenable});

  @override
  final ValueListenable<DebugBadge?>? badgeListenable;

  @override
  String get id => 'channel';

  @override
  String get title => 'Channels';

  @override
  String get subtitle => 'Platform calls';

  @override
  IconData get icon => Icons.swap_horiz_rounded;

  @override
  DebugToolCategory get category => DebugToolCategory.network;

  @override
  List<String> get keywords => const <String>[
    'channel',
    'methodchannel',
    'platform',
    'native',
    'binary',
  ];

  @override
  void onOpen(DebugKitController controller) {
    controller.channelCollector.markErrorsRead();
  }

  @override
  Widget buildPanel(BuildContext context, DebugKitController controller) {
    return _ChannelPanel(controller: controller);
  }
}

enum _ChannelFilter {
  all,
  dartToNative,
  nativeToDart,
  errors;

  String label(DockLocalizations strings) => switch (this) {
    all => strings.all,
    dartToNative => strings.dartToNative,
    nativeToDart => strings.nativeToDart,
    errors => strings.errors,
  };
}

class _ChannelPanel extends StatefulWidget {
  const _ChannelPanel({required this.controller});

  final DebugKitController controller;

  @override
  State<_ChannelPanel> createState() => _ChannelPanelState();
}

class _ChannelPanelState extends State<_ChannelPanel> {
  final TextEditingController _searchController = TextEditingController();
  final Set<int> _expandedIds = <int>{};

  _ChannelFilter _filter = _ChannelFilter.all;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleExpanded(int id) {
    setState(() {
      if (_expandedIds.contains(id)) {
        _expandedIds.remove(id);
      } else {
        _expandedIds.add(id);
      }
    });
  }

  Future<void> _copyText(String text, String toastMessage) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) {
      return;
    }
    widget.controller.showToast(toastMessage, tone: HeroToastTone.success);
  }

  void _clearRecords() {
    _expandedIds.clear();
    widget.controller.channelCollector.clear();
    widget.controller.showToast(
      context.dockL10n.channelCleared,
      tone: HeroToastTone.info,
    );
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _filter = _ChannelFilter.all;
    });
  }

  @override
  Widget build(BuildContext context) {
    final collector = widget.controller.channelCollector;
    final colors = HeroThemeScope.of(context).colors;

    return ListenableBuilder(
      listenable: collector,
      builder: (context, _) {
        final allRecords = collector.reversedEntries;
        final counts = _computeCounts(allRecords);
        final filtered = _filterRecords(allRecords);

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
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: HeroSearchField(
                          controller: _searchController,
                          placeholder: context.dockL10n.filterChannels,
                          onChanged: (value) => setState(() => _query = value),
                        ),
                      ),
                      const SizedBox(width: HeroTokens.space2),
                      HeroButton(
                        label: context.dockL10n.clear,
                        icon: Icons.delete_outline_rounded,
                        size: HeroButtonSize.sm,
                        variant: HeroButtonVariant.danger,
                        onPressed: allRecords.isEmpty ? null : _clearRecords,
                      ),
                    ],
                  ),
                  const SizedBox(height: HeroTokens.space2),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: <Widget>[
                        _buildFilterChip(
                          filter: _ChannelFilter.all,
                          count: counts.all,
                          tone: HeroChipTone.primary,
                        ),
                        const SizedBox(width: HeroTokens.space2),
                        _buildFilterChip(
                          filter: _ChannelFilter.dartToNative,
                          count: counts.dartToNative,
                          tone: HeroChipTone.primary,
                        ),
                        const SizedBox(width: HeroTokens.space2),
                        _buildFilterChip(
                          filter: _ChannelFilter.nativeToDart,
                          count: counts.nativeToDart,
                          tone: HeroChipTone.secondary,
                        ),
                        const SizedBox(width: HeroTokens.space2),
                        _buildFilterChip(
                          filter: _ChannelFilter.errors,
                          count: counts.errors,
                          tone: HeroChipTone.danger,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(height: 1, color: colors.divider),
            Expanded(
              child: filtered.isEmpty
                  ? _ChannelEmptyState(
                      hasRecords: allRecords.isNotEmpty,
                      onResetFilters: _resetFilters,
                      onCopySnippet: _copyText,
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(HeroTokens.space3),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: HeroTokens.space2),
                      itemBuilder: (context, index) {
                        final record = filtered[index];
                        return _ChannelRecordCard(
                          record: record,
                          isExpanded: _expandedIds.contains(record.id),
                          onToggleExpand: () => _toggleExpanded(record.id),
                          onCopyText: _copyText,
                          onJsonLeafCopied: () => widget.controller.showToast(
                            context.dockL10n.valueCopied,
                            tone: HeroToastTone.success,
                          ),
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
    required _ChannelFilter filter,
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

  _ChannelCounts _computeCounts(List<ChannelMessageRecord> records) {
    var d2n = 0;
    var n2d = 0;
    var errors = 0;
    for (final record in records) {
      if (record.direction == ChannelDirection.dartToNative) {
        d2n++;
      } else {
        n2d++;
      }
      if (record.isError) {
        errors++;
      }
    }
    return _ChannelCounts(
      all: records.length,
      dartToNative: d2n,
      nativeToDart: n2d,
      errors: errors,
    );
  }

  List<ChannelMessageRecord> _filterRecords(
    List<ChannelMessageRecord> records,
  ) {
    final trimmed = _query.trim().toLowerCase();
    return records
        .where((record) {
          final matchesFilter = switch (_filter) {
            _ChannelFilter.all => true,
            _ChannelFilter.dartToNative =>
              record.direction == ChannelDirection.dartToNative,
            _ChannelFilter.nativeToDart =>
              record.direction == ChannelDirection.nativeToDart,
            _ChannelFilter.errors => record.isError,
          };
          if (!matchesFilter) {
            return false;
          }
          if (trimmed.isEmpty) {
            return true;
          }
          return record.channel.toLowerCase().contains(trimmed) ||
              record.method.toLowerCase().contains(trimmed) ||
              (record.errorMessage?.toLowerCase().contains(trimmed) ?? false);
        })
        .toList(growable: false);
  }
}

class _ChannelCounts {
  const _ChannelCounts({
    required this.all,
    required this.dartToNative,
    required this.nativeToDart,
    required this.errors,
  });

  final int all;
  final int dartToNative;
  final int nativeToDart;
  final int errors;
}

class _ChannelRecordCard extends StatelessWidget {
  const _ChannelRecordCard({
    required this.record,
    required this.isExpanded,
    required this.onToggleExpand,
    required this.onCopyText,
    required this.onJsonLeafCopied,
  });

  final ChannelMessageRecord record;
  final bool isExpanded;
  final VoidCallback onToggleExpand;
  final Future<void> Function(String text, String toastMessage) onCopyText;
  final VoidCallback onJsonLeafCopied;

  @override
  Widget build(BuildContext context) {
    final theme = HeroThemeScope.of(context);
    final colors = theme.colors;
    final isOutgoing = record.direction == ChannelDirection.dartToNative;

    return HeroCard(
      onTap: onToggleExpand,
      borderRadius: HeroTokens.radiusMd,
      borderColor: record.isError
          ? colors.danger.withValues(alpha: 0.32)
          : colors.divider,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    HeroChip(
                      label: isOutgoing
                          ? context.dockL10n.dartToNative
                          : context.dockL10n.nativeToDart,
                      tone: isOutgoing
                          ? HeroChipTone.primary
                          : HeroChipTone.secondary,
                      icon: isOutgoing
                          ? Icons.arrow_upward_rounded
                          : Icons.arrow_downward_rounded,
                      compact: true,
                    ),
                    if (record.isError)
                      HeroChip(
                        label: context.dockL10n.errorLevel.toUpperCase(),
                        tone: HeroChipTone.danger,
                        compact: true,
                      ),
                    if (record.durationMs != null)
                      Text(
                        '${record.durationMs}ms',
                        style: HeroTokens.monoStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: colors.foregroundMuted,
                        ),
                      ),
                    Text(
                      _formatTimestamp(record.timestamp),
                      style: HeroTokens.monoStyle(
                        fontSize: 11,
                        color: colors.foregroundSubtle,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                isExpanded
                    ? Icons.keyboard_arrow_down_rounded
                    : Icons.keyboard_arrow_right_rounded,
                size: 16,
                color: colors.foregroundMuted,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            record.channel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: HeroTokens.monoStyle(
              fontSize: 11,
              color: colors.foregroundMuted,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            record.method,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: HeroTokens.monoStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: record.isError ? colors.danger : colors.foreground,
            ),
          ),
          if (isExpanded) ...<Widget>[
            const SizedBox(height: HeroTokens.space2),
            Container(height: 1, color: colors.divider),
            const SizedBox(height: HeroTokens.space2),
            if (record.isError) ...<Widget>[
              _ErrorBannerCard(
                message: record.errorMessage ?? context.dockL10n.channelFailed,
                onCopy: () => onCopyText(
                  record.errorMessage ?? context.dockL10n.channelFailed,
                  context.dockL10n.copiedError,
                ),
              ),
              const SizedBox(height: HeroTokens.space2),
            ],
            _PayloadSection(
              title: context.dockL10n.arguments,
              emptyLabel: context.dockL10n.noArguments,
              payload: record.arguments,
              onCopyAll: () => onCopyText(
                _serializePayload(record.arguments),
                context.dockL10n.argumentsCopied,
              ),
              onJsonLeafCopied: onJsonLeafCopied,
            ),
            if (!record.isError || record.result != null) ...<Widget>[
              const SizedBox(height: HeroTokens.space2),
              _PayloadSection(
                title: context.dockL10n.result,
                emptyLabel: 'null (void)',
                payload: record.result,
                onCopyAll: () => onCopyText(
                  _serializePayload(record.result),
                  context.dockL10n.resultCopied,
                ),
                onJsonLeafCopied: onJsonLeafCopied,
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _ErrorBannerCard extends StatelessWidget {
  const _ErrorBannerCard({required this.message, required this.onCopy});

  final String message;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final colors = HeroThemeScope.of(context).colors;
    return GestureDetector(
      onTap: onCopy,
      behavior: HitTestBehavior.opaque,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.softTint(colors.danger),
          borderRadius: BorderRadius.circular(HeroTokens.radiusSm),
          border: Border.all(
            color: colors.danger.withValues(alpha: 0.38),
            width: 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(HeroTokens.space2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(Icons.error_outline_rounded, size: 15, color: colors.danger),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  message,
                  style: HeroTokens.monoStyle(
                    fontSize: 11,
                    color: colors.danger,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Icon(Icons.copy_rounded, size: 13, color: colors.danger),
            ],
          ),
        ),
      ),
    );
  }
}

class _PayloadSection extends StatelessWidget {
  const _PayloadSection({
    required this.title,
    required this.emptyLabel,
    required this.payload,
    required this.onCopyAll,
    required this.onJsonLeafCopied,
  });

  final String title;
  final String emptyLabel;
  final Object? payload;
  final VoidCallback onCopyAll;
  final VoidCallback onJsonLeafCopied;

  @override
  Widget build(BuildContext context) {
    final theme = HeroThemeScope.of(context);
    final colors = theme.colors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.content2,
        borderRadius: BorderRadius.circular(HeroTokens.radiusSm),
        border: Border.all(color: colors.divider, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(HeroTokens.space2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Text(
                  title,
                  style: theme.labelXs.copyWith(color: colors.foreground),
                ),
                const Spacer(),
                if (payload != null)
                  GestureDetector(
                    onTap: onCopyAll,
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.copy_rounded,
                            size: 12,
                            color: colors.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            context.dockL10n.copy,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: colors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            if (payload == null)
              Text(
                emptyLabel,
                style: HeroTokens.monoStyle(
                  fontSize: 11,
                  color: colors.foregroundSubtle,
                ),
              )
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: constraints.maxWidth,
                      ),
                      child: HeroJsonTree(
                        data: payload,
                        onCopied: (_) => onJsonLeafCopied(),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _ChannelEmptyState extends StatelessWidget {
  const _ChannelEmptyState({
    required this.hasRecords,
    required this.onResetFilters,
    required this.onCopySnippet,
  });

  final bool hasRecords;
  final VoidCallback onResetFilters;
  final Future<void> Function(String text, String toastMessage) onCopySnippet;

  static const String _traceSnippet =
      "await controller.channelCollector.traceInvoke(\n  myChannel,\n  'getData',\n  {'id': 1},\n);";
  static const String _bindingSnippet =
      'void main() {\n  DebugKitWidgetsBinding.ensureInitialized(\n    DebugKitController.instance.channelCollector,\n  );\n  runApp(const MyApp());\n}';

  @override
  Widget build(BuildContext context) {
    final theme = HeroThemeScope.of(context);
    final colors = theme.colors;

    if (hasRecords) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(HeroTokens.space5),
          child: HeroCard(
            backgroundColor: colors.content2,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  Icons.swap_horiz_rounded,
                  size: 28,
                  color: colors.foregroundSubtle,
                ),
                const SizedBox(height: HeroTokens.space2),
                Text(context.dockL10n.noChannelMatches, style: theme.titleSm),
                const SizedBox(height: HeroTokens.space1),
                Text(
                  context.dockL10n.adjustChannels,
                  textAlign: TextAlign.center,
                  style: theme.bodySm,
                ),
                const SizedBox(height: HeroTokens.space3),
                HeroButton(
                  label: context.dockL10n.resetFilters,
                  size: HeroButtonSize.sm,
                  variant: HeroButtonVariant.flat,
                  onPressed: onResetFilters,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(HeroTokens.space3),
      child: HeroCard(
        backgroundColor: colors.content2,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(Icons.swap_horiz_rounded, size: 22, color: colors.primary),
                const SizedBox(width: HeroTokens.space2),
                Expanded(
                  child: Text(
                    context.dockL10n.emptyChannels,
                    style: theme.titleSm,
                  ),
                ),
              ],
            ),
            const SizedBox(height: HeroTokens.space2),
            Text(context.dockL10n.captureChannels, style: theme.bodySm),
            const SizedBox(height: HeroTokens.space3),
            Text(
              context.dockL10n.traceChannel,
              style: theme.labelXs.copyWith(color: colors.foreground),
            ),
            const SizedBox(height: 6),
            _CodeSnippetBox(
              code: _traceSnippet,
              onTap: () =>
                  onCopySnippet(_traceSnippet, context.dockL10n.traceCopied),
            ),
            const SizedBox(height: HeroTokens.space3),
            Text(
              context.dockL10n.traceAll,
              style: theme.labelXs.copyWith(color: colors.foreground),
            ),
            const SizedBox(height: 6),
            _CodeSnippetBox(
              code: _bindingSnippet,
              onTap: () => onCopySnippet(
                _bindingSnippet,
                context.dockL10n.bindingCopied,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CodeSnippetBox extends StatelessWidget {
  const _CodeSnippetBox({required this.code, required this.onTap});

  final String code;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = HeroThemeScope.of(context).colors;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.content1,
          borderRadius: BorderRadius.circular(HeroTokens.radiusSm),
          border: Border.all(color: colors.divider, width: 1),
        ),
        child: Padding(
          padding: const EdgeInsets.all(HeroTokens.space2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Text(
                    code,
                    style: HeroTokens.monoStyle(
                      fontSize: 11,
                      color: colors.foreground,
                      height: 1.45,
                    ),
                  ),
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
        ),
      ),
    );
  }
}

String _serializePayload(Object? payload) {
  if (payload == null) {
    return 'null';
  }
  if (payload is String) {
    return payload;
  }
  try {
    return const JsonEncoder.withIndent('  ').convert(payload);
  } catch (_) {
    return payload.toString();
  }
}

String _formatTimestamp(DateTime dt) {
  final h = dt.hour.toString().padLeft(2, '0');
  final m = dt.minute.toString().padLeft(2, '0');
  final s = dt.second.toString().padLeft(2, '0');
  final ms = dt.millisecond.toString().padLeft(3, '0');
  return '$h:$m:$s.$ms';
}
