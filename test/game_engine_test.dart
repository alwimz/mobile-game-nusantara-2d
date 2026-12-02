import 'package:flutter_test/flutter_test.dart';
import 'package:nusantara_quest/data/local/seed_loader.dart';
import 'package:nusantara_quest/domain/models/game_models.dart';
import 'package:nusantara_quest/game/game_engine.dart';
import 'package:nusantara_quest/game/game_entities.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const testHero = HeroDto(
    id: 'hero_toraja',
    name: 'Lando Toraja',
    tribeOrigin: 'Suku Toraja',
    skillName: 'Api Passapu',
    description: 'Test hero',
    priceCoins: 0,
    baseHp: 5,
    speedMultiplier: 1.0,
    portraitAsset: 'assets/images/heroes/hero_toraja_portrait.png',
    sheetAsset: 'assets/images/heroes/hero_toraja_sheet.png',
    isUnlocked: true,
    isActive: true,
  );

  test('Hero physics, enemy gravity, stomp, fireball, and pause state work',
      () async {
    final lvl = (await SeedLoader().load())
        .levels
        .firstWhere((l) => l.id == '3-1');
    final engine = GameEngine(level: lvl, hero: testHero);
    engine.start();

    // Place hero slightly above ground and step simulation so hero + enemies settle on platforms
    final input = GameInputState(right: true);
    for (var i = 0; i < 45; i++) {
      engine.step(0.016, input);
    }
    expect(engine.heroOnGround, isTrue);
    expect(engine.heroX, greaterThan(engine.spawnX));
    // All non-flying enemies must settle onto platforms via gravity
    for (final e in engine.enemies) {
      if (e.alive && e.type != 'roh_burung') {
        expect(e.onGround, isTrue);
      }
    }

    // Jump & stomp first enemy directly from above
    final targetEnemy = engine.enemies.first;
    engine.heroX = targetEnemy.x;
    engine.heroY = targetEnemy.y - engine.heroH + 4;
    engine.heroVy = 180;
    for (var i = 0; i < 4 && targetEnemy.alive; i++) {
      engine.step(0.016, GameInputState());
    }
    expect(targetEnemy.alive, isFalse);
    expect(engine.heroVy, lessThan(0)); // bounced upwards
    expect(engine.score, greaterThanOrEqualTo(200));

    // Fireball defeats second enemy
    final secondEnemy = engine.enemies[1];
    engine.heroX = secondEnemy.x - 60;
    engine.heroY = secondEnemy.y;
    engine.heroFacingRight = true;
    engine.fireCooldown = 0;
    engine.step(0.016, GameInputState(fireJustPressed: true));
    for (var i = 0; i < 20 && secondEnemy.alive; i++) {
      engine.step(0.016, GameInputState());
    }
    expect(secondEnemy.alive, isFalse);

    // Pause freezes timer and physics
    engine.pause();
    final timeAtPause = engine.timeRemaining;
    final xAtPause = engine.heroX;
    for (var i = 0; i < 30; i++) {
      engine.step(0.016, GameInputState(right: true));
    }
    expect(engine.state, GamePlayState.paused);
    expect(engine.timeRemaining, timeAtPause);
    expect(engine.heroX, xAtPause);
  });

  test('Pitfall reduces lives and triggers gameOver when lives reach 0',
      () async {
    final lvl = (await SeedLoader().load())
        .levels
        .firstWhere((l) => l.id == '1-1');
    final engine = GameEngine(level: lvl, hero: testHero);
    engine.start();
    engine.lives = 1;
    engine.heroY = engine.mapHeightPx + 100;
    engine.step(0.016, GameInputState());
    expect(engine.lives, 0);
    expect(engine.state, GamePlayState.gameOver);
  });

  test('Lava surface hurts and bounces hero; snow_ice lowers friction; boss fires multi-orb pattern',
      () async {
    final seed = await SeedLoader().load();

    // 1. Lava hazard in 1-9 Puncak Gunung Kerinci
    final lavaLvl = seed.levels.firstWhere((l) => l.id == '1-9');
    final lavaEngine = GameEngine(level: lavaLvl, hero: testHero);
    lavaEngine.start();
    final lavaPlat =
        lavaEngine.platforms.firstWhere((p) => p.type == 'lava_surface');
    final initialHp = lavaEngine.hp;
    lavaEngine.heroX = lavaPlat.x + 24;
    lavaEngine.heroY = lavaPlat.y - lavaEngine.heroH + 10;
    lavaEngine.heroVy = 120;
    lavaEngine.step(0.016, GameInputState());
    expect(lavaEngine.hp, initialHp - 1);
    expect(lavaEngine.heroVy, lessThan(-200));

    // 2. Slippery snow_ice momentum in 6-7 Pegunungan Sudirman
    final iceLvl = seed.levels.firstWhere((l) => l.id == '6-7');
    final iceEngine = GameEngine(level: iceLvl, hero: testHero);
    iceEngine.start();
    for (var i = 0; i < 30; i++) {
      iceEngine.step(0.016, GameInputState(right: true));
    }
    expect(iceEngine.heroOnGround, isTrue);
    final speedBeforeCoast = iceEngine.heroVx;
    // Release input; on ice hero keeps significant momentum after 8 frames
    for (var i = 0; i < 8; i++) {
      iceEngine.step(0.016, GameInputState());
    }
    expect(iceEngine.heroVx, greaterThan(speedBeforeCoast * 0.65));

    // 3. Boss pattern in 4-10 Kawah Gunung Agung (Ratu Rangda 3-way volley)
    final bossLvl = seed.levels.firstWhere((l) => l.id == '4-10');
    final bossEngine = GameEngine(level: bossLvl, hero: testHero);
    bossEngine.start();
    bossEngine.boss!.active = true;
    bossEngine.boss!.patternTimer = 0.01;
    bossEngine.step(0.016, GameInputState());
    expect(
      bossEngine.projectiles.where((pr) => !pr.fromHero).length,
      3,
    );

    // 4. Bamboo spikes hazard hurts and bounces hero
    final spikeLvl = seed.levels.firstWhere(
      (l) => l.platforms.any((p) => p.type == 'bamboo_spikes'),
    );
    final spikeEngine = GameEngine(level: spikeLvl, hero: testHero);
    spikeEngine.start();
    final spikePlat =
        spikeEngine.platforms.firstWhere((p) => p.type == 'bamboo_spikes');
    final hpBeforeSpike = spikeEngine.hp;
    spikeEngine.heroX = spikePlat.x + 12;
    spikeEngine.heroY = spikePlat.y - spikeEngine.heroH + 12;
    spikeEngine.heroVy = 100;
    spikeEngine.step(0.016, GameInputState());
    expect(spikeEngine.hp, hpBeforeSpike - 1);
    expect(spikeEngine.heroVy, lessThan(-200));

    // 5. Panglima Dayak boss in 5-10 uses talawang_charge
    final dayakLvl = seed.levels.firstWhere((l) => l.id == '5-10');
    final dayakEngine = GameEngine(level: dayakLvl, hero: testHero);
    dayakEngine.start();
    expect(dayakEngine.boss?.name, 'Panglima Dayak');
    dayakEngine.boss!.active = true;
    dayakEngine.boss!.patternTimer = 0.01;
    dayakEngine.step(0.016, GameInputState());
    expect(dayakEngine.projectiles.where((pr) => !pr.fromHero).length, 1);
  });

  test('Mystery blocks spawn visible reward popups for coin, fire, and heart',
      () async {
    final seed = await SeedLoader().load();
    final lvl = seed.levels.firstWhere((l) => l.id == '1-1');
    final engine = GameEngine(level: lvl, hero: testHero);
    engine.start();
    engine.hp = 3;

    engine.blocks.addAll([
      BlockEntity(x: 200, baseY: 300, size: 48, type: 'mystery_coin'),
      BlockEntity(x: 260, baseY: 300, size: 48, type: 'mystery_fire'),
      BlockEntity(x: 320, baseY: 300, size: 48, type: 'mystery_heart'),
    ]);

    // Hit mystery_coin from below
    engine.heroX = 200;
    engine.heroY = 345;
    engine.heroVy = -200;
    engine.step(0.016, GameInputState());
    expect(engine.mysteryRewards.last.rewardType, 'coin');
    expect(engine.mysteryRewards.last.label, '+1 Koin!');
    expect(engine.lastRewardLabel, contains('+1 Koin!'));

    // Hit mystery_fire from below
    engine.heroX = 260;
    engine.heroY = 345;
    engine.heroVy = -200;
    engine.step(0.016, GameInputState());
    expect(engine.hasFireUpgrade, isTrue);
    expect(engine.mysteryRewards.last.rewardType, 'fire');
    expect(engine.mysteryRewards.last.label, 'Daya Api!');

    // Hit mystery_heart from below
    engine.heroX = 320;
    engine.heroY = 345;
    engine.heroVy = -200;
    engine.step(0.016, GameInputState());
    expect(engine.hp, 4);
    expect(engine.mysteryRewards.last.rewardType, 'heart');
    expect(engine.mysteryRewards.last.label, '+1 Hati!');

    // Rewards rise upward and clear out after 1.6s
    final startY = engine.mysteryRewards.last.y;
    engine.step(0.03, GameInputState());
    expect(engine.mysteryRewards.last.y, lessThan(startY));
    for (var i = 0; i < 60; i++) {
      engine.step(0.03, GameInputState());
    }
    expect(engine.mysteryRewards, isEmpty);
  });
}
