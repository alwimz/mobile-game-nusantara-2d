import 'package:sqflite/sqflite.dart';
import 'seed_loader.dart';

Future<void> createNusantaraSchema(Database db) async {
  await db.execute('''
    CREATE TABLE worlds (
      id INTEGER PRIMARY KEY,
      code TEXT NOT NULL,
      name TEXT NOT NULL,
      island_name TEXT NOT NULL,
      tribe_name TEXT NOT NULL,
      theme_key TEXT NOT NULL,
      card_asset TEXT NOT NULL,
      unlock_stars_required INTEGER NOT NULL,
      sort_order INTEGER NOT NULL
    )
  ''');
  await db.execute('''
    CREATE TABLE heroes (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      tribe_origin TEXT NOT NULL,
      skill_name TEXT NOT NULL,
      description TEXT NOT NULL,
      price_coins INTEGER NOT NULL,
      base_hp INTEGER NOT NULL,
      speed_multiplier REAL NOT NULL,
      portrait_asset TEXT NOT NULL,
      sheet_asset TEXT NOT NULL,
      is_unlocked INTEGER NOT NULL DEFAULT 0
    )
  ''');
  await db.execute('''
    CREATE TABLE pusaka_items (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      description TEXT NOT NULL,
      effect_type TEXT NOT NULL,
      effect_value INTEGER NOT NULL,
      price_coins INTEGER NOT NULL,
      icon_asset TEXT NOT NULL
    )
  ''');
  await db.execute('''
    CREATE TABLE levels (
      id TEXT PRIMARY KEY,
      world_id INTEGER NOT NULL,
      level_number INTEGER NOT NULL,
      title TEXT NOT NULL,
      tribe_label TEXT NOT NULL,
      difficulty TEXT NOT NULL DEFAULT 'Sedang',
      recommended_hero_id TEXT NOT NULL,
      time_limit_sec INTEGER NOT NULL,
      max_coins INTEGER NOT NULL,
      boss_id TEXT,
      boss_name TEXT,
      is_default_unlocked INTEGER NOT NULL DEFAULT 0,
      FOREIGN KEY (world_id) REFERENCES worlds(id)
    )
  ''');
  await db.execute('''
    CREATE TABLE player_profiles (
      id INTEGER PRIMARY KEY CHECK (id = 1),
      nickname TEXT NOT NULL,
      active_hero_id TEXT NOT NULL,
      total_coins INTEGER NOT NULL DEFAULT 0,
      total_score INTEGER NOT NULL DEFAULT 0,
      total_stars INTEGER NOT NULL DEFAULT 0,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (active_hero_id) REFERENCES heroes(id)
    )
  ''');
  await db.execute('''
    CREATE TABLE level_progress (
      level_id TEXT PRIMARY KEY,
      is_unlocked INTEGER NOT NULL DEFAULT 0,
      is_completed INTEGER NOT NULL DEFAULT 0,
      stars_earned INTEGER NOT NULL DEFAULT 0,
      best_score INTEGER NOT NULL DEFAULT 0,
      best_time_remaining INTEGER NOT NULL DEFAULT 0,
      completed_at TEXT,
      FOREIGN KEY (level_id) REFERENCES levels(id)
    )
  ''');
  await db.execute('''
    CREATE TABLE player_inventory (
      item_id TEXT PRIMARY KEY,
      is_owned INTEGER NOT NULL DEFAULT 0,
      is_equipped INTEGER NOT NULL DEFAULT 0,
      acquired_at TEXT,
      FOREIGN KEY (item_id) REFERENCES pusaka_items(id)
    )
  ''');
  await db.execute('''
    CREATE TABLE cultural_codex (
      id TEXT PRIMARY KEY,
      world_id INTEGER NOT NULL,
      title TEXT NOT NULL,
      category TEXT NOT NULL,
      island_tribe TEXT NOT NULL,
      summary TEXT NOT NULL,
      detail_body TEXT NOT NULL,
      image_asset TEXT NOT NULL,
      unlock_level_id TEXT NOT NULL,
      is_unlocked INTEGER NOT NULL DEFAULT 0,
      FOREIGN KEY (world_id) REFERENCES worlds(id)
    )
  ''');
  await db.execute('''
    CREATE TABLE run_history (
      run_id TEXT PRIMARY KEY,
      level_id TEXT NOT NULL,
      hero_id TEXT NOT NULL,
      score INTEGER NOT NULL,
      coins_collected INTEGER NOT NULL,
      stars_earned INTEGER NOT NULL,
      time_remaining_sec INTEGER NOT NULL,
      outcome TEXT NOT NULL,
      played_at TEXT NOT NULL,
      FOREIGN KEY (level_id) REFERENCES levels(id),
      FOREIGN KEY (hero_id) REFERENCES heroes(id)
    )
  ''');
  await db.execute('''
    CREATE TABLE app_settings (
      id INTEGER PRIMARY KEY CHECK (id = 1),
      bgm_volume REAL NOT NULL DEFAULT 0.7,
      sfx_volume REAL NOT NULL DEFAULT 0.85,
      haptic_enabled INTEGER NOT NULL DEFAULT 1,
      control_size TEXT NOT NULL DEFAULT 'medium',
      updated_at TEXT NOT NULL
    )
  ''');

  await db.execute(
      'CREATE INDEX idx_levels_world ON levels(world_id, level_number)');
  await db.execute(
      'CREATE INDEX idx_codex_world_unlocked ON cultural_codex(world_id, is_unlocked, title)');
  await db.execute(
      'CREATE INDEX idx_run_history_filter ON run_history(level_id, outcome, score DESC, played_at DESC)');
}

