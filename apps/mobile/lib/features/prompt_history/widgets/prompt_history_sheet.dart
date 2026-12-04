import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../l10n/app_localizations.dart';
import '../../../services/bridge_service.dart';
import '../../../services/prompt_history_service.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/keyboard_shortcut_matchers.dart';
import '../../../utils/platform_helper.dart';
import '../state/prompt_history_cubit.dart';
import '../state/prompt_history_state.dart';
import 'prompt_history_tile.dart';

/// Bottom sheet displaying prompt history with search, sort and filter
/// controls.
///
/// With a keyboard, ↑ / ↓ (or Ctrl+P / Ctrl+N) move the selection and Enter
/// inserts the selected prompt.
///
/// Creates its own [PromptHistoryCubit] scoped to the sheet lifetime.
class PromptHistorySheet extends StatelessWidget {
  final PromptHistoryService service;
  final BridgeService? bridgeService;
  final String? currentProjectPath;
  final String? currentProjectId;
  final String? currentBridgeId;
  final void Function(String text) onSelect;

  /// Lays the content out for the desktop palette instead of a bottom sheet:
  /// the search field leads, and there is no drag handle or title.
  final bool palette;

  const PromptHistorySheet({
    super.key,
    required this.service,
    this.palette = false,
    this.bridgeService,
    this.currentProjectPath,
    this.currentProjectId,
    this.currentBridgeId,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = PromptHistoryCubit(
          service,
          bridgeService: bridgeService,
          currentProjectPath: currentProjectPath,
          currentProjectId: currentProjectId,
          currentBridgeId: currentBridgeId,
        );
        Future.wait([service.getDefaultFilters(), service.getFiltersExpanded()])
            .then((values) {
              if (!cubit.isClosed) {
                cubit.restorePreferences(
                  filters: values[0] as PromptHistoryFilters,
                  filtersExpanded: values[1] as bool,
                  syncFirst: true,
                );
              }
            });
        return cubit;
      },
      child: _PromptHistorySheetBody(
        currentProjectPath: currentProjectPath,
        onSelect: onSelect,
        palette: palette,
      ),
    );
  }
}

class _PromptHistorySheetBody extends StatefulWidget {
  final String? currentProjectPath;
  final void Function(String text) onSelect;
  final bool palette;

  const _PromptHistorySheetBody({
    this.currentProjectPath,
    required this.onSelect,
    this.palette = false,
  });

  @override
  State<_PromptHistorySheetBody> createState() =>
      _PromptHistorySheetBodyState();
}

