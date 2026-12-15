import 'package:material_ui/material_ui.dart' show Icons;
import 'package:flutter/widgets.dart';

import '../core/debug_kit_controller.dart';
import '../core/debug_quick_action.dart';
import '../core/debug_tool.dart';
import '../theme/hero_color_scheme.dart';
import '../theme/hero_theme.dart';
import '../theme/hero_tokens.dart';
import '../ui/hero_button.dart';
import '../ui/hero_chip.dart';
import '../ui/hero_pressable.dart';
import '../ui/hero_search_field.dart';
import '../ui/hero_snap_sheet.dart';
import '../ui/hero_surface.dart';
import '../ui/hero_tabs.dart';
import '../ui/hero_toast.dart';

/// HeroUI multi-detent bottom sheet serving as the DebugKit tool launcher
/// and active panel container.
class DebugDockSheet extends StatefulWidget {
  /// Creates a [DebugDockSheet].
  const DebugDockSheet({super.key, required this.controller});

  /// Central DebugKit controller.
  final DebugKitController controller;

  @override
  State<DebugDockSheet> createState() => _DebugDockSheetState();
}

class _DebugDockSheetState extends State<DebugDockSheet> {
  final TextEditingController _searchController = TextEditingController();
  DebugToolCategory _selectedCategory = DebugToolCategory.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (BuildContext context, _) {
        final activeTool = widget.controller.activeSheetTool;

        return HeroSnapSheet(
          onDismiss: widget.controller.closeDock,
          header: _buildHeader(context, activeTool),
          body: activeTool != null
              ? KeyedSubtree(
                  key: ValueKey<String>(activeTool.id),
                  child: activeTool.buildPanel(context, widget.controller),
                )
              : _buildLauncherBody(context),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, DebugTool? activeTool) {
    final theme = HeroThemeScope.of(context);
    final colors = theme.colors;
    final controller = widget.controller;

    if (activeTool != null) {
      final isPinned = controller.isToolPinned(activeTool.id);
      return Row(
        children: <Widget>[
          HeroIconButton(
            icon: Icons.arrow_back_rounded,
            tooltip: 'Back to tools',
            onPressed: controller.closeActiveSheetTool,
          ),
          const SizedBox(width: HeroTokens.space2),
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: colors.softTint(
                _accentForCategory(activeTool.category, colors),
              ),
              borderRadius: BorderRadius.circular(HeroTokens.radiusSm),
            ),
            alignment: Alignment.center,
            child: Icon(
              activeTool.icon,
              size: 16,
              color: _accentForCategory(activeTool.category, colors),
            ),
          ),
          const SizedBox(width: HeroTokens.space2),
          Expanded(
            child: Text(
              activeTool.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.titleLg,
            ),
          ),
          HeroIconButton(
            icon: isPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
            active: isPinned,
            tooltip: isPinned ? 'Unpin tool' : 'Pin tool',
            onPressed: () => controller.togglePinTool(activeTool.id),
          ),
          const SizedBox(width: HeroTokens.space2),
          HeroIconButton(
            icon: Icons.close_rounded,
            tooltip: 'Close Debug Dock',
            onPressed: controller.closeDock,
          ),
        ],
      );
    }

    final selectedEnv = controller.selectedEnvironment;

