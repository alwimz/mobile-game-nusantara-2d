export 'level_models.dart';

/// Custom domain exceptions for atomic validation and UI feedback.
class InsufficientCoinsException implements Exception {
  final int requiredCoins;
  final int currentCoins;
  const InsufficientCoinsException({
    required this.requiredCoins,
    required this.currentCoins,
  });

  int get missingCoins => requiredCoins - currentCoins;

  @override
  String toString() =>
      'Koin tidak cukup. Butuh $missingCoins koin lagi untuk membuka item ini.';
}

class ValidationException implements Exception {
  final String message;
  const ValidationException(this.message);

  @override
  String toString() => message;
}

class DataLoadException implements Exception {
  final String message;
  const DataLoadException(this.message);

  @override
  String toString() => message;
}

enum RunOutcome { victory, gameOver }

enum CodexSort { unlockedFirst, titleAsc, worldOrder }

enum RunSort { highestScore, fastestTime, newest }

enum ControlSize { small, medium, large }

class WorldDto {
  final int id;
  final String code;
  final String name;
  final String islandName;
  final String tribeName;
  final String themeKey;
  final String cardAsset;
  final int unlockStarsRequired;
  final int sortOrder;

  const WorldDto({
    required this.id,
    required this.code,
    required this.name,
    required this.islandName,
    required this.tribeName,
    required this.themeKey,
    required this.cardAsset,
    required this.unlockStarsRequired,
    required this.sortOrder,
  });

  factory WorldDto.fromJson(Map<String, dynamic> json) => WorldDto(
        id: json['id'] as int,
        code: json['code'] as String,
        name: json['name'] as String,
        islandName: json['island_name'] as String,
        tribeName: json['tribe_name'] as String,
        themeKey: json['theme_key'] as String,
        cardAsset: json['card_asset'] as String,
        unlockStarsRequired: json['unlock_stars_required'] as int,
        sortOrder: json['sort_order'] as int,
      );
}

class LevelSummaryDto {
  final String id;
  final int worldId;
  final int levelNumber;
  final String title;
  final String tribeLabel;
  final String difficulty;
  final String recommendedHeroId;
  final int timeLimitSec;
  final int maxCoins;
  final String? bossId;
  final String? bossName;
  final bool isUnlocked;
  final bool isCompleted;
  final int starsEarned;
  final int bestScore;
  final int bestTimeRemaining;
  final String backgroundAsset;
  final String biomeLabel;
  final List<String> mechanicTags;
  final String primaryTileType;

  const LevelSummaryDto({
    required this.id,
    required this.worldId,
    required this.levelNumber,
    required this.title,
    required this.tribeLabel,
    required this.difficulty,
    required this.recommendedHeroId,
    required this.timeLimitSec,
    required this.maxCoins,
    required this.bossId,
    required this.bossName,
    required this.isUnlocked,
    required this.isCompleted,
    required this.starsEarned,
    required this.bestScore,
    required this.bestTimeRemaining,
    this.backgroundAsset = '',
    this.biomeLabel = 'Lembah Nusantara',
    this.mechanicTags = const [],
    this.primaryTileType = 'grass_terracotta',
  });
}

class WorldWithLevelsDto {
  final WorldDto world;
  final List<LevelSummaryDto> levels;
  final int earnedStars;
  final int maxStars;

  const WorldWithLevelsDto({
    required this.world,
    required this.levels,
    required this.earnedStars,
    required this.maxStars,
  });
}

class HeroDto {
  final String id;
  final String name;
  final String tribeOrigin;
  final String skillName;
  final String description;
  final int priceCoins;
  final int baseHp;
  final double speedMultiplier;
  final String portraitAsset;
  final String sheetAsset;
  final bool isUnlocked;
  final bool isActive;

  const HeroDto({
    required this.id,
    required this.name,
    required this.tribeOrigin,
    required this.skillName,
    required this.description,
    required this.priceCoins,
    required this.baseHp,
    required this.speedMultiplier,
    required this.portraitAsset,
    required this.sheetAsset,
    required this.isUnlocked,
    required this.isActive,
  });
}

class PusakaItemDto {
  final String id;
  final String name;
  final String description;
  final String effectType;
  final int effectValue;
  final int priceCoins;
  final String iconAsset;
  final bool isOwned;
  final bool isEquipped;

  const PusakaItemDto({
    required this.id,
    required this.name,
    required this.description,
    required this.effectType,
    required this.effectValue,
    required this.priceCoins,
    required this.iconAsset,
    required this.isOwned,
    required this.isEquipped,
  });
}

