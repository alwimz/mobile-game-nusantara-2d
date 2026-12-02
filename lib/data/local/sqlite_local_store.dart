import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../domain/models/game_models.dart';
import 'local_store_adapter.dart';
import 'seed_loader.dart';
import 'sqlite_queries.dart';
import 'sqlite_schema.dart';
import 'sqlite_shop_queries.dart';

class SqliteLocalStore implements LocalStoreAdapter {
  final SeedLoader seedLoader;
  final DatabaseFactory? databaseFactoryOverride;
  final String? dbPathOverride;

  Database? _db;
  SeedBundle? _seed;

  SqliteLocalStore({
    required this.seedLoader,
    this.databaseFactoryOverride,
    this.dbPathOverride,
  });

  Future<Database> _getDb() async {
    await ensureInitialized();
    return _db!;
  }

  @override
  Future<void> ensureInitialized() async {
    if (_db != null && _db!.isOpen) return;
    _seed ??= await seedLoader.load();

    final factory = databaseFactoryOverride ?? databaseFactory;
    final dbPath = dbPathOverride ??
        p.join(await getDatabasesPath(), 'nusantara_quest_v4.db');

    _db = await factory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: 1,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onOpen: (db) async {
          try {
            // Use rawQuery (not execute) because these PRAGMAs return a row and crash Android sqflite.
            await db.rawQuery('PRAGMA journal_mode = WAL');
            await db.rawQuery('PRAGMA busy_timeout = 5000');
          } catch (e) {
            debugPrint('Optional SQLite PRAGMA skipped: $e');
          }
        },
        onCreate: (db, version) async {
          await createNusantaraSchema(db);
          await seedNusantaraData(db, _seed!);
        },
      ),
    );
  }

  @override
  Future<List<WorldWithLevelsDto>> getWorldsWithLevels(
      {int? worldFilterId}) async {
    final db = await _getDb();
    final worldsRows = await db.query(
      'worlds',
      where: worldFilterId != null ? 'id = ?' : null,
      whereArgs: worldFilterId != null ? [worldFilterId] : null,
      orderBy: 'sort_order ASC',
    );
    final result = <WorldWithLevelsDto>[];
    for (final wRow in worldsRows) {
      final world = WorldDto(
        id: wRow['id'] as int,
        code: wRow['code'] as String,
        name: wRow['name'] as String,
        islandName: wRow['island_name'] as String,
        tribeName: wRow['tribe_name'] as String,
        themeKey: wRow['theme_key'] as String,
        cardAsset: wRow['card_asset'] as String,
        unlockStarsRequired: wRow['unlock_stars_required'] as int,
        sortOrder: wRow['sort_order'] as int,
      );
      final lvlRows = await db.rawQuery('''
        SELECT l.*, p.is_unlocked, p.is_completed, p.stars_earned, p.best_score, p.best_time_remaining
        FROM levels l
        JOIN level_progress p ON p.level_id = l.id
        WHERE l.world_id = ?
        ORDER BY l.level_number ASC
      ''', [world.id]);

      var earnedStars = 0;
      final seedById = {
        for (final s in _seed?.levels ?? const <LevelDefinitionDto>[]) s.id: s,
      };
      final levels = lvlRows.map((r) {
        final stars = r['stars_earned'] as int;
        earnedStars += stars;
        final id = r['id'] as String;
        final def = seedById[id];
        return LevelSummaryDto(
          id: id,
          worldId: r['world_id'] as int,
          levelNumber: r['level_number'] as int,
          title: r['title'] as String,
          tribeLabel: r['tribe_label'] as String,
          difficulty: (r['difficulty'] as String?) ?? 'Sedang',
          recommendedHeroId: r['recommended_hero_id'] as String,
          timeLimitSec: r['time_limit_sec'] as int,
          maxCoins: r['max_coins'] as int,
          bossId: r['boss_id'] as String?,
          bossName: r['boss_name'] as String?,
          isUnlocked: (r['is_unlocked'] as int) == 1,
          isCompleted: (r['is_completed'] as int) == 1,
          starsEarned: stars,
          bestScore: r['best_score'] as int,
          bestTimeRemaining: r['best_time_remaining'] as int,
          backgroundAsset: def?.backgroundAsset ?? '',
          biomeLabel: def?.biomeLabel ?? 'Lembah Nusantara',
          mechanicTags: def?.mechanicTags ?? const [],
          primaryTileType: def?.primaryTileType ?? 'grass_terracotta',
        );
      }).toList();

      result.add(WorldWithLevelsDto(
        world: world,
        levels: levels,
        earnedStars: earnedStars,
        maxStars: levels.length * 3,
      ));
    }
    return result;
  }

  @override
  Future<LevelDefinitionDto> getLevelDefinition(String levelId) async {
    _seed ??= await seedLoader.load();
    final match = _seed!.levels.where((l) => l.id == levelId).toList();
    if (match.isEmpty) {
      throw DataLoadException('Level "$levelId" tidak ditemukan.');
    }
    return match.first;
  }

  @override
  Future<String?> getNextLevelId(String currentLevelId) async {
    _seed ??= await seedLoader.load();
    return _seed!.nextLevelId(currentLevelId);
  }

  @override
  Future<SaveRunResultDto> recordRunOutcome(SaveRunRequestDto req) async {
    final db = await _getDb();
    return recordRunOutcomeInSqlite(db, req, _seed!);
  }

  @override
  Future<ShopOverviewDto> getShopOverview() async =>
      getShopOverviewFromSqlite(await _getDb());

  @override
  Future<PurchaseResultDto> purchaseHero(String heroId) async =>
      purchaseHeroInSqlite(await _getDb(), heroId);

  @override
  Future<PurchaseResultDto> purchasePusaka(String itemId) async =>
      purchasePusakaInSqlite(await _getDb(), itemId);

  @override
  Future<void> selectActiveHero(String heroId) async {
    final db = await _getDb();
    final rows =
        await db.query('heroes', where: 'id = ?', whereArgs: [heroId]);
    if (rows.isEmpty || (rows.first['is_unlocked'] as int) == 0) {
      throw const ValidationException('Buka ksatria ini terlebih dahulu.');
    }
    await db.update(
      'player_profiles',
      {
        'active_hero_id': heroId,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = 1',
    );
  }

  @override
  Future<void> toggleEquipPusaka(String itemId) async {
    final db = await _getDb();
    final rows = await db.query('player_inventory',
        where: 'item_id = ?', whereArgs: [itemId]);
    if (rows.isEmpty || (rows.first['is_owned'] as int) == 0) {
      throw const ValidationException('Pusaka belum dimiliki.');
    }
    final nextVal = (rows.first['is_equipped'] as int) == 1 ? 0 : 1;
    await db.update(
      'player_inventory',
      {'is_equipped': nextVal},
      where: 'item_id = ?',
      whereArgs: [itemId],
    );
  }

  @override
  Future<List<CodexEntryDto>> queryCodex({
    int? worldId,
    String searchQuery = '',
    CodexSort sort = CodexSort.unlockedFirst,
  }) async {
    final db = await _getDb();
    return queryCodexFromSqlite(
      db,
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
    final db = await _getDb();
    return queryRunHistoryFromSqlite(
      db,
      worldId: worldId,
      levelId: levelId,
      sort: sort,
      page: page,
      pageSize: pageSize,
    );
  }

  @override
  Future<PlayerSummaryDto> getPlayerSummary() async =>
      getPlayerSummaryFromSqlite(await _getDb());

  @override
  Future<AppSettingsDto> getSettings() async {
    final db = await _getDb();
    final row = (await db.query('app_settings', where: 'id = 1')).first;
    final sizeStr = row['control_size'] as String;
    final size = ControlSize.values.firstWhere(
      (e) => e.name == sizeStr,
      orElse: () => ControlSize.medium,
    );
    return AppSettingsDto(
      bgmVolume: (row['bgm_volume'] as num).toDouble(),
      sfxVolume: (row['sfx_volume'] as num).toDouble(),
      hapticEnabled: (row['haptic_enabled'] as int) == 1,
      controlSize: size,
    );
  }

  @override
  Future<void> updateSettings(AppSettingsDto settings) async {
    final db = await _getDb();
    await db.update(
      'app_settings',
      {
        'bgm_volume': settings.bgmVolume.clamp(0.0, 1.0),
        'sfx_volume': settings.sfxVolume.clamp(0.0, 1.0),
        'haptic_enabled': settings.hapticEnabled ? 1 : 0,
        'control_size': settings.controlSize.name,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = 1',
    );
  }

  @override
  Future<void> updateNickname(String nickname) async {
    final clean = nickname.trim();
    if (!RegExp(r'^[a-zA-Z0-9 ]{2,20}$').hasMatch(clean)) {
      throw const ValidationException(
        'Nama minimal 2 dan maksimal 20 karakter huruf, angka, atau spasi.',
      );
    }
    final db = await _getDb();
    await db.update(
      'player_profiles',
      {
        'nickname': clean,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = 1',
    );
  }

  @override
  Future<void> resetAllProgress() async {
    final db = await _getDb();
    _seed ??= await seedLoader.load();
    await db.transaction((txn) async {
      await txn.delete('run_history');
      await txn.delete('level_progress');
      await txn.delete('player_inventory');
      await txn.delete('cultural_codex');
      await txn.delete('player_profiles');
      await txn.delete('heroes');
      await txn.delete('pusaka_items');
      await txn.delete('levels');
      await txn.delete('worlds');
      await txn.delete('app_settings');
      await seedNusantaraData(txn, _seed!);
    });
    debugPrint('Game progress reset cleanly in SQLite WAL store.');
  }

  Future<void> close() async {
    if (_db != null && _db!.isOpen) {
      await _db!.close();
    }
  }
}
