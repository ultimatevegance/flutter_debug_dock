import 'dart:convert';
import 'dart:io'
    show
        Directory,
        FileStat,
        FileSystemEntity,
        FileSystemEntityType,
        FileSystemException;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart'
    show Icons, InputBorder, InputDecoration, TextField;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../core/debug_kit_controller.dart';
import '../../core/debug_storage_adapter.dart';
import '../../core/debug_tool.dart';
import '../../l10n/dock_locale.dart';
import '../../theme/hero_theme.dart';
import '../../theme/hero_tokens.dart';
import '../../ui/confirm_action.dart';
import '../../ui/hero_button.dart';
import '../../ui/hero_chip.dart';
import '../../ui/hero_search_field.dart';
import '../../ui/hero_surface.dart';
import '../../ui/hero_tabs.dart';
import '../../ui/hero_toast.dart';

enum _StorageValueKind {
  string('String'),
  integer('int'),
  decimal('double'),
  boolean('bool'),
  json('JSON');

  const _StorageValueKind(this.label);

  final String label;
}

@immutable
class _SandboxFileItem {
  const _SandboxFileItem({
    required this.name,
    required this.path,
    required this.isDirectory,
    required this.sizeBytes,
  });

  final String name;
  final String path;
  final bool isDirectory;
  final int sizeBytes;
}

/// Key-value inspector & sandbox file browser tool.
class StorageTool extends DebugTool {
  /// Creates a [StorageTool].
  const StorageTool();

  @override
  String get id => 'storage';

  @override
  String get title => 'Storage';

  @override
  String get subtitle => 'Key values and files';

  @override
  IconData get icon => Icons.storage_rounded;

  @override
  DebugToolCategory get category => DebugToolCategory.system;

  @override
  List<String> get keywords => const <String>[
    'storage',
    'prefs',
    'cache',
    'kv',
    'files',
    'sandbox',
    'json',
  ];

  @override
  Widget buildPanel(BuildContext context, DebugKitController controller) {
    return _StoragePanel(controller: controller);
  }
}

class _StoragePanel extends StatefulWidget {
  const _StoragePanel({required this.controller});

  final DebugKitController controller;

  @override
  State<_StoragePanel> createState() => _StoragePanelState();
}

class _StoragePanelState extends State<_StoragePanel> {
  static const int _maxSandboxItems = 100;

  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _keyController = TextEditingController();
  final TextEditingController _valueController = TextEditingController();

  int _selectedTabIndex = 0;
  bool _loadingKv = false;
  bool _saving = false;
  int _loadId = 0;
  DebugStorageAdapter? _loadedAdapter;
  String? _kvError;
  Map<String, Object?> _entries = <String, Object?>{};

  bool _formOpen = false;
  String? _editingKey;
  _StorageValueKind _formKind = _StorageValueKind.string;
  bool _boolDraft = true;
  String Function(DockLocalizations)? _formError;