class _PromptHistorySheetBodyState extends State<_PromptHistorySheetBody> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  final _selectedTileKey = GlobalKey();
  late final FocusNode _searchFocusNode = FocusNode(
    debugLabel: 'prompt_history_search',
    onKeyEvent: _handleKeyEvent,
  );
  late final FocusNode _sheetFocusNode = FocusNode(
    debugLabel: 'prompt_history_sheet',
    onKeyEvent: _handleKeyEvent,
  );

  /// Desktop starts with the first row selected and the search field focused.
  /// On phones and tablets a selection appears only once a hardware keyboard
  /// moves it, and the on-screen keyboard stays down until the field is tapped.
  final bool _keyboardFirst = isDesktopPlatform;
  late int? _selectedIndex = _keyboardFirst ? 0 : null;

  /// What the current list was loaded for; a change restarts the selection.
  (String, PromptHistoryFilters, PromptSortOrder)? _listKey;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _sheetFocusNode.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<PromptHistoryCubit>().loadMore();
    }
  }

  bool get _isSearchComposing {
    final composing = _searchController.value.composing;
    return composing.isValid && !composing.isCollapsed;
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    if (_isSearchComposing) {
      // The input method owns ↑ / ↓ / Enter while converting. Esc must cancel
      // the conversion instead of closing the sheet.
      return event.logicalKey == LogicalKeyboardKey.escape
          ? KeyEventResult.skipRemainingHandlers
          : KeyEventResult.ignored;
    }
    if (isNextItemKey(event)) {
      _moveSelection(1);
      return KeyEventResult.handled;
    }
    if (isPreviousItemKey(event)) {
      _moveSelection(-1);
      return KeyEventResult.handled;
    }
    // A focused button (sort, filter chip, star) keeps its own Enter.
    final isEnter =
        event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.numpadEnter;
    if (isEnter && event is KeyDownEvent && node.hasPrimaryFocus) {
      final prompts = context.read<PromptHistoryCubit>().state.prompts;
      final index = _selectedIndex;
      if (index == null || index >= prompts.length) {
        return KeyEventResult.ignored;
      }
      _select(prompts[index]);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _moveSelection(int delta) {
    final count = context.read<PromptHistoryCubit>().state.prompts.length;
    if (count == 0) return;
    final current = _selectedIndex;
    final next = current == null
        ? (delta > 0 ? 0 : count - 1)
        : (current + delta).clamp(0, count - 1);
    if (next == current) return;
    setState(() => _selectedIndex = next);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final tileContext = _selectedTileKey.currentContext;
      if (tileContext == null || !tileContext.mounted) return;
      Scrollable.ensureVisible(
        tileContext,
        alignmentPolicy: delta > 0
            ? ScrollPositionAlignmentPolicy.keepVisibleAtEnd
            : ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      );
    });
  }

  void _resetSelection() {
    setState(() => _selectedIndex = _keyboardFirst ? 0 : null);
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
  }

  void _clampSelection(int count) {
    final current = _selectedIndex;
    if (current == null || current < count) return;
    setState(() => _selectedIndex = count == 0 ? 0 : count - 1);
  }

  void _select(PromptHistoryEntry entry) {
    Navigator.pop(context);
    widget.onSelect(entry.text);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final appColors = Theme.of(context).extension<AppColors>()!;
    final cs = Theme.of(context).colorScheme;

    return BlocListener<PromptHistoryCubit, PromptHistoryState>(
      listenWhen: (previous, current) =>
          !identical(previous.prompts, current.prompts),
      listener: (context, state) {
        final listKey = (state.query, state.filters, state.sortOrder);
        if (listKey != _listKey) {
          _listKey = listKey;
          _resetSelection();
        } else {
          _clampSelection(state.prompts.length);
        }
      },
      child: Focus(
        focusNode: _sheetFocusNode,
        autofocus: !_keyboardFirst,
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              if (widget.palette)
                const SizedBox(height: 10)
              else
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Container(
                    width: 32,
                    height: 4,
                    decoration: BoxDecoration(
                      color: appColors.subtleText.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),

              // Header with sort/filter controls
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: BlocBuilder<PromptHistoryCubit, PromptHistoryState>(
                  buildWhen: (previous, current) =>
                      previous.sortOrder != current.sortOrder ||
                      previous.filtersExpanded != current.filtersExpanded ||
                      previous.filters != current.filters,
                  builder: (context, state) {
                    return Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: widget.palette
                                  ? _PromptHistorySearchField(
                                      controller: _searchController,
                                      focusNode: _searchFocusNode,
                                      autofocus: _keyboardFirst,
                                      palette: widget.palette,
                                      onChanged: context
                                          .read<PromptHistoryCubit>()
                                          .setQuery,
                                    )
                                  : Text(
                                      l.promptHistory,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                            ),
                            if (widget.palette) const SizedBox(width: 8),
                            _HeaderIconButton(
                              key: const ValueKey(
                                'prompt_history_filter_button',
                              ),
                              icon: Icons.filter_list,
                              selected: state.filters.hasActiveFilter,
                              tooltip: l.promptHistoryFilters,
                              onTap: () => context
                                  .read<PromptHistoryCubit>()
                                  .toggleFiltersExpanded(),
                            ),
                            const SizedBox(width: 4),
                            _SortCycleButton(sortOrder: state.sortOrder),
                          ],
                        ),
                        if (!widget.palette) ...[
                          const SizedBox(height: 8),
                          _PromptHistorySearchField(
                            controller: _searchController,
                            focusNode: _searchFocusNode,
                            autofocus: _keyboardFirst,
                            palette: false,
                            onChanged: context
                                .read<PromptHistoryCubit>()
                                .setQuery,
                          ),
                        ],
                        AnimatedSize(
                          duration: const Duration(milliseconds: 180),
                          curve: Curves.easeOutCubic,
                          child: state.filtersExpanded
                              ? _PromptHistoryFilterMenu(
                                  filters: state.filters,
                                  onChanged: (filters) => context
                                      .read<PromptHistoryCubit>()
                                      .setFilters(filters),
                                )
                              : const SizedBox(width: double.infinity),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),

              const Divider(height: 1),

              // List
              Flexible(
                child: BlocBuilder<PromptHistoryCubit, PromptHistoryState>(
                  builder: (context, state) {
                    if (state.isLoading && state.prompts.isEmpty) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32),
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }

                    if (state.prompts.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                state.query.trim().isEmpty
                                    ? l.noPromptHistoryYet
                                    : l.promptHistoryNoSearchResults,
                                style: TextStyle(color: cs.outline),
                                textAlign: TextAlign.center,
                              ),
                              if (state.filters.currentProjectOnly) ...[
                                const SizedBox(height: 8),
                                Text(
                                  key: const ValueKey(
                                    'prompt_history_open_project_empty_hint',
                                  ),
                                  l.promptHistoryOpenProjectEmptyHint,
                                  style: TextStyle(
                                    color: cs.outline,
                                    fontSize: 12,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    }

                    // +1 for the loading indicator when there are more items
                    final itemCount =
                        state.prompts.length + (state.hasMore ? 1 : 0);

                    return ListView.builder(
                      controller: _scrollController,
                      itemCount: itemCount,
                      itemBuilder: (context, index) {
                        if (index >= state.prompts.length) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Center(
                              child: SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            ),
                          );
                        }

                        final entry = state.prompts[index];
                        final selected = index == _selectedIndex;
                        return KeyedSubtree(
                          key: selected ? _selectedTileKey : null,
                          child: PromptHistoryTile(
                            entry: entry,
                            selected: selected,
                            onTap: () => _select(entry),
                            onToggleFavorite: () {
                              context.read<PromptHistoryCubit>().toggleFavorite(
                                entry,
                              );
                            },
                            onDelete: () {
                              context.read<PromptHistoryCubit>().delete(entry);
                            },
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              if (_keyboardFirst) ...[
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Text(
                    key: const ValueKey('prompt_history_keyboard_hint'),
                    l.promptHistoryKeyboardHint,
                    style: TextStyle(fontSize: 11, color: cs.outline),
                    textAlign: TextAlign.center,
                  ),
                ),
              ] else
                const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class _PromptHistorySearchField extends StatelessWidget {
  const _PromptHistorySearchField({
    required this.controller,
    required this.focusNode,
    required this.autofocus,
    required this.palette,
    required this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool autofocus;

  /// In the palette the field is the headline: larger text, no fill.
  final bool palette;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    return TextField(
      key: const ValueKey('prompt_history_search_field'),
      controller: controller,
      focusNode: focusNode,
      autofocus: autofocus,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: TextStyle(fontSize: palette ? 16 : 14),
      decoration: InputDecoration(
        isDense: true,
        hintText: l.promptHistorySearchHint,
        prefixIcon: Icon(Icons.search, size: 18, color: cs.outline),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 36,
          minHeight: 36,
        ),
        filled: !palette,
        fillColor: cs.surfaceContainerHigh,
        contentPadding: const EdgeInsets.symmetric(vertical: 8),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final bool selected;
  final String tooltip;
  final VoidCallback onTap;

  const _HeaderIconButton({
    super.key,
    required this.icon,
    required this.selected,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: selected ? cs.primaryContainer : cs.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            icon,
            size: 16,
            color: selected ? cs.onPrimaryContainer : cs.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _SortCycleButton extends StatelessWidget {
  final PromptSortOrder sortOrder;

  const _SortCycleButton({required this.sortOrder});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final label = switch (sortOrder) {
      PromptSortOrder.frequency => l.frequent,
      PromptSortOrder.recency => l.recent,
      PromptSortOrder.favoritesFirst => l.favorite,
    };
    final icon = switch (sortOrder) {
      PromptSortOrder.frequency => Icons.repeat,
      PromptSortOrder.recency => Icons.schedule,
      PromptSortOrder.favoritesFirst => Icons.star,
    };
    return Tooltip(
      message: label,
      child: TextButton.icon(
        key: const ValueKey('prompt_history_sort_button'),
        onPressed: context.read<PromptHistoryCubit>().cycleSortOrder,
        icon: Icon(icon, size: 14),
        label: Text(label),
        style: TextButton.styleFrom(
          minimumSize: const Size(0, 28),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          visualDensity: VisualDensity.compact,
          textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _PromptHistoryFilterMenu extends StatelessWidget {
  final PromptHistoryFilters filters;
  final ValueChanged<PromptHistoryFilters> onChanged;

  const _PromptHistoryFilterMenu({
    required this.filters,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          _FilterChipButton(
            key: const ValueKey('prompt_history_self_filter_chip'),
            label: AppLocalizations.of(context).promptHistoryFilterThisDevice,
            selected: filters.selfOnly,
            onTap: () =>
                onChanged(filters.copyWith(selfOnly: !filters.selfOnly)),
          ),
          _FilterChipButton(
            key: const ValueKey('prompt_history_project_filter_chip'),
            label: AppLocalizations.of(context).promptHistoryFilterThisProject,
            selected: filters.currentProjectOnly,
            onTap: () => onChanged(
              filters.copyWith(currentProjectOnly: !filters.currentProjectOnly),
            ),
          ),
          _FilterChipButton(
            key: const ValueKey('prompt_history_bridge_filter_chip'),
            label: AppLocalizations.of(context).promptHistoryFilterThisBridge,
            selected: filters.currentBridgeOnly,
            onTap: () => onChanged(
              filters.copyWith(currentBridgeOnly: !filters.currentBridgeOnly),
            ),
          ),
          _FilterChipButton(
            key: const ValueKey('prompt_history_favorites_filter_chip'),
            label: AppLocalizations.of(context).promptHistoryFilterFavorites,
            selected: filters.favoritesOnly,
            onTap: () => onChanged(
              filters.copyWith(favoritesOnly: !filters.favoritesOnly),
            ),
          ),
          _FilterChipButton(
            key: const ValueKey('prompt_history_commands_filter_chip'),
            label: AppLocalizations.of(context).promptHistoryFilterCommands,
            selected: filters.commandsOnly,
            onTap: () => onChanged(
              filters.copyWith(commandsOnly: !filters.commandsOnly),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChipButton({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
      selectedColor: cs.primaryContainer,
      checkmarkColor: cs.onPrimaryContainer,
    );
  }
}
