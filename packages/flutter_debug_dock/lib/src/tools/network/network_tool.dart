import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart' show Icons;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../collectors/network_collector.dart';
import '../../core/debug_kit_controller.dart';
import '../../core/debug_tool.dart';
import '../../theme/hero_color_scheme.dart';
import '../../theme/hero_theme.dart';
import '../../theme/hero_tokens.dart';
import '../../ui/confirm_action.dart';
import '../../ui/hero_button.dart';
import '../../ui/hero_chip.dart';
import '../../ui/hero_json_tree.dart';
import '../../ui/hero_search_field.dart';
import '../../ui/hero_surface.dart';
import '../../ui/hero_tabs.dart';
import '../../ui/hero_toast.dart';

/// Diagnostic sheet panel for inspecting HTTP traffic, JSON payloads, cURL
/// commands, and request replay.
class NetworkTool extends DebugTool {
  /// Creates a [NetworkTool], optionally wired to [badgeListenable].
  const NetworkTool({this.badgeListenable});

  @override
  final ValueListenable<DebugBadge?>? badgeListenable;

  @override
  String get id => 'network';

  @override
  String get title => 'Network';

  @override
  String get subtitle => 'HTTP, JSON and cURL';

  @override
  IconData get icon => Icons.wifi_tethering_rounded;

  @override
  DebugToolCategory get category => DebugToolCategory.network;

  @override
  List<String> get keywords => const <String>[
    'http',
    'network',
    'dio',
    'api',
    'curl',
    'json',
    'replay',
  ];

  @override
  void onOpen(DebugKitController controller) {
    controller.networkCollector.markFailuresRead();
  }

  @override
  Widget buildPanel(BuildContext context, DebugKitController controller) {
    return _NetworkPanel(controller: controller);
  }
}

enum _NetworkFilterTab { all, success, failures, pending }

enum _NetworkDetailTab { overview, headers, request, response }

class _NetworkPanel extends StatefulWidget {
  const _NetworkPanel({required this.controller});

  final DebugKitController controller;

  @override
  State<_NetworkPanel> createState() => _NetworkPanelState();
}

class _NetworkPanelState extends State<_NetworkPanel> {
  final TextEditingController _searchController = TextEditingController();

