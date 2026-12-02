class GridPoint {
  final double tx;
  final double ty;

  const GridPoint({required this.tx, required this.ty});

  factory GridPoint.fromJson(Map<String, dynamic> json) => GridPoint(
        tx: (json['tx'] as num).toDouble(),
        ty: (json['ty'] as num).toDouble(),
      );
}

class PlatformSpec {
  final double tx;
  final double ty;
  final double w;
  final double h;
  final String type;
  final bool crumbling;
  final double moveRangeTx;
  final double moveRangeTy;
  final double moveSpeed;
  final double? springTx;

  const PlatformSpec({
    required this.tx,
    required this.ty,
    required this.w,
    required this.h,
    required this.type,
    this.crumbling = false,
    this.moveRangeTx = 0,
    this.moveRangeTy = 0,
    this.moveSpeed = 1.5,
    this.springTx,
  });

  factory PlatformSpec.fromJson(Map<String, dynamic> json) => PlatformSpec(
        tx: (json['tx'] as num).toDouble(),
        ty: (json['ty'] as num).toDouble(),
        w: (json['w'] as num).toDouble(),
        h: (json['h'] as num).toDouble(),
        type: json['type'] as String? ?? 'grass_terracotta',
        crumbling: json['crumbling'] as bool? ?? false,
        moveRangeTx: (json['move_range_tx'] as num?)?.toDouble() ?? 0,
        moveRangeTy: (json['move_range_ty'] as num?)?.toDouble() ?? 0,
        moveSpeed: (json['move_speed'] as num?)?.toDouble() ?? 1.5,
        springTx: (json['spring_tx'] as num?)?.toDouble(),
      );
}

class BlockSpec {
  final double tx;
  final double ty;
  final String type;

  const BlockSpec({required this.tx, required this.ty, required this.type});

  factory BlockSpec.fromJson(Map<String, dynamic> json) => BlockSpec(
        tx: (json['tx'] as num).toDouble(),
        ty: (json['ty'] as num).toDouble(),
        type: json['type'] as String? ?? 'brick',
      );
}

class PropSpec {
  final double tx;
  final double ty;
  final String asset;
  final double w;
  final double h;

  const PropSpec({
    required this.tx,
    required this.ty,
    required this.asset,
    required this.w,
    required this.h,
  });

  factory PropSpec.fromJson(Map<String, dynamic> json) => PropSpec(
        tx: (json['tx'] as num).toDouble(),
        ty: (json['ty'] as num).toDouble(),
        asset: json['asset'] as String,
        w: (json['w'] as num).toDouble(),
        h: (json['h'] as num).toDouble(),
      );
}

class EnemySpec {
  final String id;
  final String type;
  final double tx;
  final double ty;
  final double patrolMinTx;
  final double patrolMaxTx;
  final int hp;

  const EnemySpec({
    required this.id,
    required this.type,
    required this.tx,
    required this.ty,
    required this.patrolMinTx,
    required this.patrolMaxTx,
    required this.hp,
  });

  factory EnemySpec.fromJson(Map<String, dynamic> json) => EnemySpec(
        id: json['id'] as String,
        type: json['type'] as String,
        tx: (json['tx'] as num).toDouble(),
        ty: (json['ty'] as num).toDouble(),
        patrolMinTx: (json['patrol_min_tx'] as num).toDouble(),
        patrolMaxTx: (json['patrol_max_tx'] as num).toDouble(),
        hp: json['hp'] as int? ?? 1,
      );
}

class BossSpec {
  final String id;
  final String name;
  final String asset;
  final double tx;
  final double ty;
  final double arenaMinTx;
  final double arenaMaxTx;
  final int hp;
  final String pattern;

  const BossSpec({
    required this.id,
    required this.name,
    required this.asset,
    required this.tx,
    required this.ty,
    required this.arenaMinTx,
    required this.arenaMaxTx,
    required this.hp,
    required this.pattern,
  });

