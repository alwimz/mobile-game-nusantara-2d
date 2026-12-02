import 'dart:math' as math;

import '../domain/models/game_models.dart';
import 'game_combat_system.dart';
import 'game_entities.dart';
import 'game_hero_physics.dart';
import 'game_level_builder.dart';

class GameEngine {
  final LevelDefinitionDto level;
  final HeroDto hero;
  final List<PusakaItemDto> equippedPusaka;
  final void Function(String sfxName)? onSfx;

  late final double tileSize;
  late final double mapWidthPx;
  late final double mapHeightPx;

  GamePlayState state = GamePlayState.ready;
  String? gameOverReason;

  late int maxHp;
  late int hp;
  int lives = 3;
  int score = 0;
  int coinsCollected = 0;
  late double timeRemaining;
  bool hasFireUpgrade = false;

  late final HeroPhysicsState _heroState;
  final double heroW = 40;
  final double heroH = 48;
  double invulnTimer = 0;
  double fireCooldown = 0;
  double bossIntroTimer = 0;

  late double spawnX;
  late double spawnY;
  bool checkpointReached = false;
  double cameraX = 0;

  final List<PlatformEntity> platforms = [];
  final List<BlockEntity> blocks = [];
  final List<CoinEntity> coins = [];
  final List<EnemyEntity> enemies = [];
  final List<ProjectileEntity> projectiles = [];
  final List<ParticleEntity> particles = [];
  final List<MysteryRewardEntity> mysteryRewards = [];
  BossEntity? boss;

  String? lastRewardLabel;
  String? lastRewardAsset;
  double lastRewardTimer = 0;

  double _speedFactor = 1.0;
  double _fireDelay = 0.72;

  GameEngine({
    required this.level,
    required this.hero,
    this.equippedPusaka = const [],
    this.onSfx,
  }) {
    tileSize = level.tileSize;
    mapWidthPx = level.mapWidthTiles * tileSize;
    mapHeightPx = level.mapHeightTiles * tileSize;
    _initFromSeed();
  }

  double get heroX => _heroState.x;
  set heroX(double v) => _heroState.x = v;
  double get heroY => _heroState.y;
  set heroY(double v) => _heroState.y = v;
  double get heroVx => _heroState.vx;
  set heroVx(double v) => _heroState.vx = v;
  double get heroVy => _heroState.vy;
  set heroVy(double v) => _heroState.vy = v;
  bool get heroFacingRight => _heroState.facingRight;
  set heroFacingRight(bool v) => _heroState.facingRight = v;
  bool get heroOnGround => _heroState.onGround;
  set heroOnGround(bool v) => _heroState.onGround = v;
  double get runAnimTime => _heroState.runAnimTime;

  void _initFromSeed() {
    var hpBonus = 0;
    var speedBonusPct = 0;
    var cooldownBoost = 0;
    var startFire = false;
    for (final p in equippedPusaka) {
      if (!p.isEquipped) continue;
      if (p.effectType == 'max_hp_bonus') hpBonus += p.effectValue;
      if (p.effectType == 'speed_bonus_pct') speedBonusPct += p.effectValue;
      if (p.effectType == 'fire_cooldown_boost') cooldownBoost += p.effectValue;
      if (p.effectType == 'start_with_fire' && p.effectValue > 0) {
        startFire = true;
      }
    }

    maxHp = (hero.baseHp + hpBonus).clamp(5, 6);
    hp = maxHp;
    _speedFactor = hero.speedMultiplier * (1.0 + speedBonusPct / 100.0);
    _fireDelay = startFire
        ? (cooldownBoost > 0 ? 0.35 : 0.45)
        : (cooldownBoost > 0 ? 0.45 : 0.72);
    hasFireUpgrade = startFire;
    timeRemaining = level.timeLimitSec.toDouble();

    spawnX = level.spawn.tx * tileSize;
    spawnY = level.spawn.ty * tileSize;
    _heroState = HeroPhysicsState(x: spawnX, y: spawnY);

    populateLevelEntities(
      level: level,
      tileSize: tileSize,
      platforms: platforms,
      blocks: blocks,
      coins: coins,
      enemies: enemies,
      setBoss: (b) => boss = b,
    );
  }