  bool _loadingFiles = false;
  List<_SandboxFileItem> _sandboxFiles = const <_SandboxFileItem>[];
  String? _filesError;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerChanged);
    _loadCurrentTab();
  }

  @override
  void didUpdateWidget(_StoragePanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onControllerChanged);
      widget.controller.addListener(_onControllerChanged);
      _selectedTabIndex = 0;
      _loadCurrentTab();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    _searchController.dispose();
    _keyController.dispose();
    _valueController.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    if (!mounted) {
      return;
    }
    final maxTab = widget.controller.storageAdapters.length;
    if (_selectedTabIndex > maxTab) _selectedTabIndex = maxTab;
    if (!identical(_loadedAdapter, _activeAdapter)) {
      _formOpen = false;
      _loadCurrentTab();
    }
    setState(() {});
  }

  bool get _isSandboxTab =>
      _selectedTabIndex >= widget.controller.storageAdapters.length;

  String _storeName(DebugStorageAdapter? adapter) {
    if (adapter is MapStorageAdapter) {
      return adapter.nameOr(context.dockL10n.memoryStore);
    }
    return adapter?.name ?? context.dockL10n.storage;
  }

  DebugStorageAdapter? get _activeAdapter {
    final adapters = widget.controller.storageAdapters;
    if (_selectedTabIndex < 0 || _selectedTabIndex >= adapters.length) {
      return null;
    }
    return adapters[_selectedTabIndex];
  }

  void _selectTab(int index) {
    if (_selectedTabIndex == index) {
      return;
    }
    setState(() {
      _selectedTabIndex = index;
      _formOpen = false;
      _formError = null;
    });
    _loadCurrentTab();
  }

  Future<void> _loadCurrentTab() async {
    _loadedAdapter = _activeAdapter;
    _loadId++;
    if (_isSandboxTab) {
      await _loadSandboxFiles();
    } else {
      await _loadActiveAdapter();
    }
  }

  Future<void> _loadActiveAdapter() async {
    final adapter = _activeAdapter;
    if (adapter == null) {
      return;
    }
    final id = ++_loadId;
    setState(() {
      _entries = {};
      _loadingKv = true;
      _kvError = null;
    });
    try {
      final loaded = await adapter.readAll();
      if (!mounted || id != _loadId || !identical(_activeAdapter, adapter)) {
        return;
      }
      setState(() {
        _entries = Map<String, Object?>.from(loaded);
        _loadingKv = false;
      });
    } catch (error) {
      if (!mounted || id != _loadId || !identical(_activeAdapter, adapter)) {
        return;
      }
      setState(() {
        _kvError = error.toString();
        _loadingKv = false;
      });
    }
  }

  Future<void> _loadSandboxFiles() async {
    if (kIsWeb) {
      setState(() {
        _sandboxFiles = const <_SandboxFileItem>[];
        _loadingFiles = false;
        _filesError = null;
      });
      return;
    }

    setState(() {
      _loadingFiles = true;
      _filesError = null;
    });

    try {
      final seenPaths = <String>{};
      final roots = <Directory>[];
      final rawRoots = <Directory>[
        Directory.systemTemp,
        ...widget.controller.sandboxDirectories,
      ];
      for (final dir in rawRoots) {
        if (seenPaths.add(dir.path)) {
          roots.add(dir);
        }
      }

      final collected = <_SandboxFileItem>[];
      for (final root in roots) {
        if (collected.length >= _maxSandboxItems) {
          break;
        }
        try {
          if (!await root.exists()) {
            continue;
          }
          await for (final FileSystemEntity entity in root.list(
            followLinks: false,
          )) {
            if (collected.length >= _maxSandboxItems) {
              break;
            }
            var isDir = entity is Directory;
            var sizeBytes = 0;
            try {
              final FileStat stat = await entity.stat();
              isDir = stat.type == FileSystemEntityType.directory;
              sizeBytes = isDir ? 0 : stat.size;
            } on FileSystemException {
              // Keep basic entity metadata if stat fails.
            }
            collected.add(
              _SandboxFileItem(
                name: _basename(entity.path),
                path: entity.path,
                isDirectory: isDir,
                sizeBytes: sizeBytes,
              ),
            );
          }
        } on FileSystemException {
          // Skip inaccessible directories gracefully.
        }
      }

      if (!mounted) {
        return;
      }
      setState(() {
        _sandboxFiles = collected;
        _loadingFiles = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _filesError = error.toString();
        _loadingFiles = false;
      });
    }
  }

  void _openAddForm() {
    setState(() {
      _formOpen = true;
      _editingKey = null;
      _keyController.clear();
      _valueController.clear();
      _formKind = _StorageValueKind.string;
      _boolDraft = true;
      _formError = null;
    });
  }

  void _openEditForm(String key, Object? value) {
    final kind = _detectKind(value);
    setState(() {
      _formOpen = true;
      _editingKey = key;
      _keyController.text = key;
      _formKind = kind;
      _formError = null;
      if (kind == _StorageValueKind.boolean) {
        _boolDraft = value == true;
        _valueController.text = _boolDraft.toString();
      } else if (kind == _StorageValueKind.json) {
        _valueController.text = const JsonEncoder.withIndent('  ')
            .convert(value);
      } else {
        _valueController.text = value?.toString() ?? '';
      }
    });
  }

  Future<void> _saveForm() async {
    final adapter = _activeAdapter;
    if (adapter == null) {
      return;
    }

    if (_saving) return;
    final sourceKey = _editingKey;
    final key = _keyController.text.trim();
    if (sourceKey != key && _entries.containsKey(key)) {
      setState(() => _formError = (strings) => strings.duplicateKey);
      return;
    }
    if (key.isEmpty) {
      setState(() => _formError = (strings) => strings.emptyKey);
      return;
    }

    final Object? parsedValue;
    final raw = _valueController.text;
    try {
      parsedValue = switch (_formKind) {
        _StorageValueKind.string => raw,
        _StorageValueKind.integer => int.parse(raw.trim()),
        _StorageValueKind.decimal => double.parse(raw.trim()),
        _StorageValueKind.boolean => _boolDraft,
        _StorageValueKind.json => jsonDecode(raw),
      };
    } catch (_) {
      setState(() {
        _formError = (strings) => strings.invalidValue(_formKind.label);
      });
      return;
    }

    setState(() => _saving = true);
    try {
      // An adapter can reject a value. Keep the original key until the
      // replacement has been written successfully.
      await adapter.write(key, parsedValue);
      if (sourceKey != null && sourceKey != key) {
        await adapter.delete(sourceKey);
      }
      if (!mounted || !identical(_activeAdapter, adapter)) return;
      setState(() {
        _formOpen = false;
        _editingKey = null;
        _formError = null;
      });
      await _loadActiveAdapter();
      if (!mounted) {
        return;
      }
      widget.controller.showToast(
        context.dockL10n.savedKey(key),
        tone: HeroToastTone.success,
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      if (identical(_activeAdapter, adapter)) {
        setState(() => _formError = (_) => error.toString());
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _deleteKey(String key) async {
    final adapter = _activeAdapter;
    if (adapter == null) {
      return;
    }
    try {
      await adapter.delete(key);
      if (!mounted || !identical(_activeAdapter, adapter)) return;
      if (key == _editingKey) {
        _formOpen = false;
        _editingKey = null;
      }
      await _loadActiveAdapter();
      if (!mounted) {
        return;
      }
      widget.controller.showToast(
        context.dockL10n.deletedKey(key),
        tone: HeroToastTone.info,
      );
    } catch (error) {
      if (!mounted) return;
      widget.controller.showToast(
        context.dockL10n.deleteFailed(error.toString()),
        tone: HeroToastTone.danger,
      );
    }
  }

  Future<void> _clearAll() async {
    final adapter = _activeAdapter;
    if (adapter == null) {
      return;
    }
    try {
      await adapter.clear();
      if (!mounted || !identical(_activeAdapter, adapter)) {
        return;
      }
      setState(() {
        _formOpen = false;
        _editingKey = null;
      });
      await _loadActiveAdapter();
      if (!mounted) {
        return;
      }
      widget.controller.showToast(
        context.dockL10n.clearedStore(_storeName(adapter)),
        tone: HeroToastTone.warning,
      );
    } catch (error) {
      if (!mounted) return;
      widget.controller.showToast(
        context.dockL10n.clearFailed(error.toString()),
        tone: HeroToastTone.danger,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final adapters = widget.controller.storageAdapters;
    final tabItems = <HeroTabItem<int>>[
      for (var i = 0; i < adapters.length; i++)
        HeroTabItem<int>(value: i, label: _storeName(adapters[i])),
      HeroTabItem<int>(value: adapters.length, label: context.dockL10n.sandbox),
    ];

    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(
            HeroTokens.space3,
            HeroTokens.space3,
            HeroTokens.space3,
            HeroTokens.space2,
          ),
          child: HeroTabs<int>(
            items: tabItems,
            selectedValue: _selectedTabIndex,
            onChanged: _selectTab,
          ),
        ),
        Expanded(
          child: _isSandboxTab ? _buildSandboxView() : _buildKeyValueView(),
        ),
      ],
    );
  }

  Widget _buildKeyValueView() {
    final theme = HeroThemeScope.of(context);
    final colors = theme.colors;
    final query = _searchController.text.trim().toLowerCase();

    final sortedKeys = _entries.keys.toList()..sort();
    final filteredKeys = query.isEmpty
        ? sortedKeys
        : sortedKeys
              .where((String key) {
                final valueText = _formatValuePreview(_entries[key])
                    .toLowerCase();
                return key.toLowerCase().contains(query) ||
                    valueText.contains(query);
              })
              .toList(growable: false);

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        HeroTokens.space3,
        HeroTokens.space1,
        HeroTokens.space3,
        HeroTokens.space5,
      ),
      children: <Widget>[
        HeroSearchField(
          controller: _searchController,
          placeholder: context.dockL10n.filterStorage,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: HeroTokens.space2),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: HeroTokens.space2,
          runSpacing: HeroTokens.space2,
          children: <Widget>[
            HeroButton(
              label: context.dockL10n.addKey,
              icon: Icons.add_rounded,
              variant: HeroButtonVariant.flat,
              size: HeroButtonSize.sm,
              onPressed: _openAddForm,
            ),
            HeroIconButton(
              icon: Icons.refresh_rounded,
              tooltip: context.dockL10n.refreshEntries,
              size: 30,
              iconSize: 16,
              onPressed: _loadingKv ? null : _loadActiveAdapter,
            ),
            ConfirmAction(
              key: ObjectKey(_activeAdapter),
              prompt: context.dockL10n.confirmClear(_storeName(_activeAdapter)),
              label: context.dockL10n.deleteAll,
              destructive: true,
              onConfirm: _saving || _entries.isEmpty ? null : _clearAll,
              builder: (open) => HeroButton(
                label: context.dockL10n.clearAll,
                icon: Icons.delete_sweep_rounded,
                variant: HeroButtonVariant.danger,
                size: HeroButtonSize.sm,
                onPressed: open,
              ),
            ),
          ],
        ),
        if (_formOpen) ...<Widget>[
          const SizedBox(height: HeroTokens.space3),
          _buildInlineForm(theme),
        ],
        if (_kvError != null) ...<Widget>[
          const SizedBox(height: HeroTokens.space3),
          HeroCard(
            borderColor: colors.danger.withValues(alpha: 0.45),
            child: Text(
              _kvError!,
              style: theme.bodySm.copyWith(color: colors.danger),
            ),
          ),
        ] else if (_loadingKv) ...<Widget>[
          const SizedBox(height: HeroTokens.space4),
          Center(
            child: Text(context.dockL10n.loadingEntries, style: theme.bodySm),
          ),
        ] else if (filteredKeys.isEmpty) ...<Widget>[
          const SizedBox(height: HeroTokens.space3),
          HeroCard(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: HeroTokens.space3,
                ),
                child: Text(
                  _entries.isEmpty
                      ? context.dockL10n.emptyStore(_storeName(_activeAdapter))
                      : context.dockL10n.noKeyMatches(_searchController.text),
                  style: theme.bodySm,
                ),
              ),
            ),
          ),
        ] else ...<Widget>[
          const SizedBox(height: HeroTokens.space3),
          for (var i = 0; i < filteredKeys.length; i++) ...<Widget>[
            _buildEntryCard(filteredKeys[i], _entries[filteredKeys[i]]),
            if (i < filteredKeys.length - 1)
              const SizedBox(height: HeroTokens.space2),
          ],
        ],
      ],
    );
  }

  Widget _buildInlineForm(HeroThemeData theme) {
    final colors = theme.colors;
    return HeroCard(
      borderColor: colors.primary.withValues(alpha: 0.45),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            _editingKey == null
                ? context.dockL10n.addEntry
                : context.dockL10n.editKey(_editingKey!),
            style: theme.titleSm,
          ),
          const SizedBox(height: HeroTokens.space2),
          _FormInputBox(
            controller: _keyController,
            placeholder: context.dockL10n.keyName,
          ),
          const SizedBox(height: HeroTokens.space2),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: _StorageValueKind.values
                .map((kind) {
                  final selected = _formKind == kind;
                  return HeroChip(
                    label: kind.label,
                    selected: selected,
                    tone: selected
                        ? HeroChipTone.primary
                        : HeroChipTone.neutral,
                    variant: selected
                        ? HeroChipVariant.flat
                        : HeroChipVariant.bordered,
                    compact: true,
                    onTap: () {
                      setState(() {
                        _formKind = kind;
                        _formError = null;
                      });
                    },
                  );
                })
                .toList(growable: false),
          ),
          const SizedBox(height: HeroTokens.space2),
          if (_formKind == _StorageValueKind.boolean)
            Row(
              children: <Widget>[
                HeroChip(
                  label: 'true',
                  selected: _boolDraft,
                  tone: _boolDraft
                      ? HeroChipTone.success
                      : HeroChipTone.neutral,
                  variant: _boolDraft
                      ? HeroChipVariant.flat
                      : HeroChipVariant.bordered,
                  onTap: () => setState(() => _boolDraft = true),
                ),
                const SizedBox(width: HeroTokens.space2),
                HeroChip(
                  label: 'false',
                  selected: !_boolDraft,
                  tone: !_boolDraft
                      ? HeroChipTone.danger
                      : HeroChipTone.neutral,
                  variant: !_boolDraft
                      ? HeroChipVariant.flat
                      : HeroChipVariant.bordered,
                  onTap: () => setState(() => _boolDraft = false),
                ),
              ],
            )
          else
            _FormInputBox(
              controller: _valueController,
              placeholder: switch (_formKind) {
                _StorageValueKind.string => context.dockL10n.stringValue,
                _StorageValueKind.integer => context.dockL10n.integerValue,
                _StorageValueKind.decimal => context.dockL10n.decimalValue,
                _StorageValueKind.json => '{"enabled": true}',
                _StorageValueKind.boolean => '',
              },
              maxLines: _formKind == _StorageValueKind.json ? 4 : 1,
              monospace: _formKind != _StorageValueKind.string,
            ),
          if (_formError != null) ...<Widget>[
            const SizedBox(height: HeroTokens.space2),
            Text(
              _formError!(context.dockL10n),
              style: theme.bodySm.copyWith(color: colors.danger),
            ),
          ],
          const SizedBox(height: HeroTokens.space3),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              HeroButton(
                label: context.dockL10n.cancel,
                variant: HeroButtonVariant.ghost,
                size: HeroButtonSize.sm,
                onPressed: () {
                  setState(() {
                    _formOpen = false;
                    _editingKey = null;
                    _formError = null;
                  });
                },
              ),
              const SizedBox(width: HeroTokens.space2),
              HeroButton(
                label: context.dockL10n.save,
                icon: Icons.check_rounded,
                variant: HeroButtonVariant.solid,
                size: HeroButtonSize.sm,
                onPressed: _saving ? null : _saveForm,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEntryCard(String key, Object? value) {
    final theme = HeroThemeScope.of(context);
    final colors = theme.colors;
    final (String typeLabel, HeroChipTone chipTone) = _typeMeta(value);
    final preview = _formatValuePreview(value);

    return HeroCard(
      onTap: () => _openEditForm(key, value),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              HeroChip(label: typeLabel, tone: chipTone, compact: true),
              const SizedBox(width: HeroTokens.space2),
              Expanded(
                child: Text(
                  key,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.titleSm,
                ),
              ),
              const SizedBox(width: HeroTokens.space1),
              HeroIconButton(
                icon: Icons.copy_rounded,
                tooltip: context.dockL10n.copyValue,
                size: 28,
                iconSize: 14,
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: preview));
                  widget.controller.showToast(
                    context.dockL10n.copiedKey(key),
                    tone: HeroToastTone.info,
                  );
                },
              ),
              const SizedBox(width: HeroTokens.space1),
              ConfirmAction(
                key: ValueKey((_activeAdapter, key)),
                prompt: context.dockL10n.confirmDelete(
                  key,
                  _storeName(_activeAdapter),
                ),
                label: context.dockL10n.delete,
                destructive: true,
                onConfirm: _saving ? null : () => _deleteKey(key),
                builder: (open) => HeroIconButton(
                  icon: Icons.delete_outline_rounded,
                  tooltip: context.dockL10n.deleteKey,
                  size: 28,
                  iconSize: 15,
                  accentColor: colors.danger,
                  onPressed: open,
                ),
              ),
            ],
          ),
          const SizedBox(height: HeroTokens.space2),
          Text(
            preview,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: HeroTokens.monoStyle(
              fontSize: 12,
              color: colors.foregroundMuted,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSandboxView() {
    final theme = HeroThemeScope.of(context);
    final colors = theme.colors;

    if (kIsWeb) {
      return ListView(
        padding: const EdgeInsets.all(HeroTokens.space3),
        children: <Widget>[
          HeroCard(
            child: Text(context.dockL10n.noWebSandbox, style: theme.bodySm),
          ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        HeroTokens.space3,
        HeroTokens.space1,
        HeroTokens.space3,
        HeroTokens.space5,
      ),
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                context.dockL10n.sandboxCount(
                  _sandboxFiles.length,
                  _maxSandboxItems,
                ),
                style: theme.bodySm,
              ),
            ),
            HeroIconButton(
              icon: Icons.refresh_rounded,
              tooltip: context.dockL10n.refreshFiles,
              size: 30,
              iconSize: 16,
              onPressed: _loadingFiles ? null : _loadSandboxFiles,
            ),
          ],
        ),
        const SizedBox(height: HeroTokens.space2),
        if (_filesError != null)
          HeroCard(
            borderColor: colors.danger.withValues(alpha: 0.45),
            child: Text(
              _filesError!,
              style: theme.bodySm.copyWith(color: colors.danger),
            ),
          )
        else if (_loadingFiles)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: HeroTokens.space4),
            child: Center(
              child: Text(context.dockL10n.scanning, style: theme.bodySm),
            ),
          )
        else if (_sandboxFiles.isEmpty)
          HeroCard(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: HeroTokens.space3,
                ),
                child: Text(context.dockL10n.emptySandbox, style: theme.bodySm),
              ),
            ),
          )
        else
          for (var i = 0; i < _sandboxFiles.length; i++) ...<Widget>[
            _SandboxEntryCard(item: _sandboxFiles[i]),
            if (i < _sandboxFiles.length - 1)
              const SizedBox(height: HeroTokens.space2),
          ],
      ],
    );
  }

  static _StorageValueKind _detectKind(Object? value) {
    if (value is bool) {
      return _StorageValueKind.boolean;
    }
    if (value is int) {
      return _StorageValueKind.integer;
    }
    if (value is double) {
      return _StorageValueKind.decimal;
    }
    if (value is Map || value is List) {
      return _StorageValueKind.json;
    }
    return _StorageValueKind.string;
  }

  static (String, HeroChipTone) _typeMeta(Object? value) {
    if (value == null) {
      return ('null', HeroChipTone.neutral);
    }
    if (value is String) {
      return ('String', HeroChipTone.success);
    }
    if (value is int) {
      return ('int', HeroChipTone.primary);
    }
    if (value is double) {
      return ('double', HeroChipTone.primary);
    }
    if (value is bool) {
      return ('bool', HeroChipTone.secondary);
    }
    if (value is Map || value is List) {
      return ('JSON', HeroChipTone.warning);
    }
    return (value.runtimeType.toString(), HeroChipTone.neutral);
  }

  static String _formatValuePreview(Object? value) {
    if (value == null) {
      return 'null';
    }
    if (value is Map || value is List) {
      try {
        return jsonEncode(value);
      } catch (_) {
        return value.toString();
      }
    }
    return value.toString();
  }

  static String _basename(String path) {
    final normalized = path.replaceAll('\\', '/');
    final idx = normalized.lastIndexOf('/');
    if (idx == -1 || idx == normalized.length - 1) {
      return path;
    }
    return normalized.substring(idx + 1);
  }
}