  factory BossSpec.fromJson(Map<String, dynamic> json) => BossSpec(
        id: json['id'] as String,
        name: json['name'] as String,
        asset: json['asset'] as String,
        tx: (json['tx'] as num).toDouble(),
        ty: (json['ty'] as num).toDouble(),
        arenaMinTx: (json['arena_min_tx'] as num).toDouble(),
        arenaMaxTx: (json['arena_max_tx'] as num).toDouble(),
        hp: json['hp'] as int? ?? 8,
        pattern: json['pattern'] as String? ?? 'jump_slam',
      );
}

class LevelDefinitionDto {
  final String id;
  final int worldId;
  final int levelNumber;
  final String title;
  final String tribeLabel;
  final String difficulty;
  final String recommendedHeroId;
  final int timeLimitSec;
  final double tileSize;
  final int mapWidthTiles;
  final int mapHeightTiles;
  final String backgroundAsset;
  final String tileGroundAsset;
  final String biomeMood;
  final GridPoint spawn;
  final GridPoint checkpoint;
  final GridPoint goalFlag;
  final List<PlatformSpec> platforms;
  final List<BlockSpec> blocks;
  final List<GridPoint> coins;
  final List<PropSpec> props;
  final List<EnemySpec> enemies;
  final BossSpec? boss;
  final List<String> codexUnlockIds;

  const LevelDefinitionDto({
    required this.id,
    required this.worldId,
    required this.levelNumber,
    required this.title,
    required this.tribeLabel,
    required this.difficulty,
    required this.recommendedHeroId,
    required this.timeLimitSec,
    required this.tileSize,
    required this.mapWidthTiles,
    required this.mapHeightTiles,
    required this.backgroundAsset,
    required this.tileGroundAsset,
    this.biomeMood = 'day',
    required this.spawn,
    required this.checkpoint,
    required this.goalFlag,
    required this.platforms,
    required this.blocks,
    required this.coins,
    required this.props,
    required this.enemies,
    required this.boss,
    required this.codexUnlockIds,
  });

  static String defaultDifficultyFor(int levelNumber, {bool hasBoss = false}) {
    if (hasBoss || levelNumber >= 10) return 'Bos';
    if (levelNumber >= 7) return 'Ekstrem';
    if (levelNumber >= 5) return 'Sulit';
    if (levelNumber >= 3) return 'Sedang';
    return 'Mudah';
  }

  static String _inferBiomeMood(List<dynamic> platformsJson, int lvlNum) {
    final types = platformsJson
        .map((p) => (p as Map<String, dynamic>)['type'] as String? ?? '')
        .toSet();
    if (types.contains('snow_ice')) return 'glacier';
    if (types.contains('lava_surface') || types.contains('volcanic_rock')) {
      return lvlNum >= 9 ? 'volcano' : 'dusk';
    }
    if (types.contains('mossy_temple')) return 'mist';
    if (types.contains('sand_beach')) return 'coastal';
    return lvlNum >= 8 ? 'dusk' : 'day';
  }

  /// Primary terrain tile key used for visual identity in stage cards.
  String get primaryTileType {
    final counts = <String, int>{};
    for (final p in platforms) {
      if (p.type == 'wood_bridge' ||
          p.type == 'lava_surface' ||
          p.type == 'bamboo_spikes') {
        continue;
      }
      counts[p.type] = (counts[p.type] ?? 0) + 1;
    }
    if (counts.isEmpty) {
      return platforms.isNotEmpty ? platforms.first.type : 'grass_terracotta';
    }
    return counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }

  /// Human-readable Indonesian biome label for Stage Preview & Level Grid.
  String get biomeLabel {
    if (platforms.any((p) => p.type == 'snow_ice')) return 'Puncak Gletser';
    if (platforms.any((p) => p.type == 'lava_surface')) return 'Kawah Lahar';
    if (biomeMood == 'night') return 'Kawah Malam';
    if (biomeMood == 'storm') return 'Ngarai Badai';
    if (platforms.any((p) => p.type == 'volcanic_rock')) return 'Lereng Vulkanik';
    if (platforms.any((p) => p.type == 'sand_beach')) return 'Pesisir & Danau';
    if (platforms.any((p) => p.type == 'mossy_temple')) return 'Rimba & Candi';
    if (primaryTileType == 'stone_candi' || primaryTileType == 'brick') {
      return 'Benteng Batu';
    }
    return biomeMood == 'dusk' ? 'Tebing Senja' : 'Lembah Nusantara';
  }