Future<void> seedNusantaraData(DatabaseExecutor db, SeedBundle seed) async {
  final now = DateTime.now().toIso8601String();
  for (final w in seed.worlds) {
    await db.insert('worlds', {
      'id': w.id,
      'code': w.code,
      'name': w.name,
      'island_name': w.islandName,
      'tribe_name': w.tribeName,
      'theme_key': w.themeKey,
      'card_asset': w.cardAsset,
      'unlock_stars_required': w.unlockStarsRequired,
      'sort_order': w.sortOrder,
    });
  }
  for (final h in seed.heroesRaw) {
    await db.insert('heroes', {
      'id': h['id'],
      'name': h['name'],
      'tribe_origin': h['tribe_origin'],
      'skill_name': h['skill_name'],
      'description': h['description'],
      'price_coins': h['price_coins'],
      'base_hp': h['base_hp'],
      'speed_multiplier': h['speed_multiplier'],
      'portrait_asset': h['portrait_asset'],
      'sheet_asset': h['sheet_asset'],
      'is_unlocked': (h['is_default_unlocked'] as bool? ?? false) ? 1 : 0,
    });
  }
  for (final item in seed.pusakaRaw) {
    await db.insert('pusaka_items', {
      'id': item['id'],
      'name': item['name'],
      'description': item['description'],
      'effect_type': item['effect_type'],
      'effect_value': item['effect_value'],
      'price_coins': item['price_coins'],
      'icon_asset': item['icon_asset'],
    });
    await db.insert('player_inventory', {
      'item_id': item['id'],
      'is_owned': 0,
      'is_equipped': 0,
      'acquired_at': null,
    });
  }
  for (final lvl in seed.levels) {
    final isDefaultOpen = lvl.id == '1-1' || lvl.id == '3-1';
    await db.insert('levels', {
      'id': lvl.id,
      'world_id': lvl.worldId,
      'level_number': lvl.levelNumber,
      'title': lvl.title,
      'tribe_label': lvl.tribeLabel,
      'difficulty': lvl.difficulty,
      'recommended_hero_id': lvl.recommendedHeroId,
      'time_limit_sec': lvl.timeLimitSec,
      'max_coins': lvl.coins.length,
      'boss_id': lvl.boss?.id,
      'boss_name': lvl.boss?.name,
      'is_default_unlocked': isDefaultOpen ? 1 : 0,
    });
    await db.insert('level_progress', {
      'level_id': lvl.id,
      'is_unlocked': isDefaultOpen ? 1 : 0,
      'is_completed': 0,
      'stars_earned': 0,
      'best_score': 0,
      'best_time_remaining': 0,
      'completed_at': null,
    });
  }
  for (final c in seed.codexRaw) {
    await db.insert('cultural_codex', {
      'id': c['id'],
      'world_id': c['world_id'],
      'title': c['title'],
      'category': c['category'],
      'island_tribe': c['island_tribe'],
      'summary': c['summary'],
      'detail_body': c['detail_body'],
      'image_asset': c['image_asset'],
      'unlock_level_id': c['unlock_level_id'],
      'is_unlocked': (c['is_default_unlocked'] as bool? ?? false) ? 1 : 0,
    });
  }
  await db.insert('player_profiles', {
    'id': 1,
    'nickname': 'Ksatria Nusantara',
    'active_hero_id': 'hero_toraja',
    'total_coins': 50,
    'total_score': 0,
    'total_stars': 0,
    'updated_at': now,
  });
  await db.insert('app_settings', {
    'id': 1,
    'bgm_volume': 0.7,
    'sfx_volume': 0.85,
    'haptic_enabled': 1,
    'control_size': 'medium',
    'updated_at': now,
  });
}
