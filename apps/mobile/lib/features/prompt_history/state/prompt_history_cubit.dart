import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/logger.dart';
import '../../../services/bridge_service.dart';
import '../../../services/prompt_history_service.dart';
import 'prompt_history_state.dart';

/// Page size for prompt history pagination.
const _pageSize = 30;

/// Manages the prompt history bottom sheet state.
class PromptHistoryCubit extends Cubit<PromptHistoryState> {
  final PromptHistoryService _service;
  final BridgeService? _bridgeService;
  final String? _currentProjectPath;
  final String? _currentProjectId;
  final String? _currentBridgeId;

  PromptHistoryCubit(
    this._service, {
    BridgeService? bridgeService,
    String? currentProjectPath,
    String? currentProjectId,
    String? currentBridgeId,
    PromptHistoryFilters initialFilters = const PromptHistoryFilters(),
  }) : _bridgeService = bridgeService,
       _currentProjectPath = currentProjectPath,
       _currentProjectId = currentProjectId,
       _currentBridgeId = currentBridgeId,
       super(PromptHistoryState(filters: initialFilters));

  /// Bumped by every [load] so a slower, older result is dropped.
  int _loadGeneration = 0;

  Future<void> load({bool syncFirst = false}) async {
    final generation = ++_loadGeneration;
    emit(state.copyWith(isLoading: true));

    try {
      final bridge = _bridgeService;
      if (syncFirst && bridge != null && bridge.lastUrl != null) {
        final bridgeUrl = bridge.lastUrl!;
        final bridgeId =
            bridge.promptHistoryBridgeId ?? _service.bridgeIdForUrl(bridgeUrl);
        if (bridgeId != null) {
          await _service.syncBridge(
            PromptHistorySyncTarget(
              bridgeId: bridgeId,
              bridgeUrl: bridgeUrl,
              bridgeName: bridgeId,
            ),
          );
        }
      }

      final prompts = await _service.getPrompts(
        sort: state.sortOrder,
        filters: state.filters,
        currentProjectPath: _currentProjectPath,
        currentProjectId: _currentProjectId,
        currentBridgeId: _currentBridgeId,
        query: state.query,
        limit: _pageSize,
        offset: 0,
      );
      if (isClosed || generation != _loadGeneration) return;

      emit(
        state.copyWith(
          prompts: prompts,
          isLoading: false,
          hasMore: prompts.length >= _pageSize,
        ),
      );
    } catch (e) {
      logger.error('[PromptHistoryCubit] load failed', e);
      if (isClosed || generation != _loadGeneration) return;
      emit(state.copyWith(isLoading: false));
    }
  }

  Future<void> loadMore() async {
    if (!state.hasMore || state.isLoading) return;

    final generation = _loadGeneration;
    emit(state.copyWith(isLoading: true));

    try {
      final prompts = await _service.getPrompts(
        sort: state.sortOrder,
        filters: state.filters,
        currentProjectPath: _currentProjectPath,
        currentProjectId: _currentProjectId,
        currentBridgeId: _currentBridgeId,
        query: state.query,
        limit: _pageSize,
        offset: state.prompts.length,
      );
      if (isClosed || generation != _loadGeneration) return;

      emit(
        state.copyWith(
          prompts: [...state.prompts, ...prompts],
          isLoading: false,
          hasMore: prompts.length >= _pageSize,
        ),
      );
    } catch (e) {
      logger.error('[PromptHistoryCubit] loadMore failed', e);
      if (isClosed || generation != _loadGeneration) return;
      emit(state.copyWith(isLoading: false));
    }
  }

  Future<void> cycleSortOrder() async {
    final next = switch (state.sortOrder) {
      PromptSortOrder.frequency => PromptSortOrder.recency,
      PromptSortOrder.recency => PromptSortOrder.favoritesFirst,
      PromptSortOrder.favoritesFirst => PromptSortOrder.frequency,
    };
    emit(state.copyWith(sortOrder: next));
    await load();
  }

  /// Narrows the list to prompts containing [query].
  Future<void> setQuery(String query) async {
    if (query == state.query) return;
    emit(state.copyWith(query: query));
    await load();
  }

  Future<void> restorePreferences({
    required PromptHistoryFilters filters,
    required bool filtersExpanded,
    bool syncFirst = false,
  }) async {
    emit(state.copyWith(filters: filters, filtersExpanded: filtersExpanded));
    await load(syncFirst: syncFirst);
  }

  Future<void> toggleFiltersExpanded() async {
    final next = !state.filtersExpanded;
    await _service.setFiltersExpanded(next);
    emit(state.copyWith(filtersExpanded: next));
  }

  Future<void> setFilters(
    PromptHistoryFilters filters, {
    bool persist = true,
    bool syncFirst = false,
  }) async {
    if (persist) {
      await _service.setDefaultFilters(filters);
    }
    emit(state.copyWith(filters: filters));
    await load(syncFirst: syncFirst);
  }

  Future<void> toggleFavorite(PromptHistoryEntry entry) async {
    await _service.toggleFavorite(
      entry.id,
      sources: entry.sources,
      bridgeService: _bridgeService,
    );
    await load();
  }

  Future<void> delete(PromptHistoryEntry entry) async {
    await _service.delete(
      entry.id,
      sources: entry.sources,
      bridgeService: _bridgeService,
    );
    await load();
  }
}
