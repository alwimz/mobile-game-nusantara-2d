import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/game_models.dart';
import 'local_store_adapter.dart';
import 'seed_loader.dart';
import 'web_store_helpers.dart';

class WebLocalStore implements LocalStoreAdapter {
  static const _storageKey = 'nusantara_quest_local_state_v4';

  final SeedLoader seedLoader;
  final Future<SharedPreferences> Function() prefsProvider;

  SeedBundle? _seed;
  Map<String, dynamic>? _state;

  WebLocalStore({
    required this.seedLoader,
    Future<SharedPreferences> Function()? prefsProvider,
  }) : prefsProvider = prefsProvider ?? SharedPreferences.getInstance;

  @override
  Future<void> ensureInitialized() async {
    if (_state != null) return;
    _seed ??= await seedLoader.load();
    final prefs = await prefsProvider();
    final raw = prefs.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        _state = jsonDecode(raw) as Map<String, dynamic>;
        return;
      } catch (e) {
        debugPrint('Corrupt WebLocalStore JSON detected, re-seeding: $e');
      }
    }
    _state = buildInitialWebState(_seed!);
    await _persist();
  }

  Future<void> _persist() async {
    final prefs = await prefsProvider();
    await prefs.setString(_storageKey, jsonEncode(_state));
  }

  @override
  Future<List<WorldWithLevelsDto>> getWorldsWithLevels(
      {int? worldFilterId}) async {
    await ensureInitialized();
    final progressMap = _state!['level_progress'] as Map<String, dynamic>;
    final worlds = worldFilterId == null
        ? _seed!.worlds
        : _seed!.worlds.where((w) => w.id == worldFilterId).toList();

    return worlds.map((w) {
      final wLevels = _seed!.levels.where((l) => l.worldId == w.id).toList()
        ..sort((a, b) => a.levelNumber.compareTo(b.levelNumber));
      var starsSum = 0;
      final summaries = wLevels.map((l) {
        final p = progressMap[l.id] as Map<String, dynamic>? ?? {};
        final stars = p['stars_earned'] as int? ?? 0;
        starsSum += stars;
        return LevelSummaryDto(
          id: l.id,
          worldId: l.worldId,
          levelNumber: l.levelNumber,
          title: l.title,
          tribeLabel: l.tribeLabel,
          difficulty: l.difficulty,
          recommendedHeroId: l.recommendedHeroId,
          timeLimitSec: l.timeLimitSec,
          maxCoins: l.coins.length,
          bossId: l.boss?.id,
          bossName: l.boss?.name,
          isUnlocked: p['is_unlocked'] as bool? ?? false,
          isCompleted: p['is_completed'] as bool? ?? false,
          starsEarned: stars,
          bestScore: p['best_score'] as int? ?? 0,
          bestTimeRemaining: p['best_time_remaining'] as int? ?? 0,
          backgroundAsset: l.backgroundAsset,
          biomeLabel: l.biomeLabel,
          mechanicTags: l.mechanicTags,
          primaryTileType: l.primaryTileType,
        );
      }).toList();
      return WorldWithLevelsDto(
        world: w,
        levels: summaries,
        earnedStars: starsSum,
        maxStars: summaries.length * 3,
      );
    }).toList();
  }

  @override
  Future<LevelDefinitionDto> getLevelDefinition(String levelId) async {
    await ensureInitialized();
    final match = _seed!.levels.where((l) => l.id == levelId).toList();
    if (match.isEmpty) {
      throw DataLoadException('Level "$levelId" tidak ditemukan.');
    }
    return match.first;
  }

  @override
  Future<String?> getNextLevelId(String currentLevelId) async {
    await ensureInitialized();
    return _seed!.nextLevelId(currentLevelId);
  }

  @override
  Future<SaveRunResultDto> recordRunOutcome(SaveRunRequestDto req) async {
    await ensureInitialized();
    final runs = _state!['run_history'] as List<dynamic>;
    final prof = _state!['profile'] as Map<String, dynamic>;
    if (runs.any((r) => (r as Map<String, dynamic>)['run_id'] == req.runId)) {
      return SaveRunResultDto(
        wasDuplicate: true,
        newTotalCoins: prof['total_coins'] as int,
        newTotalStars: prof['total_stars'] as int,
        newTotalScore: prof['total_score'] as int,
        newlyUnlockedLevelId: null,
        newlyUnlockedCodexTitles: const [],
      );
    }

    final now = DateTime.now().toIso8601String();
    runs.add({
      'run_id': req.runId,
      'level_id': req.levelId,
      'hero_id': req.heroId,
      'score': req.score,
      'coins_collected': req.coinsCollected,
      'stars_earned': req.outcome == RunOutcome.victory ? req.starsEarned : 0,
      'time_remaining_sec': req.timeRemainingSec,
      'outcome': req.outcome == RunOutcome.victory ? 'victory' : 'game_over',
      'played_at': now,
    });
    prof['total_coins'] = (prof['total_coins'] as int) + req.coinsCollected;

    String? unlockedLevelId;
    final unlockedCodexTitles = <String>[];
    final progMap = _state!['level_progress'] as Map<String, dynamic>;

    if (req.outcome == RunOutcome.victory) {
      final cur = progMap[req.levelId] as Map<String, dynamic>;
      cur['is_unlocked'] = true;
      cur['is_completed'] = true;
      cur['stars_earned'] =
          (cur['stars_earned'] as int) > req.starsEarned
              ? cur['stars_earned']
              : req.starsEarned;
      cur['best_score'] = (cur['best_score'] as int) > req.score
          ? cur['best_score']
          : req.score;
      cur['best_time_remaining'] =
          (cur['best_time_remaining'] as int) > req.timeRemainingSec
              ? cur['best_time_remaining']
              : req.timeRemainingSec;

      final nextId = _seed!.nextLevelId(req.levelId);
      if (nextId != null) {
        final nextP = progMap[nextId] as Map<String, dynamic>?;
        if (nextP != null && nextP['is_unlocked'] != true) {
          nextP['is_unlocked'] = true;
          unlockedLevelId = nextId;
        }
      }

      final unlockedCodex =
          (_state!['unlocked_codex'] as List<dynamic>).cast<String>();
      for (final c in _seed!.codexRaw) {
        final cid = c['id'] as String;
        if (c['unlock_level_id'] == req.levelId && !unlockedCodex.contains(cid)) {
          unlockedCodex.add(cid);
          unlockedCodexTitles.add(c['title'] as String);
        }
      }
    }

    var totalStars = 0;
    var totalScore = 0;
    for (final v in progMap.values) {
      final m = v as Map<String, dynamic>;
      totalStars += m['stars_earned'] as int;
      totalScore += m['best_score'] as int;
    }
    prof['total_stars'] = totalStars;
    prof['total_score'] = totalScore;
    await _persist();

    return SaveRunResultDto(
      wasDuplicate: false,
      newTotalCoins: prof['total_coins'] as int,
      newTotalStars: totalStars,
      newTotalScore: totalScore,
      newlyUnlockedLevelId: unlockedLevelId,
      newlyUnlockedCodexTitles: unlockedCodexTitles,
    );
  }

  @override
  Future<ShopOverviewDto> getShopOverview() async {
    await ensureInitialized();
    final prof = _state!['profile'] as Map<String, dynamic>;
    final activeHero = prof['active_hero_id'] as String;
    final unlockedHeroes =
        (_state!['unlocked_heroes'] as List<dynamic>).cast<String>();
    final inv = _state!['inventory'] as Map<String, dynamic>;

    final heroes = _seed!.heroesRaw.map((h) {
      final id = h['id'] as String;
      return HeroDto(
        id: id,
        name: h['name'] as String,
        tribeOrigin: h['tribe_origin'] as String,
        skillName: h['skill_name'] as String,
        description: h['description'] as String,
        priceCoins: h['price_coins'] as int,
        baseHp: h['base_hp'] as int,
        speedMultiplier: (h['speed_multiplier'] as num).toDouble(),
        portraitAsset: h['portrait_asset'] as String,
        sheetAsset: h['sheet_asset'] as String,
        isUnlocked: unlockedHeroes.contains(id),
        isActive: id == activeHero,
      );
    }).toList();

    final pusaka = _seed!.pusakaRaw.map((p) {
      final id = p['id'] as String;
      final itemState = inv[id] as Map<String, dynamic>?;
      return PusakaItemDto(
        id: id,
        name: p['name'] as String,
        description: p['description'] as String,
        effectType: p['effect_type'] as String,
        effectValue: p['effect_value'] as int,
        priceCoins: p['price_coins'] as int,
        iconAsset: p['icon_asset'] as String,
        isOwned: itemState?['is_owned'] == true,
        isEquipped: itemState?['is_equipped'] == true,
      );
    }).toList();

    return ShopOverviewDto(
      totalCoins: prof['total_coins'] as int,
      activeHeroId: activeHero,
      heroes: heroes,
      pusakaItems: pusaka,
    );
  }

  @override
  Future<PurchaseResultDto> purchaseHero(String heroId) async {
    await ensureInitialized();
    final hero = _seed!.heroesRaw.firstWhere(
      (h) => h['id'] == heroId,
      orElse: () => throw const ValidationException('Ksatria tidak ditemukan.'),
    );
    final unlocked =
        (_state!['unlocked_heroes'] as List<dynamic>).cast<String>();
    if (unlocked.contains(heroId)) {
      throw const ValidationException('Ksatria ini sudah dimiliki.');
    }
    final price = hero['price_coins'] as int;
    final prof = _state!['profile'] as Map<String, dynamic>;
    final coins = prof['total_coins'] as int;
    if (coins < price) {
      throw InsufficientCoinsException(
        requiredCoins: price,
        currentCoins: coins,
      );
    }
    prof['total_coins'] = coins - price;
    prof['active_hero_id'] = heroId;
    unlocked.add(heroId);
    await _persist();
    return PurchaseResultDto(
      remainingCoins: prof['total_coins'] as int,
      itemId: heroId,
      itemName: hero['name'] as String,
    );
  }

  @override
  Future<PurchaseResultDto> purchasePusaka(String itemId) async {
    await ensureInitialized();
    final item = _seed!.pusakaRaw.firstWhere(
      (p) => p['id'] == itemId,
      orElse: () => throw const ValidationException('Pusaka tidak ditemukan.'),
    );
    final inv = _state!['inventory'] as Map<String, dynamic>;
    if ((inv[itemId] as Map<String, dynamic>?)?['is_owned'] == true) {
      throw const ValidationException('Pusaka ini sudah dimiliki.');
    }
    final price = item['price_coins'] as int;
    final prof = _state!['profile'] as Map<String, dynamic>;
    final coins = prof['total_coins'] as int;
    if (coins < price) {
      throw InsufficientCoinsException(
        requiredCoins: price,
        currentCoins: coins,
      );
    }
    prof['total_coins'] = coins - price;
    inv[itemId] = {'is_owned': true, 'is_equipped': true};
    await _persist();
    return PurchaseResultDto(
      remainingCoins: prof['total_coins'] as int,
      itemId: itemId,
      itemName: item['name'] as String,
    );
  }

  @override
  Future<void> selectActiveHero(String heroId) async {
    await ensureInitialized();
    final unlocked =
        (_state!['unlocked_heroes'] as List<dynamic>).cast<String>();
    if (!unlocked.contains(heroId)) {
      throw const ValidationException('Buka ksatria ini terlebih dahulu.');
    }
    (_state!['profile'] as Map<String, dynamic>)['active_hero_id'] = heroId;
    await _persist();
  }

  @override
  Future<void> toggleEquipPusaka(String itemId) async {
    await ensureInitialized();
    final inv = _state!['inventory'] as Map<String, dynamic>;
    final cur = inv[itemId] as Map<String, dynamic>?;
    if (cur == null || cur['is_owned'] != true) {
      throw const ValidationException('Pusaka belum dimiliki.');
    }
    cur['is_equipped'] = !(cur['is_equipped'] == true);
    await _persist();
  }

  @override
  Future<List<CodexEntryDto>> queryCodex({
    int? worldId,
    String searchQuery = '',
    CodexSort sort = CodexSort.unlockedFirst,
  }) async {
    await ensureInitialized();
    final unlocked =
        (_state!['unlocked_codex'] as List<dynamic>).cast<String>();
    return filterCodexWeb(
      _seed!,
      unlocked,
      worldId: worldId,
      searchQuery: searchQuery,
      sort: sort,
    );
  }

  @override
  Future<PaginatedRunsDto> getRunHistory({
    int? worldId,
    String? levelId,
    RunSort sort = RunSort.highestScore,
    int page = 1,
    int pageSize = 10,
  }) async {
    await ensureInitialized();
    final rawRuns =
        (_state!['run_history'] as List<dynamic>).cast<Map<String, dynamic>>();
    return filterRunHistoryWeb(
      _seed!,
      rawRuns,
      worldId: worldId,
      levelId: levelId,
      sort: sort,
      page: page,
      pageSize: pageSize,
    );
  }

  @override
  Future<PlayerSummaryDto> getPlayerSummary() async {
    await ensureInitialized();
    final prof = _state!['profile'] as Map<String, dynamic>;
    final activeId = prof['active_hero_id'] as String;
    final hero = _seed!.heroesRaw.firstWhere(
      (h) => h['id'] == activeId,
      orElse: () => _seed!.heroesRaw.first,
    );
    final progMap = _state!['level_progress'] as Map<String, dynamic>;
    final completedCount = progMap.values
        .where((v) => (v as Map<String, dynamic>)['is_completed'] == true)
        .length;

    return PlayerSummaryDto(
      nickname: prof['nickname'] as String,
      activeHeroId: activeId,
      activeHeroName: hero['name'] as String,
      activeHeroPortrait: hero['portrait_asset'] as String,
      totalCoins: prof['total_coins'] as int,
      totalScore: prof['total_score'] as int,
      totalStars: prof['total_stars'] as int,
      maxStars: _seed!.levels.length * 3,
      levelsCompleted: completedCount,
      totalLevels: _seed!.levels.length,
    );
  }

  @override
  Future<AppSettingsDto> getSettings() async {
    await ensureInitialized();
    final s = _state!['settings'] as Map<String, dynamic>;
    final size = ControlSize.values.firstWhere(
      (e) => e.name == s['control_size'],
      orElse: () => ControlSize.medium,
    );
    return AppSettingsDto(
      bgmVolume: (s['bgm_volume'] as num).toDouble(),
      sfxVolume: (s['sfx_volume'] as num).toDouble(),
      hapticEnabled: s['haptic_enabled'] as bool? ?? true,
      controlSize: size,
    );
  }

  @override
  Future<void> updateSettings(AppSettingsDto settings) async {
    await ensureInitialized();
    _state!['settings'] = {
      'bgm_volume': settings.bgmVolume.clamp(0.0, 1.0),
      'sfx_volume': settings.sfxVolume.clamp(0.0, 1.0),
      'haptic_enabled': settings.hapticEnabled,
      'control_size': settings.controlSize.name,
    };
    await _persist();
  }

  @override
  Future<void> updateNickname(String nickname) async {
    await ensureInitialized();
    final clean = nickname.trim();
    if (!RegExp(r'^[a-zA-Z0-9 ]{2,20}$').hasMatch(clean)) {
      throw const ValidationException(
        'Nama minimal 2 dan maksimal 20 karakter huruf, angka, atau spasi.',
      );
    }
    (_state!['profile'] as Map<String, dynamic>)['nickname'] = clean;
    await _persist();
  }

  @override
  Future<void> resetAllProgress() async {
    await ensureInitialized();
    _state = buildInitialWebState(_seed!);
    await _persist();
  }
}
