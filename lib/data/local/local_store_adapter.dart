import '../../domain/models/game_models.dart';

abstract class LocalStoreAdapter {
  Future<void> ensureInitialized();

  Future<List<WorldWithLevelsDto>> getWorldsWithLevels({int? worldFilterId});

  Future<LevelDefinitionDto> getLevelDefinition(String levelId);

  Future<String?> getNextLevelId(String currentLevelId);

  Future<SaveRunResultDto> recordRunOutcome(SaveRunRequestDto req);

  Future<ShopOverviewDto> getShopOverview();

  Future<PurchaseResultDto> purchaseHero(String heroId);

  Future<PurchaseResultDto> purchasePusaka(String itemId);

  Future<void> selectActiveHero(String heroId);

  Future<void> toggleEquipPusaka(String itemId);

  Future<List<CodexEntryDto>> queryCodex({
    int? worldId,
    String searchQuery = '',
    CodexSort sort = CodexSort.unlockedFirst,
  });

  Future<PaginatedRunsDto> getRunHistory({
    int? worldId,
    String? levelId,
    RunSort sort = RunSort.highestScore,
    int page = 1,
    int pageSize = 10,
  });

  Future<PlayerSummaryDto> getPlayerSummary();

  Future<AppSettingsDto> getSettings();

  Future<void> updateSettings(AppSettingsDto settings);

  Future<void> updateNickname(String nickname);

  Future<void> resetAllProgress();
}