    return Row(
      children: <Widget>[
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: colors.softTint(colors.primary),
            borderRadius: BorderRadius.circular(HeroTokens.radiusSm),
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.bug_report_rounded,
            size: 16,
            color: colors.primary,
          ),
        ),
        const SizedBox(width: HeroTokens.space2),
        Expanded(
          child: Wrap(
            spacing: HeroTokens.space2,
            runSpacing: HeroTokens.space1,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Debug Dock', style: theme.titleLg),
              if (selectedEnv != null)
                HeroChip(
                  label: selectedEnv.name,
                  tone: HeroChipTone.primary,
                  variant: HeroChipVariant.dot,
                  compact: true,
                  onTap: () {
                    final systemTool = controller.tools.where(
                      (DebugTool t) => t.id == 'system_controls',
                    );
                    if (systemTool.isNotEmpty) {
                      controller.selectTool(systemTool.first);
                    }
                  },
                ),
            ],
          ),
        ),
        const SizedBox(width: HeroTokens.space2),
        HeroIconButton(
          icon: theme.isDark
              ? Icons.light_mode_rounded
              : Icons.dark_mode_rounded,
          tooltip: 'Toggle Debug Dock theme',
          onPressed: controller.toggleThemeBrightness,
        ),
        const SizedBox(width: HeroTokens.space2),
        HeroIconButton(
          icon: Icons.close_rounded,
          tooltip: 'Close Debug Dock',
          onPressed: controller.closeDock,
        ),
      ],
    );
  }

  Widget _buildLauncherBody(BuildContext context) {
    final controller = widget.controller;
    final theme = HeroThemeScope.of(context);
    final query = _searchController.text.trim().toLowerCase();

    final matchingTools = controller.tools
        .where((DebugTool tool) {
          if (_selectedCategory != DebugToolCategory.all &&
              tool.category != _selectedCategory) {
            return false;
          }
          if (query.isEmpty) {
            return true;
          }
          return tool.title.toLowerCase().contains(query) ||
              tool.subtitle.toLowerCase().contains(query) ||
              tool.id.toLowerCase().contains(query) ||
              tool.keywords.any((String k) => k.toLowerCase().contains(query));
        })
        .toList(growable: false);

    final matchingActions = query.isEmpty
        ? const <DebugQuickAction>[]
        : controller.quickActions
              .where((DebugQuickAction action) {
                return action.title.toLowerCase().contains(query) ||
                    action.id.toLowerCase().contains(query) ||
                    (action.subtitle?.toLowerCase().contains(query) ?? false);
              })
              .toList(growable: false);

    final pinnedTools = controller.tools
        .where((DebugTool tool) => controller.isToolPinned(tool.id))
        .toList(growable: false);

    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(
            HeroTokens.space3,
            HeroTokens.space3,
            HeroTokens.space3,
            HeroTokens.space2,
          ),
          child: HeroSearchField(
            key: const Key('debug_kit_search_field'),
            controller: _searchController,
            placeholder: 'Search tools, keywords, or quick actions...',
            onChanged: (_) => setState(() {}),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: HeroTokens.space3),
          child: HeroTabs<DebugToolCategory>(
            items: const <HeroTabItem<DebugToolCategory>>[
              HeroTabItem<DebugToolCategory>(
                value: DebugToolCategory.all,
                label: 'All',
              ),
              HeroTabItem<DebugToolCategory>(
                value: DebugToolCategory.inspect,
                label: 'Inspect',
              ),
              HeroTabItem<DebugToolCategory>(
                value: DebugToolCategory.network,
                label: 'Network',
              ),
              HeroTabItem<DebugToolCategory>(
                value: DebugToolCategory.logs,
                label: 'Logs',
              ),
              HeroTabItem<DebugToolCategory>(
                value: DebugToolCategory.performance,
                label: 'Perf',
              ),
              HeroTabItem<DebugToolCategory>(
                value: DebugToolCategory.system,
                label: 'System',
              ),
            ],
            selectedValue: _selectedCategory,
            onChanged: (DebugToolCategory category) {
              setState(() => _selectedCategory = category);
            },
          ),
        ),
        const SizedBox(height: HeroTokens.space2),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              HeroTokens.space3,
              HeroTokens.space1,
              HeroTokens.space3,
              HeroTokens.space5,
            ),
            children: <Widget>[
              if (query.isEmpty) ...<Widget>[
                _QuickAndPinnedStrip(
                  controller: controller,
                  pinnedTools: pinnedTools,
                ),
                const SizedBox(height: HeroTokens.space3),
              ],
              if (matchingActions.isNotEmpty) ...<Widget>[
                Text('Quick Actions', style: theme.labelXs),
                const SizedBox(height: HeroTokens.space2),
                for (var i = 0; i < matchingActions.length; i++) ...<Widget>[
                  _DockQuickActionCard(
                    action: matchingActions[i],
                    onInvoke: () => _runQuickAction(
                      context,
                      controller,
                      matchingActions[i],
                    ),
                  ),
                  if (i < matchingActions.length - 1)
                    const SizedBox(height: HeroTokens.space2),
                ],
                if (matchingTools.isNotEmpty)
                  const SizedBox(height: HeroTokens.space3),
              ],
              if (matchingTools.isEmpty && matchingActions.isEmpty)
                HeroCard(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: HeroTokens.space4,
                      ),
                      child: Text(
                        query.isEmpty
                            ? 'No tools registered in this category.'
                            : 'No tools or actions match "${_searchController.text}".',
                        style: theme.bodySm,
                      ),
                    ),
                  ),
                )
              else if (matchingTools.isNotEmpty)
                LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    final crossAxisCount = constraints.maxWidth >= 600 ? 3 : 2;
                    final textScale = MediaQuery.textScalerOf(context);
                    final cardHeight =
                        70 +
                        textScale.scale(14) * 1.35 +
                        textScale.scale(11.5) * 1.35;

                    return GridView.builder(
                      shrinkWrap: true,
                      primary: false,
                      padding: EdgeInsets.zero,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: matchingTools.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        mainAxisExtent: cardHeight,
                      ),
                      itemBuilder: (BuildContext context, int index) {
                        final tool = matchingTools[index];
                        return _ToolGridCard(
                          tool: tool,
                          isPinned: controller.isToolPinned(tool.id),
                          onTap: () => controller.selectTool(tool),
                          onTogglePin: () => controller.togglePinTool(tool.id),
                        );
                      },
                    );
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _runQuickAction(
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

  static Color _accentForCategory(
    DebugToolCategory category,
    HeroColorScheme colors,
  ) {
    return switch (category) {
      DebugToolCategory.inspect => colors.secondary,
      DebugToolCategory.network => colors.primary,
      DebugToolCategory.logs => colors.warning,
      DebugToolCategory.performance => colors.success,
      DebugToolCategory.system => colors.primary,
      DebugToolCategory.all => colors.primary,
    };
  }
}

