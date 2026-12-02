import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:nusantara_quest/data/local/seed_loader.dart';
import 'package:nusantara_quest/data/local/sqlite_local_store.dart';
import 'package:nusantara_quest/data/repositories/game_repositories.dart';
import 'package:nusantara_quest/domain/models/game_models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late SqliteLocalStore store;
  late CampaignRepository campaignRepo;
  late ShopRepository shopRepo;
  late CodexRepository codexRepo;
  late LeaderboardRepository leaderboardRepo;
  late SettingsRepository settingsRepo;

  setUp(() async {
    store = SqliteLocalStore(
      seedLoader: SeedLoader(),
      databaseFactoryOverride: databaseFactoryFfi,
      dbPathOverride: inMemoryDatabasePath,
    );
    await store.ensureInitialized();
    campaignRepo = CampaignRepository(store);
    shopRepo = ShopRepository(store);
    codexRepo = CodexRepository(store);
    leaderboardRepo = LeaderboardRepository(store);
    settingsRepo = SettingsRepository(store);
  });

  tearDown(() async {
    await store.close();
  });

  test(
      'Anti-clone contract: all 60 levels (6 worlds x 10 levels, Borneo & Papua separated) have unique geometry & enemies',
      () async {
    final seed = await SeedLoader().load();
    expect(seed.worlds.length, 6);
    expect(seed.levels.length, 60);
    expect(seed.heroesRaw.length, 6);
    expect(seed.codexRaw.length, 24);
    for (var w = 1; w <= 6; w++) {
      expect(seed.levels.where((l) => l.worldId == w).length, 10);
    }

    final signatures = <String>{};
    final pureGeomSignatures = <String>{};
    final openingSignatures = <String>{};
    for (final lvl in seed.levels) {
      final sig = jsonEncode({
        'w': lvl.mapWidthTiles,
        'p': lvl.platforms.map((e) => '${e.tx},${e.ty},${e.w},${e.type}').toList(),
        'b': lvl.blocks.map((e) => '${e.tx},${e.ty},${e.type}').toList(),
        'c': lvl.coins.map((e) => '${e.tx},${e.ty}').toList(),
        'e': lvl.enemies.map((e) => '${e.type}@${e.tx},${e.ty}').toList(),
      });
      expect(
        signatures.add(sig),
        isTrue,
        reason: 'Level ${lvl.id} duplicated another level layout!',
      );
      final pureGeom = jsonEncode(
        lvl.platforms.map((e) => '${e.tx},${e.ty},${e.w},${e.h}').toList(),
      );
      expect(
        pureGeomSignatures.add(pureGeom),
        isTrue,
        reason: 'Level ${lvl.id} cloned platform geometry of another level!',
      );
      final openingGeom = jsonEncode(
        lvl.platforms.take(4).map((e) => '${e.tx},${e.ty},${e.w}').toList(),
      );
      expect(
        openingSignatures.add(openingGeom),
        isTrue,
        reason: 'Level ${lvl.id} cloned opening 4 platforms of another level!',
      );
    }

    // Verify Jawa uses Majapahit gate & Borneo 5-10 uses Panglima Dayak
    final l21 = seed.levels.firstWhere((l) => l.id == '2-1');
    expect(
      l21.props.any((p) => p.asset.contains('prop_candi_majapahit')),
      isTrue,
    );
    final l510 = seed.levels.firstWhere((l) => l.id == '5-10');
    expect(l510.boss?.name, 'Panglima Dayak');
    expect(l510.boss?.asset, 'assets/images/enemies/boss_panglima_dayak.png');
    expect(
      seed.levels.any((l) => l.platforms.any((p) => p.type == 'bamboo_spikes')),
      isTrue,
    );

    // Verify progressive difficulty curve & biome variety across all 60 levels
    for (var w = 1; w <= 6; w++) {
      final wLevels = seed.levels.where((l) => l.worldId == w).toList();
      for (final lvl in wLevels) {
        final expectedDiff = switch (lvl.levelNumber) {
          <= 2 => 'Mudah',
          <= 4 => 'Sedang',
          <= 6 => 'Sulit',
          <= 9 => 'Ekstrem',
          _ => 'Bos',
        };
        expect(lvl.difficulty, expectedDiff,
            reason: 'Level ${lvl.id} difficulty mismatch');
      }
      final uniqueTerrainTypes = wLevels
          .expand((l) => l.platforms.map((p) => p.type))
          .toSet();
      expect(uniqueTerrainTypes.length, greaterThanOrEqualTo(4),
          reason: 'World $w lacks terrain variety');
      expect(wLevels.any((l) => l.platforms.any((p) => p.crumbling)), isTrue);
      expect(
        wLevels.any(
            (l) => l.platforms.any((p) => p.moveRangeTx > 0 || p.moveRangeTy > 0)),
        isTrue,
      );
      expect(
        wLevels.any((l) => l.platforms.any((p) => p.springTx != null)),
        isTrue,
      );
    }

    expect(seed.nextLevelId('1-3'), '1-4');
    expect(seed.nextLevelId('1-10'), '2-1');
    expect(seed.nextLevelId('5-10'), '6-1');
    expect(seed.nextLevelId('6-10'), isNull);
  });

  test(
      'Seed platform geometry has zero overlapping platforms & zero urn collisions across all 60 levels',
      () async {
    final seed = await SeedLoader().load();
    for (final lvl in seed.levels) {
      final ps = lvl.platforms;
      for (var i = 0; i < ps.length; i++) {
        for (var j = i + 1; j < ps.length; j++) {
          final a = ps[i];
          final b = ps[j];
          final overlapX = a.tx < b.tx + b.w && a.tx + a.w > b.tx;
          final overlapY = a.ty < b.ty + b.h && a.ty + a.h > b.ty;
          expect(
            overlapX && overlapY,
            isFalse,
            reason:
                'Level ${lvl.id} has overlapping platforms (${a.tx},${a.ty},${a.w}x${a.h}) and (${b.tx},${b.ty},${b.w}x${b.h})',
          );
        }
      }
      for (final pr in lvl.props) {
        if (!pr.asset.contains('prop_urn_toraja')) continue;
        for (final p in ps) {
          final overlapX = pr.tx < p.tx + p.w && pr.tx + pr.w > p.tx;
          final overlapY = pr.ty < p.ty + p.h && pr.ty + pr.h > p.ty;
          expect(
            overlapX && overlapY,
            isFalse,
            reason:
                'Level ${lvl.id} urn prop (${pr.tx},${pr.ty},${pr.w}x${pr.h}) overlaps platform (${p.tx},${p.ty},${p.w}x${p.h})',
          );
        }
      }
    }
  });

  test('Fresh install unlocks 1-1 and 3-1 across 6 worlds, and victory is idempotent per runId',
      () async {
    final worlds = await campaignRepo.getWorldsWithLevels();
    expect(worlds.length, 6);
    expect(worlds[0].world.code, 'sumatra');
    expect(worlds[4].world.code, 'borneo');
    expect(worlds[5].world.code, 'papua');

    final l11 = worlds[0].levels.firstWhere((l) => l.id == '1-1');
    final l31 = worlds[2].levels.firstWhere((l) => l.id == '3-1');
    final l32 = worlds[2].levels.firstWhere((l) => l.id == '3-2');
    expect(l11.isUnlocked, isTrue);
    expect(l31.isUnlocked, isTrue);
    expect(l32.isUnlocked, isFalse);

    const req = SaveRunRequestDto(
      runId: 'run-uuid-001',
      levelId: '3-1',
      heroId: 'hero_toraja',
      score: 2350,
      coinsCollected: 120,
      starsEarned: 3,
      timeRemainingSec: 210,
      outcome: RunOutcome.victory,
    );
    final res1 = await campaignRepo.recordRunOutcome(req);
    expect(res1.wasDuplicate, isFalse);
    expect(res1.newTotalCoins, 170); // 50 initial + 120
    expect(res1.newlyUnlockedLevelId, '3-2');

    // Duplicate call with same runId must NOT double coins/stars
    final res2 = await campaignRepo.recordRunOutcome(req);
    expect(res2.wasDuplicate, isTrue);
    expect(res2.newTotalCoins, 170);

    final updatedWorlds = await campaignRepo.getWorldsWithLevels(worldFilterId: 3);
    expect(updatedWorlds.first.levels[1].isUnlocked, isTrue);
  });

  test('Shop atomic purchase blocks insufficient coins and persists purchase',
      () async {
    // Initial coins = 50, Made Agung costs 150
    await expectLater(
      () => shopRepo.purchaseHero('hero_bali'),
      throwsA(isA<InsufficientCoinsException>()),
    );
    final shopBefore = await shopRepo.getShopOverview();
    expect(shopBefore.totalCoins, 50);

    // Earn 150 coins -> total 200
    await campaignRepo.recordRunOutcome(const SaveRunRequestDto(
      runId: 'run-coins-01',
      levelId: '1-1',
      heroId: 'hero_jawa',
      score: 1800,
      coinsCollected: 150,
      starsEarned: 2,
      timeRemainingSec: 180,
      outcome: RunOutcome.victory,
    ));

    final purchase = await shopRepo.purchaseHero('hero_bali');
    expect(purchase.remainingCoins, 50);

    final shopAfter = await shopRepo.getShopOverview();
    final bali = shopAfter.heroes.firstWhere((h) => h.id == 'hero_bali');
    expect(bali.isUnlocked, isTrue);
    expect(bali.isActive, isTrue);
  });

  test('Codex search escapes wildcards & Leaderboard paginates cleanly',
      () async {
    final torajaResults = await codexRepo.queryCodex(
      worldId: 3,
      searchQuery: 'Tongkonan',
    );
    expect(torajaResults.length, 1);
    expect(torajaResults.first.title, contains('Tongkonan'));

    final wildcardResults = await codexRepo.queryCodex(searchQuery: '%%%');
    expect(wildcardResults, isEmpty);

    // Insert 12 runs and verify pagination (10 per page)
    for (var i = 0; i < 12; i++) {
      await campaignRepo.recordRunOutcome(SaveRunRequestDto(
        runId: 'run-page-$i',
        levelId: '3-1',
        heroId: 'hero_toraja',
        score: 1000 + i * 100,
        coinsCollected: 5,
        starsEarned: 2,
        timeRemainingSec: 150,
        outcome: RunOutcome.victory,
      ));
    }

    final page1 = await leaderboardRepo.getRunHistory(page: 1, pageSize: 10);
    final page2 = await leaderboardRepo.getRunHistory(page: 2, pageSize: 10);
    expect(page1.items.length, 10);
    expect(page2.items.length, 2);
    expect(page1.totalPages, 2);
  });

  test('Settings validates nickname and resets all progress atomically',
      () async {
    await expectLater(
      () => settingsRepo.updateNickname('!'),
      throwsA(isA<ValidationException>()),
    );
    await settingsRepo.updateNickname('Raka Nusantara');
    final sum1 = await leaderboardRepo.getPlayerSummary();
    expect(sum1.nickname, 'Raka Nusantara');

    await settingsRepo.resetAllProgress();
    final sum2 = await leaderboardRepo.getPlayerSummary();
    expect(sum2.nickname, 'Ksatria Nusantara');
    expect(sum2.totalCoins, 50);
    expect(sum2.totalStars, 0);
  });
}
