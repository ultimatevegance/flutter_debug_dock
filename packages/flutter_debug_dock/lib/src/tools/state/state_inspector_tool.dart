import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart' show Icons;

import '../../collectors/state_collector.dart';
import '../../collectors/state_snapshot.dart';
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

part 'state_details.dart';

/// Read-only, cross-framework timeline for the optional state observers.
class StateInspectorTool extends DebugTool {
  /// Creates a tool backed by the current controller's state collector.
  const StateInspectorTool();

  @override
  String get id => 'state_inspector';
  @override
  String get title => 'State Inspector';
  @override
  String get subtitle => 'Bloc, Cubit and Riverpod';
  @override
  IconData get icon => Icons.account_tree_rounded;
  @override
  DebugToolCategory get category => DebugToolCategory.logs;
  @override
  List<String> get keywords => const [
    'state',
    'bloc',
    'cubit',
    'riverpod',
    'provider',
    'diff',
    'timeline',
  ];

  @override
  Widget buildPanel(BuildContext context, DebugKitController controller) =>
      _Timeline(
        key: ObjectKey(controller.stateCollector),
        controller: controller,
      );
}

extension _RecordLabels on StateRecord {
  String activityLabel(DockLocalizations s) => switch (activity) {
    StateActivity.created => s.stateCreated,
    StateActivity.changed => s.stateChanged,
    StateActivity.event => s.stateEvent,
    StateActivity.error => s.errorLevel,
    StateActivity.disposed => s.stateDisposed,
  };

  HeroChipTone get tone => switch (source) {
    StateSource.bloc => HeroChipTone.primary,
    StateSource.cubit => HeroChipTone.warning,
    StateSource.riverpod => HeroChipTone.secondary,
  };

  String get instance => '$name #$instanceId';

  bool matches(String query, DockLocalizations strings) =>
      query.isEmpty ||
      [
        instance,
        source.label,
        activity.name,
        activityLabel(strings),
        eventType,
        errorType,
        before?.type,
        after?.type,
      ].any((v) => v?.toLowerCase().contains(query) ?? false);
}

enum _Filter {
  all,
  bloc,
  cubit,
  riverpod,
  errors;

  String label(DockLocalizations strings) => switch (this) {
    all => strings.all,
    bloc => StateSource.bloc.label,
    cubit => StateSource.cubit.label,
    riverpod => StateSource.riverpod.label,
    errors => strings.errors,
  };
  bool accepts(StateRecord record) => switch (this) {
    all => true,
    errors => record.activity == StateActivity.error,
    _ => record.source.name == name,
  };
}

final _clock = DateFormat('HH:mm:ss.SSS', 'en');

class _Timeline extends StatefulWidget {
  const _Timeline({super.key, required this.controller});
  final DebugKitController controller;

  @override
  State<_Timeline> createState() => _TimelineState();
}

class _TimelineState extends State<_Timeline> {
  final _search = TextEditingController();
  final _list = ScrollController();
  _Filter _filter = _Filter.all;
  String _query = '';
  ({int id, StateSource source})? _focus;
  StateRecord? _selected;

  @override
  void dispose() {
    _search.dispose();
    _list.dispose();
    super.dispose();
  }

  void _reset({StateRecord? instance}) {
    _search.clear();
    setState(() {
      _selected = null;
      _query = '';
      _filter = _Filter.all;
      _focus = instance == null
          ? null
          : (id: instance.instanceId, source: instance.source);
    });
    if (_list.hasClients) _list.jumpTo(0);
  }