  void start() {
    if (state == GamePlayState.ready) {
      state = GamePlayState.playing;
    }
  }

  void pause() {
    if (state == GamePlayState.playing || state == GamePlayState.bossIntro) {
      state = GamePlayState.paused;
    }
  }

  void resume() {
    if (state == GamePlayState.paused) {
      state = GamePlayState.playing;
    }
  }

  void step(double rawDt, GameInputState input) {
    if (state == GamePlayState.ready) {
      if (input.left ||
          input.right ||
          input.jumpJustPressed ||
          input.fireJustPressed) {
        state = GamePlayState.playing;
      } else {
        return;
      }
    }

    if (state == GamePlayState.bossIntro) {
      bossIntroTimer -= rawDt;
      if (bossIntroTimer <= 0) {
        state = GamePlayState.playing;
      }
      return;
    }

    if (state != GamePlayState.playing) return;

    final dt = rawDt.clamp(0.001, 0.033);
    timeRemaining = math.max(0, timeRemaining - dt);
    if (timeRemaining <= 0) {
      lives = 0;
      state = GamePlayState.gameOver;
      gameOverReason = 'Waktu Habis! Percepat langkahmu, Ksatria!';
      onSfx?.call('sfx_hurt.wav');
      return;
    }

    if (invulnTimer > 0) invulnTimer = math.max(0, invulnTimer - dt);
    if (fireCooldown > 0) fireCooldown = math.max(0, fireCooldown - dt);
    if (lastRewardTimer > 0) {
      lastRewardTimer = math.max(0, lastRewardTimer - dt);
    }

    _updatePlatforms(dt);
    _updateBlocks(dt);
    stepHeroPhysics(
      dt: dt,
      input: input,
      hero: _heroState,
      heroW: heroW,
      heroH: heroH,
      speedFactor: _speedFactor,
      tileSize: tileSize,
      mapWidthPx: mapWidthPx,
      mapHeightPx: mapHeightPx,
      fireCooldown: fireCooldown,
      fireDelay: _fireDelay,
      hasFireUpgrade: hasFireUpgrade,
      platforms: platforms,
      blocks: blocks,
      projectiles: projectiles,
      onConsumeFireCooldown: () => fireCooldown = _fireDelay,
      onBlockHitBelow: _onBlockHitFromBelow,
      onDust: _spawnDust,
      onLavaHit: (hazardCenterX) {
        _hurtHero(fromX: hazardCenterX);
        heroVy = -540;
      },
      onPitfall: () => _loseLife(fromPit: true),
      onSfx: onSfx,
    );
    _updateCoins(dt);

    final cb = _combatCallbacks();
    updateEnemiesPhysics(
      dt: dt,
      tileSize: tileSize,
      enemies: enemies,
      platforms: platforms,
      projectiles: projectiles,
      heroX: heroX,
      heroY: heroY,
      heroW: heroW,
      heroH: heroH,
      heroVy: heroVy,
      setHeroVy: (v) => heroVy = v,
      cb: cb,
    );
    updateBossCombat(
      dt: dt,
      tileSize: tileSize,
      boss: boss,
      platforms: platforms,
      projectiles: projectiles,
      heroX: heroX,
      heroY: heroY,
      heroW: heroW,
      heroH: heroH,
      heroVy: heroVy,
      setHeroVy: (v) => heroVy = v,
      cb: cb,
    );
    updateProjectilesPhysics(
      dt: dt,
      projectiles: projectiles,
      platforms: platforms,
      enemies: enemies,
      boss: boss,
      heroX: heroX,
      heroY: heroY,
      heroW: heroW,
      heroH: heroH,
      cb: cb,
    );
    _updateParticles(dt);
    _updateMysteryRewards(dt);
    _checkCheckpointAndGoal();
  }

