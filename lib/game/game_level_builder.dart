import '../domain/models/game_models.dart';
import 'game_entities.dart';

void populateLevelEntities({
  required LevelDefinitionDto level,
  required double tileSize,
  required List<PlatformEntity> platforms,
  required List<BlockEntity> blocks,
  required List<CoinEntity> coins,
  required List<EnemyEntity> enemies,
  required void Function(BossEntity? boss) setBoss,
}) {
  for (final pl in level.platforms) {
    platforms.add(PlatformEntity(
      baseX: pl.tx * tileSize,
      baseY: pl.ty * tileSize,
      width: pl.w * tileSize,
      height: pl.h * tileSize,
      type: pl.type,
      crumbling: pl.crumbling,
      moveRangeX: pl.moveRangeTx * tileSize,
      moveRangeY: pl.moveRangeTy * tileSize,
      moveSpeed: pl.moveSpeed,
      springX: pl.springTx != null ? pl.springTx! * tileSize : null,
    ));
  }

  for (final b in level.blocks) {
    blocks.add(BlockEntity(
      x: b.tx * tileSize,
      baseY: b.ty * tileSize,
      size: tileSize,
      type: b.type,
    ));
  }

  for (final c in level.coins) {
    coins.add(CoinEntity(
      x: c.tx * tileSize + (tileSize - 32) / 2,
      baseY: c.ty * tileSize + (tileSize - 32) / 2,
    ));
  }

  final diffLower = level.difficulty.toLowerCase();
  final enemySpeedScale = diffLower.contains('ekstrem') || diffLower.contains('bos')
      ? 1.2
      : (diffLower.contains('sulit') ? 1.08 : 1.0);

  for (final e in level.enemies) {
    final isElite =
        e.type == 'toraja_elite_guard' || e.type == 'cakra_guard';
    final w = isElite ? 56.0 : 44.0;
    final h = isElite ? 64.0 : 48.0;
    final baseSpd = switch (e.type) {
      'cakra_guard' => -115.0,
      'harimau_rimba' => -108.0,
      'toraja_elite_guard' => -95.0,
      'pendekar_silat' => -92.0,
      'pemburu_rawa' => -70.0,
      _ => -82.0,
    };
    enemies.add(EnemyEntity(
      id: e.id,
      type: e.type,
      x: e.tx * tileSize,
      baseY: e.ty * tileSize,
      minX: e.patrolMinTx * tileSize,
      maxX: e.patrolMaxTx * tileSize,
      width: w,
      height: h,
      hp: e.hp,
      vx: baseSpd * enemySpeedScale,
    ));
  }

  if (level.boss != null) {
    final bs = level.boss!;
    setBoss(BossEntity(
      id: bs.id,
      name: bs.name,
      asset: bs.asset,
      pattern: bs.pattern,
      x: bs.tx * tileSize,
      y: bs.ty * tileSize,
      arenaMinX: bs.arenaMinTx * tileSize,
      arenaMaxX: bs.arenaMaxTx * tileSize,
      hp: bs.hp,
    ));
  }
}