  /// Active gameplay mechanics & hazards present in this stage.
  List<String> get mechanicTags {
    final tags = <String>[];
    if (platforms.any((p) => p.crumbling)) tags.add('Jembatan Rapuh');
    if (platforms.any((p) => p.moveRangeTx > 0 || p.moveRangeTy > 0)) {
      tags.add('Platform Gerak');
    }
    if (platforms.any((p) => p.springTx != null)) tags.add('Pegas Bambu');
    if (platforms.any((p) => p.type == 'bamboo_spikes')) {
      tags.add('Duri Bambu');
    }
    if (platforms.any((p) => p.type == 'lava_surface')) {
      tags.add('Lantai Lahar');
    }
    if (platforms.any((p) => p.type == 'snow_ice')) {
      tags.add('Medan Salju Licin');
    }
    if (enemies.any((e) => e.type == 'roh_burung')) tags.add('Musuh Udara');
    if (enemies.any((e) => e.type == 'pemburu_rawa')) {
      tags.add('Penembak Rawa');
    }
    if (boss != null) tags.add('Pertarungan Bos');
    if (tags.isEmpty) tags.add('Eksplorasi Klasik');
    return tags;
  }

  factory LevelDefinitionDto.fromJson(Map<String, dynamic> json) {
    final lvlNum = json['level_number'] as int;
    final bossObj = json['boss'] == null
        ? null
        : BossSpec.fromJson(json['boss'] as Map<String, dynamic>);
    return LevelDefinitionDto(
      id: json['id'] as String,
      worldId: json['world_id'] as int,
      levelNumber: lvlNum,
      title: json['title'] as String,
      tribeLabel: json['tribe_label'] as String,
      difficulty: json['difficulty'] as String? ??
          defaultDifficultyFor(lvlNum, hasBoss: bossObj != null),
      recommendedHeroId: json['recommended_hero_id'] as String,
      timeLimitSec: json['time_limit_sec'] as int,
      tileSize: (json['tile_size'] as num).toDouble(),
      mapWidthTiles: json['map_width_tiles'] as int,
      mapHeightTiles: json['map_height_tiles'] as int,
      backgroundAsset: json['background_asset'] as String,
      tileGroundAsset: json['tile_ground_asset'] as String? ??
          'assets/images/tiles/tile_grass_terracotta.png',
      biomeMood: json['biome_mood'] as String? ??
          _inferBiomeMood(
            json['platforms'] as List<dynamic>? ?? const [],
            lvlNum,
          ),
      spawn: GridPoint.fromJson(json['spawn'] as Map<String, dynamic>),
      checkpoint:
          GridPoint.fromJson(json['checkpoint'] as Map<String, dynamic>),
      goalFlag: GridPoint.fromJson(json['goal_flag'] as Map<String, dynamic>),
      platforms: (json['platforms'] as List<dynamic>)
          .map((e) => PlatformSpec.fromJson(e as Map<String, dynamic>))
          .toList(),
      blocks: (json['blocks'] as List<dynamic>)
          .map((e) => BlockSpec.fromJson(e as Map<String, dynamic>))
          .toList(),
      coins: (json['coins'] as List<dynamic>)
          .map((e) => GridPoint.fromJson(e as Map<String, dynamic>))
          .toList(),
      props: (json['props'] as List<dynamic>)
          .map((e) => PropSpec.fromJson(e as Map<String, dynamic>))
          .toList(),
      enemies: (json['enemies'] as List<dynamic>)
          .map((e) => EnemySpec.fromJson(e as Map<String, dynamic>))
          .toList(),
      boss: bossObj,
      codexUnlockIds: (json['codex_unlock_ids'] as List<dynamic>? ?? [])
          .map((e) => e as String)
          .toList(),
    );
  }
}