  CombatCallbacks _combatCallbacks() => CombatCallbacks(
        onSfx: onSfx,
        onHurtHero: (fromX) => _hurtHero(fromX: fromX),
        onAddScore: (pts) => score += pts,
        onAddCoins: (c) => coinsCollected += c,
        onDust: _spawnDust,
        onCoinBurst: _spawnCoinBurst,
        onTriggerBossIntro: () {
          state = GamePlayState.bossIntro;
          bossIntroTimer = 1.3;
        },
      );

  void _updatePlatforms(double dt) {
    for (final p in platforms) {
      p.prevX = p.x;
      p.prevY = p.y;
      if (p.moveRangeX > 0 || p.moveRangeY > 0) {
        p.phase += dt * p.moveSpeed;
        p.x = p.baseX + math.sin(p.phase) * p.moveRangeX;
        p.y = p.baseY + math.sin(p.phase) * p.moveRangeY;
      }
      if (p.crumbling && p.triggeredCrumble && !p.fallen) {
        p.crumbleTimer -= dt;
        if (p.crumbleTimer <= 0) {
          p.fallen = true;
          p.respawnTimer = 3.5;
        }
      } else if (p.fallen) {
        p.respawnTimer -= dt;
        if (p.respawnTimer <= 0) {
          p.fallen = false;
          p.triggeredCrumble = false;
        }
      }
    }
  }

  void _updateBlocks(double dt) {
    for (final b in blocks) {
      if (b.bumpTimer > 0) {
        b.bumpTimer = math.max(0, b.bumpTimer - dt);
        b.y = b.baseY - math.sin((b.bumpTimer / 0.16) * math.pi) * 10;
      } else {
        b.y = b.baseY;
      }
    }
  }

  void _onBlockHitFromBelow(BlockEntity b) {
    b.bumpTimer = 0.16;
    if (b.type == 'brick') {
      score += 50;
      _spawnDust(b.x + b.size / 2, b.y + b.size / 2);
      onSfx?.call('sfx_stomp.wav');
      return;
    }
    if (b.used) {
      onSfx?.call('sfx_stomp.wav');
      return;
    }
    b.used = true;
    final centerX = b.x + b.size / 2;
    final topY = b.baseY - 6;

    if (b.type == 'mystery_fire') {
      hasFireUpgrade = true;
      score += 200;
      _spawnMysteryReward(
        x: centerX,
        y: topY,
        rewardType: 'fire',
        asset: 'assets/images/props/fire_orb.png',
        label: 'Daya Api!',
        subLabel: '+200 Skor',
        accentColorValue: 0xFFFF8A00,
      );
      onSfx?.call('sfx_powerup.wav');
    } else if (b.type == 'mystery_heart') {
      final healed = hp < maxHp;
      hp = math.min(maxHp, hp + 1);
      score += 150;
      _spawnMysteryReward(
        x: centerX,
        y: topY,
        rewardType: 'heart',
        asset: 'assets/images/props/heart_pixel.png',
        label: healed ? '+1 Hati!' : 'Hati Penuh!',
        subLabel: '+150 Skor',
        accentColorValue: 0xFFFB7185,
      );
      onSfx?.call('sfx_powerup.wav');
    } else {
      coinsCollected += 1;
      score += 100;
      _spawnMysteryReward(
        x: centerX,
        y: topY,
        rewardType: 'coin',
        asset: 'assets/images/props/coin_gold.png',
        label: '+1 Koin!',
        subLabel: '+100 Skor',
        accentColorValue: 0xFFFFD54F,
      );
      onSfx?.call('sfx_coin.wav');
    }
  }

  void _spawnMysteryReward({
    required double x,
    required double y,
    required String rewardType,
    required String asset,
    required String label,
    required String subLabel,
    required int accentColorValue,
  }) {
    mysteryRewards.add(MysteryRewardEntity(
      x: x,
      y: y,
      vy: -135,
      rewardType: rewardType,
      asset: asset,
      label: label,
      subLabel: subLabel,
      accentColorValue: accentColorValue,
    ));
    _spawnCoinBurst(x, y);
    lastRewardLabel = '$label ($subLabel)';
    lastRewardAsset = asset;
    lastRewardTimer = 1.9;
  }