  void _selectFilter(_Filter filter) {
    setState(() {
      _filter = filter;
      // Changing frameworks leaves the previous instance's scope. The error
      // filter still lets you investigate one instance in isolation.
      if (_focus != null &&
          filter != _Filter.all &&
          filter != _Filter.errors &&
          filter.name != _focus!.source.name) {
        _focus = null;
      }
    });
    if (_list.hasClients) _list.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final collector = widget.controller.stateCollector;
    final s = context.dockL10n;
    final theme = HeroThemeScope.of(context);
    final colors = theme.colors;
    final selected = _selected;
    if (selected != null) {
      return _StateDetails(
        record: selected,
        controller: widget.controller,
        onBack: () => setState(() => _selected = null),
        onFocus: () => _reset(instance: selected),
      );
    }

    return ListenableBuilder(
      listenable: collector,
      builder: (context, _) {
        final all = collector.reversedEntries;
        final visible = all
            .where(
              (row) =>
                  (_focus == null || row.instanceId == _focus!.id) &&
                  _filter.accepts(row) &&
                  row.matches(_query, s),
            )
            .toList(growable: false);
        final paused = collector.isPaused;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
              child: Row(
                children: [
                  Expanded(
                    child: HeroSearchField(
                      key: const Key('state_search'),
                      controller: _search,
                      placeholder: s.stateSearch,
                      onChanged: (value) {
                        setState(() => _query = value.trim().toLowerCase());
                        if (_list.hasClients) _list.jumpTo(0);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  HeroIconButton(
                    key: const Key('state_pause'),
                    icon: paused
                        ? Icons.play_arrow_rounded
                        : Icons.pause_rounded,
                    tooltip: paused ? s.resume : s.pause,
                    active: paused,
                    accentColor: colors.warning,
                    onPressed: () => collector.setPaused(!paused),
                  ),
                  const SizedBox(width: 6),
                  HeroIconButton(
                    key: const Key('state_clear'),
                    icon: Icons.delete_outline_rounded,
                    tooltip: s.clear,
                    active: all.isNotEmpty,
                    accentColor: colors.danger,
                    onPressed: all.isEmpty
                        ? null
                        : () {
                            collector.clear();
                            _reset();
                            widget.controller.showToast(s.stateCleared);
                          },
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: _list,
                key: PageStorageKey(('state_timeline', _focus?.id)),
                padding: const EdgeInsets.fromLTRB(12, 2, 12, 16),
                itemCount: visible.isEmpty ? 2 : visible.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                for (final f in _Filter.values)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 6),
                                    child: Semantics(
                                      container: true,
                                      selected: f == _filter,
                                      child: HeroChip(
                                        key: ValueKey('state_filter_${f.name}'),
                                        label: f.label(s),
                                        compact: true,
                                        tone: f != _filter
                                            ? HeroChipTone.neutral
                                            : f == _Filter.errors
                                            ? HeroChipTone.danger
                                            : HeroChipTone.primary,
                                        selected: f == _filter,
                                        variant: f == _filter
                                            ? HeroChipVariant.solid
                                            : HeroChipVariant.bordered,
                                        onTap: () => _selectFilter(f),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (paused || _focus != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: [
                                  if (paused)
                                    Semantics(
                                      container: true,
                                      child: HeroChip(
                                        label: s.paused,
                                        tone: HeroChipTone.warning,
                                        compact: true,
                                        onTap: () => collector.setPaused(false),
                                      ),
                                    ),
                                  if (_focus != null)
                                    Semantics(
                                      container: true,
                                      child: HeroChip(
                                        key: const Key('state_remove_instance'),
                                        label:
                                            '${s.stateInstance} #${_focus!.id}',
                                        icon: Icons.close_rounded,
                                        tone: HeroChipTone.secondary,
                                        variant: HeroChipVariant.solid,
                                        compact: true,
                                        onTap: () =>
                                            setState(() => _focus = null),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    );
                  }
                  if (visible.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 20,
                        horizontal: 12,
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.account_tree_outlined,
                            size: 30,
                            color: colors.foregroundMuted,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            all.isEmpty ? s.stateEmpty : s.stateNoResults,
                            style: theme.titleSm,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 6),
                          if (all.isEmpty)
                            Text(
                              s.stateConnect,
                              style: theme.bodyMd.copyWith(
                                color: colors.foregroundMuted,
                              ),
                              textAlign: TextAlign.center,
                            )
                          else
                            Semantics(
                              container: true,
                              child: HeroButton(
                                label: s.resetFilters,
                                size: HeroButtonSize.sm,
                                variant: HeroButtonVariant.solid,
                                onPressed: _reset,
                              ),
                            ),
                        ],
                      ),
                    );
                  }
                  final row = visible[index - 1];
                  return Padding(
                    key: ValueKey('state_entry_${row.id}'),
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _StateCard(
                      record: row,
                      onTap: () {
                        FocusScope.of(context).unfocus();
                        setState(() => _selected = row);
                      },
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
}

class _StateCard extends StatelessWidget {
  const _StateCard({required this.record, required this.onTap});
  final StateRecord record;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = HeroThemeScope.of(context);
    final c = t.colors;
    final isError = record.activity == StateActivity.error;
    final label = record.activityLabel(context.dockL10n);
    final info = record.eventType ?? record.errorType;
    final preview = _summary(record);
    return HeroCard(
      onTap: onTap,
      borderColor: isError ? c.danger.withValues(alpha: 0.5) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  record.instance,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.titleSm,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                _clock.format(record.timestamp),
                style: HeroTokens.monoStyle(
                  fontSize: 10,
                  color: c.foregroundMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 112),
                child: HeroChip(
                  label: record.source.label,
                  compact: true,
                  tone: record.tone,
                  variant: HeroChipVariant.dot,
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  info == null ? label : '$label · $info',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: t.bodySm.copyWith(
                    color: isError
                        ? Color.lerp(
                            c.danger,
                            c.foreground,
                            t.isDark ? .35 : .22,
                          )
                        : c.foregroundMuted,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 16,
                color: c.foregroundMuted,
              ),
            ],
          ),
          if (preview != null) ...[
            const SizedBox(height: 7),
            Text(
              preview,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: HeroTokens.monoStyle(fontSize: 12, color: c.foreground),
            ),
          ],
        ],
      ),
    );
  }

  // Keep the timeline inexpensive. Full nested diffs belong to the detail page.
  String? _summary(StateRecord record) {
    final next = record.after;
    if (next == null) return null;
    final previous = record.before;
    final fields = next.fields;
    final old = previous?.fields;
    if (fields != null && old != null) {
      for (final field in fields.entries) {
        final a = old[field.key];
        final b = field.value;
        if (a is List || b is List || a is Map || b is Map) continue;
        if (a != b && old.containsKey(field.key)) {
          return '${field.key}   $a → $b';
        }
      }
    }
    if (previous == null || previous.type == next.type) return next.type;
    return '${previous.type} → ${next.type}';
  }
}
