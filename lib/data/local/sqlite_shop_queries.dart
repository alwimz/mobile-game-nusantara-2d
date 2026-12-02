import 'package:sqflite/sqflite.dart';

import '../../domain/models/game_models.dart';

Future<ShopOverviewDto> getShopOverviewFromSqlite(Database db) async {
  final prof = (await db.query('player_profiles', where: 'id = 1')).first;
  final activeHeroId = prof['active_hero_id'] as String;
  final heroRows = await db.query('heroes', orderBy: 'price_coins ASC');
  final pusakaRows = await db.rawQuery('''
    SELECT p.*, inv.is_owned, inv.is_equipped
    FROM pusaka_items p
    JOIN player_inventory inv ON inv.item_id = p.id
    ORDER BY p.price_coins ASC
  ''');

  return ShopOverviewDto(
    totalCoins: prof['total_coins'] as int,
    activeHeroId: activeHeroId,
    heroes: heroRows
        .map((h) => HeroDto(
              id: h['id'] as String,
              name: h['name'] as String,
              tribeOrigin: h['tribe_origin'] as String,
              skillName: h['skill_name'] as String,
              description: h['description'] as String,
              priceCoins: h['price_coins'] as int,
              baseHp: h['base_hp'] as int,
              speedMultiplier: (h['speed_multiplier'] as num).toDouble(),
              portraitAsset: h['portrait_asset'] as String,
              sheetAsset: h['sheet_asset'] as String,
              isUnlocked: (h['is_unlocked'] as int) == 1,
              isActive: h['id'] == activeHeroId,
            ))
        .toList(),
    pusakaItems: pusakaRows
        .map((pRow) => PusakaItemDto(
              id: pRow['id'] as String,
              name: pRow['name'] as String,
              description: pRow['description'] as String,
              effectType: pRow['effect_type'] as String,
              effectValue: pRow['effect_value'] as int,
              priceCoins: pRow['price_coins'] as int,
              iconAsset: pRow['icon_asset'] as String,
              isOwned: (pRow['is_owned'] as int) == 1,
              isEquipped: (pRow['is_equipped'] as int) == 1,
            ))
        .toList(),
  );
}

Future<PurchaseResultDto> purchaseHeroInSqlite(Database db, String heroId) {
  return db.transaction((txn) async {
    final heroList =
        await txn.query('heroes', where: 'id = ?', whereArgs: [heroId]);
    if (heroList.isEmpty) {
      throw const ValidationException('Ksatria tidak ditemukan.');
    }
    final hero = heroList.first;
    if ((hero['is_unlocked'] as int) == 1) {
      throw const ValidationException('Ksatria ini sudah dimiliki.');
    }
    final price = hero['price_coins'] as int;
    final prof = (await txn.query('player_profiles', where: 'id = 1')).first;
    final coins = prof['total_coins'] as int;
    if (coins < price) {
      throw InsufficientCoinsException(
        requiredCoins: price,
        currentCoins: coins,
      );
    }
    final remaining = coins - price;
    final now = DateTime.now().toIso8601String();
    await txn.update(
      'heroes',
      {'is_unlocked': 1},
      where: 'id = ?',
      whereArgs: [heroId],
    );
    await txn.update(
      'player_profiles',
      {
        'total_coins': remaining,
        'active_hero_id': heroId,
        'updated_at': now,
      },
      where: 'id = 1',
    );
    return PurchaseResultDto(
      remainingCoins: remaining,
      itemId: heroId,
      itemName: hero['name'] as String,
    );
  });
}

Future<PurchaseResultDto> purchasePusakaInSqlite(Database db, String itemId) {
  return db.transaction((txn) async {
    final rows = await txn.rawQuery('''
      SELECT p.*, inv.is_owned
      FROM pusaka_items p
      JOIN player_inventory inv ON inv.item_id = p.id
      WHERE p.id = ?
    ''', [itemId]);
    if (rows.isEmpty) {
      throw const ValidationException('Pusaka tidak ditemukan.');
    }
    final item = rows.first;
    if ((item['is_owned'] as int) == 1) {
      throw const ValidationException('Pusaka ini sudah dimiliki.');
    }
    final price = item['price_coins'] as int;
    final prof = (await txn.query('player_profiles', where: 'id = 1')).first;
    final coins = prof['total_coins'] as int;
    if (coins < price) {
      throw InsufficientCoinsException(
        requiredCoins: price,
        currentCoins: coins,
      );
    }
    final remaining = coins - price;
    final now = DateTime.now().toIso8601String();
    await txn.update(
      'player_inventory',
      {'is_owned': 1, 'is_equipped': 1, 'acquired_at': now},
      where: 'item_id = ?',
      whereArgs: [itemId],
    );
    await txn.update(
      'player_profiles',
      {'total_coins': remaining, 'updated_at': now},
      where: 'id = 1',
    );
    return PurchaseResultDto(
      remainingCoins: remaining,
      itemId: itemId,
      itemName: item['name'] as String,
    );
  });
}

Future<PlayerSummaryDto> getPlayerSummaryFromSqlite(Database db) async {
  final rows = await db.rawQuery('''
    SELECT p.*, h.name AS hero_name, h.portrait_asset AS hero_portrait
    FROM player_profiles p
    JOIN heroes h ON h.id = p.active_hero_id
    WHERE p.id = 1
  ''');
  final prof = rows.first;
  final completedAgg = (await db.rawQuery('''
    SELECT COUNT(*) AS completed_cnt,
           (SELECT COUNT(*) FROM levels) AS total_cnt
    FROM level_progress
    WHERE is_completed = 1
  ''')).first;
  final totalLevels = (completedAgg['total_cnt'] as num).toInt();

  return PlayerSummaryDto(
    nickname: prof['nickname'] as String,
    activeHeroId: prof['active_hero_id'] as String,
    activeHeroName: prof['hero_name'] as String,
    activeHeroPortrait: prof['hero_portrait'] as String,
    totalCoins: prof['total_coins'] as int,
    totalScore: prof['total_score'] as int,
    totalStars: prof['total_stars'] as int,
    maxStars: totalLevels * 3,
    levelsCompleted: (completedAgg['completed_cnt'] as num).toInt(),
    totalLevels: totalLevels,
  );
}