class _FormInputBox extends StatelessWidget {
  const _FormInputBox({
    required this.controller,
    required this.placeholder,
    this.maxLines = 1,
    this.monospace = false,
  });

  final TextEditingController controller;
  final String placeholder;
  final int maxLines;
  final bool monospace;

  @override
  Widget build(BuildContext context) {
    final colors = HeroThemeScope.of(context).colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: colors.content2,
        borderRadius: BorderRadius.circular(HeroTokens.radiusMd),
        border: Border.all(color: colors.divider, width: 1),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        cursorColor: colors.primary,
        style: monospace
            ? HeroTokens.monoStyle(fontSize: 12.5, color: colors.foreground)
            : TextStyle(fontSize: 13, color: colors.foreground),
        decoration: InputDecoration(
          isDense: true,
          border: InputBorder.none,
          contentPadding: EdgeInsets.zero,
          hintText: placeholder,
          hintStyle: TextStyle(fontSize: 12.5, color: colors.foregroundSubtle),
        ),
      ),
    );
  }
}

class _SandboxEntryCard extends StatelessWidget {
  const _SandboxEntryCard({required this.item});

  final _SandboxFileItem item;

  @override
  Widget build(BuildContext context) {
    final theme = HeroThemeScope.of(context);
    final colors = theme.colors;

    return HeroCard(
      child: Row(
        children: <Widget>[
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: colors.softTint(
                item.isDirectory ? colors.warning : colors.primary,
              ),
              borderRadius: BorderRadius.circular(HeroTokens.radiusSm),
            ),
            alignment: Alignment.center,
            child: Icon(
              item.isDirectory
                  ? Icons.folder_rounded
                  : Icons.insert_drive_file_rounded,
              size: 16,
              color: item.isDirectory ? colors.warning : colors.primary,
            ),
          ),
          const SizedBox(width: HeroTokens.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.titleSm,
                ),
                const SizedBox(height: 2),
                Text(
                  item.path,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: HeroTokens.monoStyle(
                    fontSize: 10.5,
                    color: colors.foregroundMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: HeroTokens.space2),
          HeroChip(
            label: item.isDirectory
                ? context.dockL10n.directory
                : _formatBytes(item.sizeBytes),
            tone: item.isDirectory
                ? HeroChipTone.warning
                : HeroChipTone.neutral,
            compact: true,
          ),
        ],
      ),
    );
  }

  static String _formatBytes(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    }
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
}
