part of 'state_inspector_tool.dart';

class _StateDetails extends StatefulWidget {
  const _StateDetails({
    required this.record,
    required this.controller,
    required this.onBack,
    required this.onFocus,
  });
  final StateRecord record;
  final DebugKitController controller;
  final VoidCallback onBack;
  final VoidCallback onFocus;

  @override
  State<_StateDetails> createState() => _StateDetailsState();
}

class _StateDetailsState extends State<_StateDetails> {
  bool _changesOnly = false;
  late final List<StateFieldDiff> _fields = StateFieldDiff.compare(
    widget.record.before?.fields ?? const {},
    widget.record.after?.fields ?? const {},
  );

  Future<void> _copy() async {
    final json = const JsonEncoder.withIndent('  ')
        .convert(widget.record.toJson());
    await Clipboard.setData(ClipboardData(text: json));
    if (mounted) {
      widget.controller.showToast(
        context.dockL10n.stateCopied,
        tone: HeroToastTone.success,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.record;
    final t = HeroThemeScope.of(context);
    final c = t.colors;
    final s = context.dockL10n;
    final before = entry.before;
    final after = entry.after;
    final compare = before?.fields != null && after?.fields != null;
    final notices = <String>[
      if (before?.failed == true || after?.failed == true)
        s.stateFailed
      else if (after != null && after.fields == null && before?.fields == null)
        s.stateMetadata,
      if (before?.truncated == true || after?.truncated == true) s.statePartial,
      if (before == null && entry.activity == StateActivity.changed)
        s.stateNoBefore,
    ];
    final changed = compare ? _fields.where((f) => f.changed).length : 0;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: HeroButton(
                    key: const Key('state_back'),
                    icon: Icons.arrow_back_rounded,
                    label: s.stateTimeline,
                    variant: HeroButtonVariant.ghost,
                    size: HeroButtonSize.sm,
                    onPressed: widget.onBack,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              HeroIconButton(
                key: const Key('state_focus'),
                icon: Icons.filter_alt_outlined,
                tooltip: s.stateInstance,
                onPressed: widget.onFocus,
              ),
              const SizedBox(width: 6),
              HeroIconButton(
                key: const Key('state_copy'),
                icon: Icons.copy_rounded,
                tooltip: s.stateCopy,
                onPressed: _copy,
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            key: ValueKey('state_details_${entry.id}'),
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 20),
            children: [
              HeroCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        HeroChip(
                          label: entry.source.label,
                          tone: entry.tone,
                          variant: HeroChipVariant.dot,
                          compact: true,
                        ),
                        Text(entry.activityLabel(s), style: t.labelXs),
                        Text(
                          _clock.format(entry.timestamp),
                          style: HeroTokens.monoStyle(
                            fontSize: 11,
                            color: c.foregroundMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(entry.instance, style: t.titleSm),
                    if (entry.eventType case final event?)
                      Text('${s.stateEvent} · $event', style: t.bodyMd),
                    if (entry.errorType case final error?)
                      Text(
                        error,
                        style: t.bodyMd.copyWith(
                          color: Color.lerp(
                            c.danger,
                            c.foreground,
                            t.isDark ? .35 : .22,
                          ),
                        ),
                      ),
                    for (final notice in notices)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(notice, style: t.bodySm),
                      ),
                  ],
                ),
              ),
              if (compare) ...[
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Semantics(
                      container: true,
                      header: true,
                      child: Text(
                        '${s.stateDiff}  $changed/${_fields.length}',
                        style: t.titleSm,
                      ),
                    ),
                    Semantics(
                      container: true,
                      selected: _changesOnly,
                      child: HeroChip(
                        key: const Key('state_changes_only'),
                        label: s.stateChangedOnly,
                        selected: _changesOnly,
                        icon: _changesOnly ? Icons.check_rounded : null,
                        tone: _changesOnly
                            ? HeroChipTone.primary
                            : HeroChipTone.neutral,
                        variant: _changesOnly
                            ? HeroChipVariant.solid
                            : HeroChipVariant.bordered,
                        onTap: () =>
                            setState(() => _changesOnly = !_changesOnly),
                      ),
                    ),
                  ],
                ),
                if (changed == 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(s.stateNoChanges, style: t.bodySm),
                  ),
                for (final field in _fields)
                  if (!_changesOnly || field.changed) _FieldRow(field: field),
              ],
              if (before != null)
                _SnapshotCard(
                  label: s.stateBefore,
                  snapshot: before,
                  controller: widget.controller,
                ),
              if (after != null)
                _SnapshotCard(
                  label: s.stateAfter,
                  snapshot: after,
                  controller: widget.controller,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FieldRow extends StatelessWidget {
  const _FieldRow({required this.field});
  final StateFieldDiff field;

  @override
  Widget build(BuildContext context) {
    final theme = HeroThemeScope.of(context);
    final c = theme.colors;
    final s = context.dockL10n;
    final accent = Color.lerp(
      c.primary,
      c.foreground,
      theme.isDark ? .46 : .30,
    )!;
    Widget value(String label, bool exists, Object? data, bool after) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.labelXs),
        const SizedBox(height: 3),
        Text(
          exists ? jsonEncode(data) : '—',
          style: HeroTokens.monoStyle(
            color: after && field.changed ? accent : c.foreground,
            height: 1.35,
          ),
        ),
      ],
    );
    final previous = value(s.stateBefore, field.hasBefore, field.before, false);
    final next = value(s.stateAfter, field.hasAfter, field.after, true);
    return Padding(
      padding: const EdgeInsets.only(top: 7),
      child: HeroCard(
        backgroundColor: field.changed
            ? c.primary.withValues(alpha: 0.07)
            : c.content1,
        borderColor: field.changed
            ? c.primary.withValues(alpha: 0.25)
            : c.divider,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (field.changed) ...[
                  Icon(Icons.compare_arrows_rounded, size: 16, color: accent),
                  const SizedBox(width: 6),
                ],
                Expanded(child: Text(field.path, style: theme.titleSm)),
              ],
            ),
            const SizedBox(height: 8),
            LayoutBuilder(
              builder: (context, bounds) {
                if (bounds.maxWidth <
                    MediaQuery.textScalerOf(context).scale(225)) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [previous, const SizedBox(height: 8), next],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: previous),
                    const SizedBox(width: 12),
                    Expanded(child: next),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SnapshotCard extends StatelessWidget {
  const _SnapshotCard({
    required this.label,
    required this.snapshot,
    required this.controller,
  });
  final String label;
  final StateSnapshot snapshot;
  final DebugKitController controller;

  @override
  Widget build(BuildContext context) {
    final theme = HeroThemeScope.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: HeroCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('$label · ${snapshot.type}', style: theme.titleSm),
            if (snapshot.fields case final data?) ...[
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: HeroJsonTree(
                  data: data,
                  onCopied: (_) => controller.showToast(
                    context.dockL10n.valueCopied,
                    tone: HeroToastTone.success,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
