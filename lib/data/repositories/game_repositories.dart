import '../../domain/models/game_models.dart';
import '../local/local_store_adapter.dart';

class CampaignRepository {
  final LocalStoreAdapter _store;
  const CampaignRepository(this._store);

  Future<List<WorldWithLevelsDto>> getWorldsWithLevels({int? worldFilterId}) =>
      _store.getWorldsWithLevels(worldFilterId: worldFilterId);

  Future<LevelDefinitionDto> getLevelDefinition(String levelId) =>
      _store.getLevelDefinition(levelId);

  Future<String?> getNextLevelId(String currentLevelId) =>
      _store.getNextLevelId(currentLevelId);

  Future<SaveRunResultDto> recordRunOutcome(SaveRunRequestDto req) =>
      _store.recordRunOutcome(req);
}

class ShopRepository {
  final LocalStoreAdapter _store;
  const ShopRepository(this._store);

  Future<ShopOverviewDto> getShopOverview() => _store.getShopOverview();

  Future<PurchaseResultDto> purchaseHero(String heroId) =>
      _store.purchaseHero(heroId);

  Future<PurchaseResultDto> purchasePusaka(String itemId) =>
      _store.purchasePusaka(itemId);

  Future<void> selectActiveHero(String heroId) =>
      _store.selectActiveHero(heroId);

  Future<void> toggleEquipPusaka(String itemId) =>
      _store.toggleEquipPusaka(itemId);
}

class CodexRepository {
  final LocalStoreAdapter _store;
  const CodexRepository(this._store);

  Future<List<CodexEntryDto>> queryCodex({
    int? worldId,
    String searchQuery = '',
    CodexSort sort = CodexSort.unlockedFirst,
  }) =>
      _store.queryCodex(
        worldId: worldId,
        searchQuery: searchQuery,
        sort: sort,
      );
}

class LeaderboardRepository {
  final LocalStoreAdapter _store;
  const LeaderboardRepository(this._store);

  Future<PaginatedRunsDto> getRunHistory({
    int? worldId,
    String? levelId,
    RunSort sort = RunSort.highestScore,
    int page = 1,
    int pageSize = 10,
  }) =>
      _store.getRunHistory(
        worldId: worldId,
        levelId: levelId,
        sort: sort,
        page: page,
        pageSize: pageSize,
      );

  Future<PlayerSummaryDto> getPlayerSummary() => _store.getPlayerSummary();
}

class SettingsRepository {
  final LocalStoreAdapter _store;
  const SettingsRepository(this._store);

  Future<AppSettingsDto> getSettings() => _store.getSettings();

  Future<void> updateSettings(AppSettingsDto settings) =>
      _store.updateSettings(settings);

  Future<void> updateNickname(String nickname) =>
      _store.updateNickname(nickname);

  Future<void> resetAllProgress() => _store.resetAllProgress();
}