class _QuickAndPinnedStrip extends StatelessWidget {
  const _QuickAndPinnedStrip({
    required this.controller,
    required this.pinnedTools,
  });

  final DebugKitController controller;
  final List<DebugTool> pinnedTools;

  @override
  Widget build(BuildContext context) {
    final slowActive = controller.slowAnimationFactor > 1.01;

    return SizedBox(
      height: 32,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: <Widget>[
          HeroChip(
            label: 'Layout Bounds',
            icon: Icons.border_all_rounded,
            selected: controller.layoutBoundsEnabled,
            tone: controller.layoutBoundsEnabled
                ? HeroChipTone.primary
                : HeroChipTone.neutral,
            variant: HeroChipVariant.bordered,
            compact: true,
            onTap: () => controller.setLayoutBoundsEnabled(
              !controller.layoutBoundsEnabled,
            ),
          ),
          const SizedBox(width: 6),
          HeroChip(
            label: 'Slow 2x',
            icon: Icons.slow_motion_video_rounded,
            selected: slowActive,
            tone: slowActive ? HeroChipTone.warning : HeroChipTone.neutral,
            variant: HeroChipVariant.bordered,
            compact: true,
            onTap: () =>
                controller.setSlowAnimationFactor(slowActive ? 1.0 : 2.0),
          ),
          const SizedBox(width: 6),
          HeroChip(
            label: 'Touch Dots',
            icon: Icons.touch_app_rounded,
            selected: controller.touchIndicatorEnabled,
            tone: controller.touchIndicatorEnabled
                ? HeroChipTone.primary
                : HeroChipTone.neutral,
            variant: HeroChipVariant.bordered,
            compact: true,
            onTap: () => controller.setTouchIndicatorEnabled(
              !controller.touchIndicatorEnabled,
            ),
          ),
          for (final DebugTool tool in pinnedTools) ...<Widget>[
            const SizedBox(width: 6),
            HeroChip(
              label: tool.title,
              icon: tool.icon,
              tone: HeroChipTone.secondary,
              variant: HeroChipVariant.flat,
              compact: true,
              onTap: () => controller.selectTool(tool),
            ),
          ],
        ],
      ),
    );
  }
}

class _DockQuickActionCard extends StatelessWidget {
  const _DockQuickActionCard({required this.action, required this.onInvoke});

  final DebugQuickAction action;
  final VoidCallback onInvoke;

  @override
  Widget build(BuildContext context) {
    final theme = HeroThemeScope.of(context);
    final colors = theme.colors;

    return HeroCard(
      onTap: onInvoke,
      padding: const EdgeInsets.symmetric(
        horizontal: HeroTokens.space3,
        vertical: HeroTokens.space2,
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: colors.softTint(colors.secondary),
              borderRadius: BorderRadius.circular(HeroTokens.radiusSm),
            ),
            alignment: Alignment.center,
            child: Icon(action.icon, size: 16, color: colors.secondary),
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
          const HeroChip(
            label: 'Action',
            tone: HeroChipTone.secondary,
            compact: true,
          ),
        ],
      ),
    );
  }
}

class _ToolGridCard extends StatelessWidget {
  const _ToolGridCard({
    required this.tool,
    required this.isPinned,
    required this.onTap,
    required this.onTogglePin,
  });

  final DebugTool tool;
  final bool isPinned;
  final VoidCallback onTap;
  final VoidCallback onTogglePin;

  @override
  Widget build(BuildContext context) {
    final theme = HeroThemeScope.of(context);
    final colors = theme.colors;
    final accent = _DebugDockSheetState._accentForCategory(
      tool.category,
      colors,
    );

    return HeroCard(
      onTap: onTap,
      onLongPress: onTogglePin,
      padding: const EdgeInsets.all(11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: colors.softTint(accent),
                  borderRadius: BorderRadius.circular(HeroTokens.radiusSm),
                ),
                alignment: Alignment.center,
                child: Icon(tool.icon, size: 16, color: accent),
              ),
              const Spacer(),
              if (tool.badgeListenable != null)
                ValueListenableBuilder<DebugBadge?>(
                  valueListenable: tool.badgeListenable!,
                  builder: (BuildContext context, DebugBadge? badge, _) {
                    if (badge == null) {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: HeroChip(
                        label: badge.displayText,
                        tone: badge.isError
                            ? HeroChipTone.danger
                            : HeroChipTone.primary,
                        variant: HeroChipVariant.solid,
                        compact: true,
                      ),
                    );
                  },
                ),
              HeroPressable(
                onTap: onTogglePin,
                child: Semantics(
                  label: isPinned ? 'Unpin ${tool.title}' : 'Pin ${tool.title}',
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: Icon(
                      isPinned
                          ? Icons.push_pin_rounded
                          : Icons.push_pin_outlined,
                      size: 14,
                      color: isPinned
                          ? colors.primary
                          : colors.foregroundSubtle,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                tool.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.titleSm,
              ),
              const SizedBox(height: 2),
              Text(
                tool.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.bodySm.copyWith(fontSize: 11.5),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