class ShopOverviewDto {
  final int totalCoins;
  final String activeHeroId;
  final List<HeroDto> heroes;
  final List<PusakaItemDto> pusakaItems;

  const ShopOverviewDto({
    required this.totalCoins,
    required this.activeHeroId,
    required this.heroes,
    required this.pusakaItems,
  });
}

class PurchaseResultDto {
  final int remainingCoins;
  final String itemId;
  final String itemName;

  const PurchaseResultDto({
    required this.remainingCoins,
    required this.itemId,
    required this.itemName,
  });
}

class CodexEntryDto {
  final String id;
  final int worldId;
  final String title;
  final String category;
  final String islandTribe;
  final String summary;
  final String detailBody;
  final String imageAsset;
  final String unlockLevelId;
  final bool isUnlocked;

  const CodexEntryDto({
    required this.id,
    required this.worldId,
    required this.title,
    required this.category,
    required this.islandTribe,
    required this.summary,
    required this.detailBody,
    required this.imageAsset,
    required this.unlockLevelId,
    required this.isUnlocked,
  });
}

class SaveRunRequestDto {
  final String runId;
  final String levelId;
  final String heroId;
  final int score;
  final int coinsCollected;
  final int starsEarned;
  final int timeRemainingSec;
  final RunOutcome outcome;

  const SaveRunRequestDto({
    required this.runId,
    required this.levelId,
    required this.heroId,
    required this.score,
    required this.coinsCollected,
    required this.starsEarned,
    required this.timeRemainingSec,
    required this.outcome,
  });
}

class SaveRunResultDto {
  final bool wasDuplicate;
  final int newTotalCoins;
  final int newTotalStars;
  final int newTotalScore;
  final String? newlyUnlockedLevelId;
  final List<String> newlyUnlockedCodexTitles;

  const SaveRunResultDto({
    required this.wasDuplicate,
    required this.newTotalCoins,
    required this.newTotalStars,
    required this.newTotalScore,
    required this.newlyUnlockedLevelId,
    required this.newlyUnlockedCodexTitles,
  });
}

class RunHistoryEntryDto {
  final String runId;
  final String levelId;
  final String levelTitle;
  final int worldId;
  final String heroId;
  final String heroName;
  final String heroPortraitAsset;
  final int score;
  final int coinsCollected;
  final int starsEarned;
  final int timeRemainingSec;
  final RunOutcome outcome;
  final DateTime playedAt;

  const RunHistoryEntryDto({
    required this.runId,
    required this.levelId,
    required this.levelTitle,
    required this.worldId,
    required this.heroId,
    required this.heroName,
    required this.heroPortraitAsset,
    required this.score,
    required this.coinsCollected,
    required this.starsEarned,
    required this.timeRemainingSec,
    required this.outcome,
    required this.playedAt,
  });
}

class PaginatedRunsDto {
  final List<RunHistoryEntryDto> items;
  final int page;
  final int pageSize;
  final int totalItems;

  const PaginatedRunsDto({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.totalItems,
  });

  int get totalPages =>
      totalItems == 0 ? 1 : ((totalItems - 1) ~/ pageSize) + 1;
}

class PlayerSummaryDto {
  final String nickname;
  final String activeHeroId;
  final String activeHeroName;
  final String activeHeroPortrait;
  final int totalCoins;
  final int totalScore;
  final int totalStars;
  final int maxStars;
  final int levelsCompleted;
  final int totalLevels;

  const PlayerSummaryDto({
    required this.nickname,
    required this.activeHeroId,
    required this.activeHeroName,
    required this.activeHeroPortrait,
    required this.totalCoins,
    required this.totalScore,
    required this.totalStars,
    required this.maxStars,
    required this.levelsCompleted,
    required this.totalLevels,
  });
}

class AppSettingsDto {
  final double bgmVolume;
  final double sfxVolume;
  final bool hapticEnabled;
  final ControlSize controlSize;

  const AppSettingsDto({
    required this.bgmVolume,
    required this.sfxVolume,
    required this.hapticEnabled,
    required this.controlSize,
  });

  AppSettingsDto copyWith({
    double? bgmVolume,
    double? sfxVolume,
    bool? hapticEnabled,
    ControlSize? controlSize,
  }) =>
      AppSettingsDto(
        bgmVolume: (bgmVolume ?? this.bgmVolume).clamp(0.0, 1.0),
        sfxVolume: (sfxVolume ?? this.sfxVolume).clamp(0.0, 1.0),
        hapticEnabled: hapticEnabled ?? this.hapticEnabled,
        controlSize: controlSize ?? this.controlSize,
      );
}