  void _updateCoins(double dt) {
    for (final c in coins) {
      if (c.collected) continue;
      c.animTime += dt;
      c.y = c.baseY + math.sin(c.animTime * 4.2) * 4;
      if (rectsOverlap(heroX, heroY, heroW, heroH, c.x, c.y, c.size, c.size)) {
        c.collected = true;
        coinsCollected += 1;
        score += 100;
        _spawnCoinBurst(c.x + c.size / 2, c.y + c.size / 2);
        onSfx?.call('sfx_coin.wav');
      }
    }
  }

  void _hurtHero({required double fromX}) {
    if (invulnTimer > 0) return;
    hp -= 1;
    invulnTimer = 1.2;
    heroVy = -340;
    heroVx = heroX + heroW / 2 < fromX ? -220 : 220;
    onSfx?.call('sfx_hurt.wav');
    if (hp <= 0) {
      _loseLife(fromPit: false);
    }
  }

  void _loseLife({required bool fromPit}) {
    lives -= 1;
    if (fromPit) onSfx?.call('sfx_hurt.wav');
    if (lives <= 0) {
      lives = 0;
      state = GamePlayState.gameOver;
      gameOverReason = 'Nyawa Habis! Jangan menyerah, Ksatria!';
      return;
    }
    hp = maxHp;
    invulnTimer = 1.5;
    heroX = checkpointReached ? level.checkpoint.tx * tileSize : spawnX;
    heroY = checkpointReached ? level.checkpoint.ty * tileSize : spawnY;
    heroVx = 0;
    heroVy = 0;
  }

  void _checkCheckpointAndGoal() {
    final cpX = level.checkpoint.tx * tileSize;
    if (!checkpointReached && heroX >= cpX) {
      checkpointReached = true;
      score += 150;
      onSfx?.call('sfx_powerup.wav');
    }

    final bossCleared = boss == null || !boss!.alive;
    final gx = level.goalFlag.tx * tileSize;
    final gy = level.goalFlag.ty * tileSize;
    if (bossCleared &&
        rectsOverlap(heroX, heroY, heroW, heroH, gx - 16, gy - 96, 64, 144)) {
      final timeBonus = timeRemaining.round() * 5;
      final hpBonus = hp * 100;
      score += timeBonus + hpBonus;
      state = GamePlayState.victory;
      onSfx?.call('sfx_clear.wav');
    }
  }

  int computeStars() {
    if (state != GamePlayState.victory) return 0;
    var stars = 1;
    final coinRatio =
        coins.isEmpty ? 1.0 : coinsCollected / math.max(1, coins.length);
    if (coinRatio >= 0.4 || hp >= 4) stars = 2;
    if (coinRatio >= 0.7 && hp >= 4 && timeRemaining >= 60) stars = 3;
    return stars;
  }

  void _spawnDust(double x, double y) {
    particles.add(ParticleEntity(
      x: x,
      y: y - 10,
      vx: -30 + math.Random().nextDouble() * 60,
      vy: -35,
      life: 0.35,
      kind: 'dust',
    ));
  }

  void _spawnCoinBurst(double x, double y) {
    for (var i = 0; i < 4; i++) {
      final angle = (i / 4) * math.pi * 2;
      particles.add(ParticleEntity(
        x: x,
        y: y,
        vx: math.cos(angle) * 90,
        vy: math.sin(angle) * 90 - 60,
        life: 0.4,
        kind: 'spark',
      ));
    }
  }

  void _updateParticles(double dt) {
    for (final p in particles) {
      p.life -= dt;
      p.x += p.vx * dt;
      p.y += p.vy * dt;
    }
    particles.removeWhere((p) => p.life <= 0);
  }

  void _updateMysteryRewards(double dt) {
    for (final r in mysteryRewards) {
      r.life -= dt;
      r.y += r.vy * dt;
      r.vy *= (1.0 - dt * 3.2).clamp(0.0, 1.0);
    }
    mysteryRewards.removeWhere((r) => r.life <= 0);
  }
}