  _NetworkFilterTab _activeTab = _NetworkFilterTab.all;
  _NetworkDetailTab _detailTab = _NetworkDetailTab.overview;
  String _query = '';
  String? _selectedRecordId;
  bool _isReplaying = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _copyText(String text, String toastMessage) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) {
      return;
    }
    widget.controller.showToast(toastMessage, tone: HeroToastTone.success);
  }

  Future<void> _replayRecord(HttpTransactionRecord record) async {
    if (_isReplaying || !record.canReplay) {
      return;
    }
    setState(() => _isReplaying = true);
    try {
      await widget.controller.networkCollector.replay(record);
      if (!mounted) {
        return;
      }
      widget.controller.showToast(
        'Replayed ${record.method} ${record.uri.path.isEmpty ? '/' : record.uri.path}',
        tone: HeroToastTone.success,
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      widget.controller.showToast(
        'Replay failed. Check the new network entry.',
        tone: HeroToastTone.danger,
      );
    } finally {
      if (mounted) {
        setState(() => _isReplaying = false);
      }
    }
  }

  void _clearRecords() {
    setState(() => _selectedRecordId = null);
    widget.controller.networkCollector.clear();
    widget.controller.showToast(
      'Network history cleared',
      tone: HeroToastTone.info,
    );
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _activeTab = _NetworkFilterTab.all;
    });
  }

  @override
  Widget build(BuildContext context) {
    final collector = widget.controller.networkCollector;

    return ListenableBuilder(
      listenable: collector,
      builder: (context, _) {
        final reversedRecords = collector.reversedEntries;
        final selectedRecord = _selectedRecordId == null
            ? null
            : _findRecordById(reversedRecords, _selectedRecordId!);

        if (selectedRecord != null) {
          return _NetworkDetailView(
            record: selectedRecord,
            activeTab: _detailTab,
            isReplaying: _isReplaying,
            onBack: () => setState(() => _selectedRecordId = null),
            onTabChanged: (tab) => setState(() => _detailTab = tab),
            onCopyCurl: () => _copyText(
              selectedRecord.toCurlCommand(),
              'cURL command copied',
            ),
            onReplay: () => _replayRecord(selectedRecord),
            onCopyText: _copyText,
            onJsonLeafCopied: (_) {
              widget.controller.showToast(
                'Copied value to clipboard',
                tone: HeroToastTone.success,
              );
            },
          );
        }

        final filtered = _filterRecords(reversedRecords);
        final stats = _computeStats(reversedRecords);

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
                  HeroTabs<_NetworkFilterTab>(
                    items: const <HeroTabItem<_NetworkFilterTab>>[
                      HeroTabItem<_NetworkFilterTab>(
                        value: _NetworkFilterTab.all,
                        label: 'All',
                      ),
                      HeroTabItem<_NetworkFilterTab>(
                        value: _NetworkFilterTab.success,
                        label: '2xx',
                      ),
                      HeroTabItem<_NetworkFilterTab>(
                        value: _NetworkFilterTab.failures,
                        label: '4xx/5xx',
                      ),
                      HeroTabItem<_NetworkFilterTab>(
                        value: _NetworkFilterTab.pending,
                        label: 'Pending',
                      ),
                    ],
                    selectedValue: _activeTab,
                    onChanged: (tab) => setState(() => _activeTab = tab),
                  ),
                  const SizedBox(height: HeroTokens.space2),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: HeroSearchField(
                          controller: _searchController,
                          placeholder: 'Filter URL, method or status...',
                          onChanged: (value) => setState(() => _query = value),
                        ),
                      ),
                      const SizedBox(width: HeroTokens.space2),
                      HeroButton(
                        label: 'Clear',
                        icon: Icons.delete_outline_rounded,
                        size: HeroButtonSize.sm,
                        variant: HeroButtonVariant.danger,
                        onPressed: reversedRecords.isEmpty
                            ? null
                            : _clearRecords,
                      ),
                    ],
                  ),
                  const SizedBox(height: HeroTokens.space2),
                  _NetworkStatsStrip(stats: stats),
                ],
              ),
            ),
            Container(
              height: 1,
              color: HeroThemeScope.of(context).colors.divider,
            ),
            Expanded(
              child: filtered.isEmpty
                  ? _NetworkEmptyState(
                      hasRecords: reversedRecords.isNotEmpty,
                      onResetFilters: _resetFilters,
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(HeroTokens.space3),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: HeroTokens.space2),
                      itemBuilder: (context, index) {
                        final record = filtered[index];
                        return _TransactionCard(
                          record: record,
                          onTap: () => setState(() {
                            _selectedRecordId = record.id;
                            _detailTab = _NetworkDetailTab.overview;
                          }),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  HttpTransactionRecord? _findRecordById(
    List<HttpTransactionRecord> records,
    String id,
  ) {
    for (final record in records) {
      if (record.id == id) {
        return record;
      }
    }
    return null;
  }

  List<HttpTransactionRecord> _filterRecords(
    List<HttpTransactionRecord> records,
  ) {
    final trimmed = _query.trim().toLowerCase();
    return records
        .where((record) {
          final matchesTab = switch (_activeTab) {
            _NetworkFilterTab.all => true,
            _NetworkFilterTab.success =>
              record.state == HttpTransactionState.completed &&
                  record.statusCode != null &&
                  record.statusCode! >= 200 &&
                  record.statusCode! < 300,
            _NetworkFilterTab.failures => record.isFailure,
            _NetworkFilterTab.pending =>
              record.state == HttpTransactionState.pending,
          };
          if (!matchesTab) {
            return false;
          }
          if (trimmed.isEmpty) {
            return true;
          }
          return record.uri.toString().toLowerCase().contains(trimmed) ||
              record.method.toLowerCase().contains(trimmed) ||
              (record.statusCode?.toString().contains(trimmed) ?? false) ||
              record.state.name.toLowerCase().contains(trimmed) ||
              (record.error?.toLowerCase().contains(trimmed) ?? false);
        })
        .toList(growable: false);
  }

  _NetworkStats _computeStats(List<HttpTransactionRecord> records) {
    var failures = 0;
    var latencySum = 0;
    var latencyCount = 0;
    for (final record in records) {
      if (record.isFailure) {
        failures++;
      }
      if (record.durationMs != null) {
        latencySum += record.durationMs!;
        latencyCount++;
      }
    }
    final avgMs = latencyCount == 0 ? 0 : (latencySum / latencyCount).round();
    return _NetworkStats(
      total: records.length,
      failures: failures,
      avgLatencyMs: avgMs,
    );
  }
}

class _NetworkStats {
  const _NetworkStats({
    required this.total,
    required this.failures,
    required this.avgLatencyMs,
  });

  final int total;
  final int failures;
  final int avgLatencyMs;
}

class _NetworkStatsStrip extends StatelessWidget {
  const _NetworkStatsStrip({required this.stats});

  final _NetworkStats stats;

  @override
  Widget build(BuildContext context) {
    final theme = HeroThemeScope.of(context);
    final colors = theme.colors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.content2,
        borderRadius: BorderRadius.circular(HeroTokens.radiusMd),
        border: Border.all(color: colors.divider, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: HeroTokens.space3,
          vertical: HeroTokens.space2,
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: _StatItem(
                label: 'Requests',
                value: '${stats.total}',
                valueColor: colors.foreground,
              ),
            ),
            Container(width: 1, height: 22, color: colors.divider),
            Expanded(
              child: _StatItem(
                label: 'Failures',
                value: '${stats.failures}',
                valueColor: stats.failures > 0
                    ? colors.danger
                    : colors.foreground,
              ),
            ),
            Container(width: 1, height: 22, color: colors.divider),
            Expanded(
              child: _StatItem(
                label: 'Avg Latency',
                value: '${stats.avgLatencyMs}ms',
                valueColor: colors.foreground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = HeroThemeScope.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: HeroTokens.monoStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: valueColor,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.labelXs,
        ),
      ],
    );
  }
}

class _TransactionSummary extends StatelessWidget {
  const _TransactionSummary({required this.record, required this.showSize});

  final HttpTransactionRecord record;
  final bool showSize;

  @override
  Widget build(BuildContext context) {
    final colors = HeroThemeScope.of(context).colors;
    final status = _statusPresentation(record);
    final duration = record.durationMs;
    final bytes = record.responseSizeBytes > 0
        ? record.responseSizeBytes
        : record.requestSizeBytes;

    // Keep the badges together and let the measurements move to a new line.
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: HeroTokens.space2,
      runSpacing: HeroTokens.space1,
      children: <Widget>[
        Wrap(
          spacing: 6,
          runSpacing: HeroTokens.space1,
          children: <Widget>[
            HeroChip(
              label: record.method,
              tone: _methodTone(record.method),
              compact: true,
            ),
            HeroChip(label: status.label, tone: status.tone, compact: true),
          ],
        ),
        Wrap(
          spacing: HeroTokens.space2,
          runSpacing: HeroTokens.space1,
          children: <Widget>[
            Text(
              duration == null
                  ? (showSize ? '...' : 'Pending')
                  : (showSize ? '${duration}ms' : '$duration ms'),
              style: HeroTokens.monoStyle(
                fontSize: showSize ? 11 : 12,
                fontWeight: FontWeight.w600,
                color: colors.foregroundMuted,
              ),
            ),
            if (showSize)
              Text(
                _formatBytes(bytes),
                style: HeroTokens.monoStyle(
                  fontSize: 11,
                  color: colors.foregroundSubtle,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _TransactionCard extends StatelessWidget {
  const _TransactionCard({required this.record, required this.onTap});

  final HttpTransactionRecord record;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = HeroThemeScope.of(context);
    final colors = theme.colors;
    final displayPath = record.uri.path.isEmpty ? '/' : record.uri.path;
    final hostText = record.uri.hasAuthority
        ? record.uri.host
        : record.uri.toString();

    return HeroCard(
      onTap: onTap,
      borderRadius: HeroTokens.radiusMd,
      borderColor: record.isFailure
          ? colors.danger.withValues(alpha: 0.28)
          : colors.divider,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _TransactionSummary(record: record, showSize: true),
          const SizedBox(height: 6),
          Text(
            displayPath,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.titleSm,
          ),
          const SizedBox(height: 2),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  hostText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.bodySm,
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                size: 16,
                color: colors.foregroundSubtle,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NetworkDetailView extends StatelessWidget {
  const _NetworkDetailView({
    required this.record,
    required this.activeTab,
    required this.isReplaying,
    required this.onBack,
    required this.onTabChanged,
    required this.onCopyCurl,
    required this.onReplay,
    required this.onCopyText,
    required this.onJsonLeafCopied,
  });

  final HttpTransactionRecord record;
  final _NetworkDetailTab activeTab;
  final bool isReplaying;
  final VoidCallback onBack;
  final ValueChanged<_NetworkDetailTab> onTabChanged;
  final VoidCallback onCopyCurl;
  final VoidCallback onReplay;
  final Future<void> Function(String text, String toastMessage) onCopyText;
  final ValueChanged<String> onJsonLeafCopied;

  @override
  Widget build(BuildContext context) {
    final colors = HeroThemeScope.of(context).colors;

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
          child: Row(
            children: <Widget>[
              HeroIconButton(
                icon: Icons.arrow_back_rounded,
                size: 32,
                iconSize: 17,
                tooltip: 'Back to transaction list',
                onPressed: onBack,
              ),
              const SizedBox(width: HeroTokens.space2),
              Expanded(
                child: _TransactionSummary(record: record, showSize: false),
              ),
            ],
          ),
        ),
        // Keep Back and the tab selector reachable even on a half-height sheet.
        // Scrolling the body first moves the URL and replay actions out of view.
        Expanded(
          child: CustomScrollView(
            primary: false,
            slivers: [
              SliverToBoxAdapter(child: _buildRequestActions(colors)),
              SliverLayoutBuilder(
                builder: (context, constraints) => PinnedHeaderSliver(
                  child: _buildTabs(colors, (tab) {
                    if (tab == activeTab) return;
                    // A new tab starts at the top of its content. Leave any
                    // URL and actions already visible in the same position.
                    if (constraints.scrollOffset > 0) {
                      final position = Scrollable.of(context).position;
                      position.jumpTo(
                        position.pixels - constraints.scrollOffset,
                      );
                    }
                    onTabChanged(tab);
                  }),
                ),
              ),
              SliverToBoxAdapter(
                child: KeyedSubtree(
                  key: ValueKey(activeTab),
                  child: _buildTab(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTabs(
    HeroColorScheme colors,
    ValueChanged<_NetworkDetailTab> onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: HeroTokens.space3,
        vertical: HeroTokens.space2,
      ),
      decoration: BoxDecoration(
        color: colors.glassSurface.withValues(alpha: 1),
        border: Border(bottom: BorderSide(color: colors.divider)),
      ),
      child: HeroTabs<_NetworkDetailTab>(
        items: const <HeroTabItem<_NetworkDetailTab>>[
          HeroTabItem<_NetworkDetailTab>(
            value: _NetworkDetailTab.overview,
            label: 'Overview',
          ),
          HeroTabItem<_NetworkDetailTab>(
            value: _NetworkDetailTab.headers,
            label: 'Headers',
          ),
          HeroTabItem<_NetworkDetailTab>(
            value: _NetworkDetailTab.request,
            label: 'Request',
          ),
          HeroTabItem<_NetworkDetailTab>(
            value: _NetworkDetailTab.response,
            label: 'Response',
          ),
        ],
        selectedValue: activeTab,
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildRequestActions(HeroColorScheme colors) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: HeroTokens.space3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            record.uri.toString(),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: HeroTokens.monoStyle(
              fontSize: 12,
              color: colors.foreground,
              height: 1.35,
            ),
          ),
          const SizedBox(height: HeroTokens.space2),
          Row(
            children: <Widget>[
              Expanded(
                child: HeroButton(
                  label: 'Copy cURL',
                  icon: Icons.terminal_rounded,
                  size: HeroButtonSize.sm,
                  variant: HeroButtonVariant.flat,
                  isFullWidth: true,
                  onPressed: onCopyCurl,
                ),
              ),
              const SizedBox(width: HeroTokens.space2),
              Expanded(
                child: ConfirmAction(
                  key: ValueKey(record.id),
                  prompt:
                      'Send ${record.method} ${record.uri.path} again? This will send a real request and may repeat changes on the server.',
                  label: 'Send again',
                  onConfirm: isReplaying || !record.canReplay ? null : onReplay,
                  builder: (open) => HeroButton(
                    label: isReplaying ? 'Replaying...' : 'Replay',
                    icon: Icons.replay_rounded,
                    size: HeroButtonSize.sm,
                    variant: HeroButtonVariant.solid,
                    isFullWidth: true,
                    onPressed: open,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTab() => switch (activeTab) {
    _NetworkDetailTab.overview => _OverviewTab(
      record: record,
      onCopyText: onCopyText,
    ),
    _NetworkDetailTab.headers => _HeadersTab(
      record: record,
      onCopyText: onCopyText,
    ),
    _NetworkDetailTab.request => _PayloadTab(
      title: 'Request Body',
      emptyLabel: 'No request body',
      body: record.requestBody,
      byteCount: record.requestSizeBytes,
      onCopyText: onCopyText,
      onJsonLeafCopied: onJsonLeafCopied,
    ),
    _NetworkDetailTab.response => _PayloadTab(
      title: 'Response Body',
      emptyLabel: 'No response body',
      body: record.responseBody,
      byteCount: record.responseSizeBytes,
      onCopyText: onCopyText,
      onJsonLeafCopied: onJsonLeafCopied,
    ),
  };
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({required this.record, required this.onCopyText});

  final HttpTransactionRecord record;
  final Future<void> Function(String text, String toastMessage) onCopyText;

  @override
  Widget build(BuildContext context) {
    final theme = HeroThemeScope.of(context);
    final colors = theme.colors;
    final statusColor = _statusColor(record, colors);
    final duration = record.durationMs;
    final latencyRatio = duration == null
        ? 0.35
        : (duration / 1000.0).clamp(0.06, 1.0);
    final totalBytes = record.requestSizeBytes + record.responseSizeBytes;
    final reqFraction = totalBytes == 0
        ? 0.5
        : (record.requestSizeBytes / totalBytes).clamp(0.05, 0.95);
    final queryParams = record.uri.queryParametersAll;

    return Padding(
      padding: const EdgeInsets.all(HeroTokens.space3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          HeroCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 8,
                  runSpacing: 4,
                  children: <Widget>[
                    Text('Timing and size', style: theme.titleSm),
                    Text(
                      duration != null ? '$duration ms' : 'In flight',
                      style: HeroTokens.monoStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: HeroTokens.space2),
                ClipRRect(
                  borderRadius: BorderRadius.circular(HeroTokens.radiusPill),
                  child: Container(
                    height: 8,
                    width: double.infinity,
                    color: colors.content3,
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: latencyRatio,
                      heightFactor: 1.0,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: statusColor,
                          borderRadius: BorderRadius.circular(
                            HeroTokens.radiusPill,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: HeroTokens.space3),
                _KeyValueRow(
                  label: 'Started',
                  value: _formatTimestamp(record.startTime),
                  monospace: true,
                ),
                const SizedBox(height: 4),
                _KeyValueRow(
                  label: 'Completed',
                  value: record.endTime != null
                      ? _formatTimestamp(record.endTime!)
                      : 'Pending',
                  monospace: true,
                ),
                const SizedBox(height: HeroTokens.space2),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: HeroTokens.space2,
                  runSpacing: HeroTokens.space1,
                  children: <Widget>[
                    Text(
                      '↑ ${_formatBytes(record.requestSizeBytes)}',
                      style: HeroTokens.monoStyle(
                        fontSize: 11,
                        color: colors.primary,
                      ),
                    ),
                    Text(
                      '↓ ${_formatBytes(record.responseSizeBytes)}',
                      style: HeroTokens.monoStyle(
                        fontSize: 11,
                        color: colors.secondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: HeroTokens.space1),
                ClipRRect(
                  borderRadius: BorderRadius.circular(HeroTokens.radiusPill),
                  child: SizedBox(
                    height: 6,
                    child: totalBytes == 0
                        ? ColoredBox(color: colors.content3)
                        : Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              Expanded(
                                flex: math.max(1, (reqFraction * 100).round()),
                                child: ColoredBox(color: colors.primary),
                              ),
                              Expanded(
                                flex: math.max(
                                  1,
                                  ((1.0 - reqFraction) * 100).round(),
                                ),
                                child: ColoredBox(color: colors.secondary),
                              ),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: HeroTokens.space2),
          HeroCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: HeroTokens.space2,
                  runSpacing: HeroTokens.space1,
                  children: <Widget>[
                    Text('Status & Details', style: theme.titleSm),
                    HeroButton(
                      label: 'Copy URL',
                      icon: Icons.copy_rounded,
                      size: HeroButtonSize.sm,
                      variant: HeroButtonVariant.ghost,
                      onPressed: () =>
                          onCopyText(record.uri.toString(), 'URL copied'),
                    ),
                  ],
                ),
                const SizedBox(height: HeroTokens.space1),
                _KeyValueRow(
                  label: 'State',
                  value: record.state.name.toUpperCase(),
                  monospace: true,
                ),
                const SizedBox(height: 4),
                _KeyValueRow(
                  label: 'Status Code',
                  value: record.statusCode?.toString() ?? '—',
                  monospace: true,
                ),
                const SizedBox(height: 4),
                _KeyValueRow(
                  label: 'Host',
                  value: record.uri.host.isEmpty ? '—' : record.uri.host,
                  monospace: true,
                ),
                const SizedBox(height: 4),
                _KeyValueRow(
                  label: 'Path',
                  value: record.uri.path.isEmpty ? '/' : record.uri.path,
                  monospace: true,
                ),
                if (record.error != null &&
                    record.error!.isNotEmpty) ...<Widget>[
                  const SizedBox(height: HeroTokens.space2),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.softTint(colors.danger),
                      borderRadius: BorderRadius.circular(HeroTokens.radiusSm),
                      border: Border.all(
                        color: colors.danger.withValues(alpha: 0.35),
                        width: 1,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(HeroTokens.space2),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Icon(
                            Icons.error_outline_rounded,
                            size: 15,
                            color: colors.danger,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              record.error!,
                              style: HeroTokens.monoStyle(
                                fontSize: 11,
                                color: colors.danger,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: HeroTokens.space2),
          HeroCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Query Parameters (${queryParams.length})',
                  style: theme.titleSm,
                ),
                const SizedBox(height: HeroTokens.space2),
                if (queryParams.isEmpty)
                  Text('No query parameters', style: theme.bodySm)
                else
                  for (final entry in queryParams.entries) ...<Widget>[
                    GestureDetector(
                      onTap: () => onCopyText(
                        '${entry.key}=${entry.value.join(',')}',
                        'Copied ${entry.key}',
                      ),
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: _KeyValueRow(
                          label: entry.key,
                          value: entry.value.join(', '),
                          monospace: true,
                        ),
                      ),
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

class _HeadersTab extends StatelessWidget {
  const _HeadersTab({required this.record, required this.onCopyText});

  final HttpTransactionRecord record;
  final Future<void> Function(String text, String toastMessage) onCopyText;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(HeroTokens.space3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _HeadersCard(
            title: 'Request Headers',
            headers: record.requestHeaders,
            onCopyAll: () => onCopyText(
              _formatHeaders(record.requestHeaders),
              'Request headers copied',
            ),
            onCopySingle: (k, v) => onCopyText('$k: $v', 'Copied header $k'),
          ),
          const SizedBox(height: HeroTokens.space2),
          _HeadersCard(
            title: 'Response Headers',
            headers: record.responseHeaders,
            onCopyAll: () => onCopyText(
              _formatHeaders(record.responseHeaders),
              'Response headers copied',
            ),
            onCopySingle: (k, v) => onCopyText('$k: $v', 'Copied header $k'),
          ),
        ],
      ),
    );
  }

  String _formatHeaders(Map<String, List<String>> headers) {
    return headers.entries
        .map((e) => '${e.key}: ${e.value.join(', ')}')
        .join('\n');
  }
}

class _HeadersCard extends StatelessWidget {
  const _HeadersCard({
    required this.title,
    required this.headers,
    required this.onCopyAll,
    required this.onCopySingle,
  });

  final String title;
  final Map<String, List<String>> headers;
  final VoidCallback onCopyAll;
  final void Function(String key, String value) onCopySingle;

  @override
  Widget build(BuildContext context) {
    final theme = HeroThemeScope.of(context);

    return HeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text('$title (${headers.length})', style: theme.titleSm),
              ),
              if (headers.isNotEmpty)
                HeroButton(
                  label: 'Copy',
                  icon: Icons.copy_rounded,
                  size: HeroButtonSize.sm,
                  variant: HeroButtonVariant.flat,
                  onPressed: onCopyAll,
                ),
            ],
          ),
          const SizedBox(height: HeroTokens.space2),
          if (headers.isEmpty)
            Text('None', style: theme.bodySm)
          else
            for (final entry in headers.entries)
              GestureDetector(
                onTap: () => onCopySingle(entry.key, entry.value.join(', ')),
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: _KeyValueRow(
                    label: entry.key,
                    value: entry.value.join(', '),
                    monospace: true,
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class _PayloadTab extends StatelessWidget {
  const _PayloadTab({
    required this.title,
    required this.emptyLabel,
    required this.body,
    required this.byteCount,
    required this.onCopyText,
    required this.onJsonLeafCopied,
  });

  final String title;
  final String emptyLabel;
  final String? body;
  final int byteCount;
  final Future<void> Function(String text, String toastMessage) onCopyText;
  final ValueChanged<String> onJsonLeafCopied;

  @override
  Widget build(BuildContext context) {
    final theme = HeroThemeScope.of(context);
    final colors = theme.colors;
    final raw = body;

    if (raw == null || raw.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(HeroTokens.space5),
          child: HeroCard(
            backgroundColor: colors.content2,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  Icons.data_object_rounded,
                  size: 26,
                  color: colors.foregroundSubtle,
                ),
                const SizedBox(height: HeroTokens.space2),
                Text(emptyLabel, style: theme.bodyMd),
              ],
            ),
          ),
        ),
      );
    }

    final decodedJson = _tryParseJson(raw);
    final isJson = decodedJson != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(
            HeroTokens.space3,
            HeroTokens.space2,
            HeroTokens.space3,
            0,
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.titleSm,
                    ),
                    HeroChip(
                      label: isJson ? 'JSON' : 'TEXT',
                      tone: isJson
                          ? HeroChipTone.primary
                          : HeroChipTone.neutral,
                      compact: true,
                    ),
                    Text(
                      _formatBytes(byteCount > 0 ? byteCount : raw.length),
                      style: HeroTokens.monoStyle(
                        fontSize: 11,
                        color: colors.foregroundMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: HeroTokens.space2),
              HeroButton(
                label: 'Copy Raw',
                icon: Icons.copy_rounded,
                size: HeroButtonSize.sm,
                variant: HeroButtonVariant.flat,
                onPressed: () => onCopyText(raw, 'Raw payload copied'),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(HeroTokens.space3),
          child: HeroCard(
            backgroundColor: colors.content2,
            child: isJson
                ? LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minWidth: constraints.maxWidth,
                          ),
                          child: HeroJsonTree(
                            data: decodedJson,
                            onCopied: onJsonLeafCopied,
                          ),
                        ),
                      );
                    },
                  )
                : Text(
                    raw,
                    style: HeroTokens.monoStyle(
                      fontSize: 12,
                      color: colors.foreground,
                      height: 1.45,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Object? _tryParseJson(String raw) {
    final trimmed = raw.trim();
    if (!trimmed.startsWith('{') && !trimmed.startsWith('[')) {
      return null;
    }
    try {
      final decoded = jsonDecode(trimmed);
      if (decoded is Map || decoded is List) {
        return decoded;
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}

class _KeyValueRow extends StatelessWidget {
  const _KeyValueRow({
    required this.label,
    required this.value,
    this.monospace = false,
  });

  final String label;
  final String value;
  final bool monospace;

  @override
  Widget build(BuildContext context) {
    final theme = HeroThemeScope.of(context);
    final colors = theme.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 108,
          child: Text(
            label,
            style: monospace
                ? HeroTokens.monoStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: colors.foregroundMuted,
                  )
                : theme.bodySm,
          ),
        ),
        const SizedBox(width: HeroTokens.space2),
        Expanded(
          child: Text(
            value,
            style: monospace
                ? HeroTokens.monoStyle(
                    fontSize: 11,
                    color: colors.foreground,
                    height: 1.35,
                  )
                : theme.bodySm.copyWith(color: colors.foreground),
          ),
        ),
      ],
    );
  }
}

class _NetworkEmptyState extends StatelessWidget {
  const _NetworkEmptyState({
    required this.hasRecords,
    required this.onResetFilters,
  });

  final bool hasRecords;
  final VoidCallback onResetFilters;

  @override
  Widget build(BuildContext context) {
    final theme = HeroThemeScope.of(context);
    final colors = theme.colors;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(HeroTokens.space5),
        child: HeroCard(
          backgroundColor: colors.content2,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.wifi_tethering_rounded,
                size: 28,
                color: colors.foregroundSubtle,
              ),
              const SizedBox(height: HeroTokens.space2),
              Text(
                hasRecords ? 'No matching requests' : 'No HTTP traffic yet',
                style: theme.titleSm,
              ),
              const SizedBox(height: HeroTokens.space1),
              Text(
                hasRecords ? 'Adjust the status filter tab or search query.' : 'Make a request with HttpClient or your connected Dio client.',
                textAlign: TextAlign.center,
                style: theme.bodySm,
              ),
              if (hasRecords) ...<Widget>[
                const SizedBox(height: HeroTokens.space3),
                HeroButton(
                  label: 'Reset Filters',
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

class _StatusPresentation {
  const _StatusPresentation({required this.label, required this.tone});

  final String label;
  final HeroChipTone tone;
}

_StatusPresentation _statusPresentation(HttpTransactionRecord record) {
  if (record.state == HttpTransactionState.pending) {
    return const _StatusPresentation(
      label: 'PENDING',
      tone: HeroChipTone.primary,
    );
  }
  final code = record.statusCode;
  if (code != null) {
    if (code >= 200 && code < 300) {
      return _StatusPresentation(label: '$code', tone: HeroChipTone.success);
    }
    if (code >= 400 && code < 500) {
      return _StatusPresentation(label: '$code', tone: HeroChipTone.warning);
    }
    if (code >= 500) {
      return _StatusPresentation(label: '$code', tone: HeroChipTone.danger);
    }
    return _StatusPresentation(
      label: '$code',
      tone: record.state == HttpTransactionState.failed
          ? HeroChipTone.danger
          : HeroChipTone.neutral,
    );
  }
  return const _StatusPresentation(label: 'FAILED', tone: HeroChipTone.danger);
}

Color _statusColor(HttpTransactionRecord record, HeroColorScheme colors) {
  final presentation = _statusPresentation(record);
  return switch (presentation.tone) {
    HeroChipTone.neutral => colors.foregroundMuted,
    HeroChipTone.primary => colors.primary,
    HeroChipTone.secondary => colors.secondary,
    HeroChipTone.success => colors.success,
    HeroChipTone.warning => colors.warning,
    HeroChipTone.danger => colors.danger,
  };
}

HeroChipTone _methodTone(String method) {
  return switch (method.toUpperCase()) {
    'GET' => HeroChipTone.primary,
    'POST' => HeroChipTone.success,
    'PUT' || 'PATCH' => HeroChipTone.warning,
    'DELETE' => HeroChipTone.danger,
    _ => HeroChipTone.secondary,
  };
}

String _formatBytes(int bytes) {
  if (bytes < 1024) {
    return '$bytes B';
  }
  final kb = bytes / 1024;
  return '${kb.toStringAsFixed(1)} KB';
}

String _formatTimestamp(DateTime dt) {
  final h = dt.hour.toString().padLeft(2, '0');
  final m = dt.minute.toString().padLeft(2, '0');
  final s = dt.second.toString().padLeft(2, '0');
  final ms = dt.millisecond.toString().padLeft(3, '0');
  return '$h:$m:$s.$ms';
}
