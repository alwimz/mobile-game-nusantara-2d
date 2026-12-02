import 'dart:math' as math;
import 'game_entities.dart';

class CombatCallbacks {
  final void Function(String sfxName)? onSfx;
  final void Function(double fromX) onHurtHero;
  final void Function(int points) onAddScore;
  final void Function(int coins) onAddCoins;
  final void Function(double x, double y) onDust;
  final void Function(double x, double y) onCoinBurst;
  final void Function() onTriggerBossIntro;

  const CombatCallbacks({
    required this.onSfx,
    required this.onHurtHero,
    required this.onAddScore,
    required this.onAddCoins,
    required this.onDust,
    required this.onCoinBurst,
    required this.onTriggerBossIntro,
  });
}

bool rectsOverlap(
  double ax,
  double ay,
  double aw,
  double ah,
  double bx,
  double by,
  double bw,
  double bh,
) {
  return ax < bx + bw && ax + aw > bx && ay < by + bh && ay + ah > by;
}

void updateEnemiesPhysics({
  required double dt,
  required double tileSize,
  required List<EnemyEntity> enemies,
  required List<PlatformEntity> platforms,
  required List<ProjectileEntity> projectiles,
  required double heroX,
  required double heroY,
  required double heroW,
  required double heroH,
  required double heroVy,
  required void Function(double newVy) setHeroVy,
  required CombatCallbacks cb,
}) {
  const gravity = 1480.0;
  for (final e in enemies) {
    if (!e.alive) continue;
    if (e.hurtFlash > 0) e.hurtFlash = math.max(0, e.hurtFlash - dt);

    e.actionTimer += dt;
    if (e.type == 'roh_burung') {
      e.x += e.vx * dt;
      e.y = e.baseY + math.sin(e.actionTimer * 3.5) * 28;
    } else {
      e.vy = math.min(820.0, e.vy + gravity * dt);
      e.x += e.vx * dt;
      e.y += e.vy * dt;
      e.onGround = false;

      for (final p in platforms) {
        if (p.fallen || p.type == 'lava_surface' || p.type == 'bamboo_spikes') {
          continue;
        }
        if (e.x + e.width > p.x + 2 &&
            e.x < p.x + p.width - 2 &&
            e.vy >= 0 &&
            e.y + e.height >= p.y &&
            e.y + e.height <= p.y + 24) {
          e.y = p.y - e.height;
          e.vy = 0;
          e.onGround = true;
        }
      }
      if ((e.type == 'toraja_jumper' ||
              e.type == 'leyak' ||
              e.type == 'harimau_rimba') &&
          e.onGround &&
          e.actionTimer > 1.7) {
        e.actionTimer = 0;
        e.vy = e.type == 'harimau_rimba' ? -380 : -440;
        e.onGround = false;
      }
      if (e.type == 'pemburu_rawa' && e.actionTimer > 2.3) {
        e.actionTimer = 0;
        if ((e.x - heroX).abs() < 420) {
          projectiles.add(ProjectileEntity(
            fromHero: false,
            x: e.x + (e.facingRight ? e.width : 0),
            y: e.y + e.height * 0.4,
            vx: e.facingRight ? 260 : -260,
            vy: 0,
            radius: 10,
          ));
        }
      }
    }

    if (e.x <= e.minX) {
      e.x = e.minX;
      e.vx = e.vx.abs();
    } else if (e.x + e.width >= e.maxX + tileSize) {
      e.x = e.maxX + tileSize - e.width;
      e.vx = -e.vx.abs();
    }
    e.facingRight = e.vx > 0;

    if (rectsOverlap(heroX, heroY, heroW, heroH, e.x, e.y, e.width, e.height)) {
      final stomp = heroVy > 40 && (heroY + heroH) < (e.y + e.height * 0.62);
      if (stomp) {
        setHeroVy(-460);
        damageEnemy(e, 1, cb);
      } else {
        cb.onHurtHero(e.x + e.width / 2);
      }
    }
  }
}

void damageEnemy(EnemyEntity e, int dmg, CombatCallbacks cb) {
  e.hp -= dmg;
  e.hurtFlash = 0.25;
  cb.onSfx?.call('sfx_stomp.wav');
  if (e.hp <= 0) {
    e.alive = false;
    cb.onAddScore(200);
    cb.onDust(e.x + e.width / 2, e.y + e.height / 2);
  }
}

void updateBossCombat({
  required double dt,
  required double tileSize,
  required BossEntity? boss,
  required List<PlatformEntity> platforms,
  required List<ProjectileEntity> projectiles,
  required double heroX,
  required double heroY,
  required double heroW,
  required double heroH,
  required double heroVy,
  required void Function(double newVy) setHeroVy,
  required CombatCallbacks cb,
}) {
  final b = boss;
  if (b == null || !b.alive) return;
  if (!b.active && heroX >= b.arenaMinX - tileSize) {
    b.active = true;
    cb.onTriggerBossIntro();
    return;
  }
  if (!b.active) return;

  if (b.hurtFlash > 0) b.hurtFlash = math.max(0, b.hurtFlash - dt);
  const gravity = 1480.0;

  if (b.pattern != 'flight_fire_and_dive' || b.hp <= b.maxHp ~/ 2) {
    b.vy = math.min(820.0, b.vy + gravity * dt);
  } else {
    b.vy = math.sin(b.patternTimer * 3) * 60;
  }

  b.x += b.vx * dt;
  b.y += b.vy * dt;
  b.onGround = false;

  for (final p in platforms) {
    if (p.fallen || p.type == 'lava_surface' || p.type == 'bamboo_spikes') {
      continue;
    }
    if (b.x + b.width > p.x &&
        b.x < p.x + p.width &&
        b.vy >= 0 &&
        b.y + b.height >= p.y &&
        b.y + b.height <= p.y + 28) {
      b.y = p.y - b.height;
      b.vy = 0;
      b.onGround = true;
    }
  }

  if (b.x <= b.arenaMinX) {
    b.x = b.arenaMinX;
    b.vx = b.vx.abs();
  } else if (b.x + b.width >= b.arenaMaxX) {
    b.x = b.arenaMaxX - b.width;
    b.vx = -b.vx.abs();
  }
  b.facingRight = heroX > b.x;

  b.patternTimer -= dt;
  if (b.patternTimer <= 0) {
    final enraged = b.hp <= b.maxHp ~/ 2;
    final dir = heroX >= b.x ? 1.0 : -1.0;

    switch (b.pattern) {
      case 'keris_dash_and_leap':
        b.patternTimer = enraged ? 1.45 : 1.85;
        b.vx = dir * (enraged ? 210.0 : 165.0);
        if (b.onGround) b.vy = -480;
        projectiles.add(ProjectileEntity(
          fromHero: false,
          x: b.x + b.width / 2,
          y: b.y + b.height * 0.42,
          vx: dir * 320.0,
          vy: -30.0,
          radius: 13,
        ));
      case 'spear_volley':
        b.patternTimer = enraged ? 1.55 : 1.95;
        if (b.onGround) b.vy = -520;
        for (final vyOffset in const [-110.0, -25.0]) {
          projectiles.add(ProjectileEntity(
            fromHero: false,
            x: b.x + b.width / 2,
            y: b.y + b.height * 0.4,
            vx: dir * 300.0,
            vy: vyOffset,
            radius: 12,
          ));
        }
      case 'rangda_teleport_fire':
        b.patternTimer = enraged ? 1.4 : 1.8;
        if (enraged && b.onGround) {
          // Teleport across the arena when below 50% HP
          final mid = (b.arenaMinX + b.arenaMaxX) * 0.5;
          b.x = heroX < mid ? b.arenaMaxX - b.width - 12 : b.arenaMinX + 12;
          cb.onDust(b.x + b.width / 2, b.y + b.height / 2);
        } else if (b.onGround) {
          b.vy = -440;
        }
        for (final angleVy in const [-120.0, -45.0, 20.0]) {
          projectiles.add(ProjectileEntity(
            fromHero: false,
            x: b.x + b.width / 2,
            y: b.y + b.height * 0.45,
            vx: dir * 275.0,
            vy: angleVy,
            radius: 13,
          ));
        }
      case 'talawang_charge':
        b.patternTimer = enraged ? 1.5 : 1.9;
        b.vx = dir * (enraged ? 225.0 : 175.0);
        if (b.onGround) b.vy = -420;
        projectiles.add(ProjectileEntity(
          fromHero: false,
          x: b.x + b.width / 2,
          y: b.y + b.height * 0.48,
          vx: dir * 310.0,
          vy: -40.0,
          radius: 14,
        ));
      case 'flight_fire_and_dive':
        b.patternTimer = enraged ? 1.35 : 1.75;
        if (!enraged) {
          // Hovering aerial phase rains diagonal fire orbs
          projectiles.add(ProjectileEntity(
            fromHero: false,
            x: b.x + b.width / 2,
            y: b.y + b.height * 0.6,
            vx: dir * 240.0,
            vy: 90.0,
            radius: 14,
          ));
        } else {
          // Dive & ground charge phase
          b.vx = dir * 215.0;
          if (b.onGround) b.vy = -540;
          for (final d in const [-1.0, 1.0]) {
            projectiles.add(ProjectileEntity(
              fromHero: false,
              x: b.x + b.width / 2,
              y: b.y + b.height * 0.55,
              vx: d * 280.0,
              vy: -35.0,
              radius: 13,
            ));
          }
        }
      default: // 'jump_slam' & fallback
        b.patternTimer = enraged ? 1.6 : 2.0;
        if (b.onGround) b.vy = -520;
        for (final d in (enraged ? const [-1.0, 1.0] : [dir])) {
          projectiles.add(ProjectileEntity(
            fromHero: false,
            x: b.x + b.width / 2,
            y: b.y + b.height * 0.45,
            vx: d * 290.0,
            vy: -50.0,
            radius: 13,
          ));
        }
    }
  }

  if (rectsOverlap(heroX, heroY, heroW, heroH, b.x, b.y, b.width, b.height)) {
    final stomp = heroVy > 40 && (heroY + heroH) < (b.y + b.height * 0.52);
    if (stomp) {
      setHeroVy(-520);
      damageBoss(b, 1, cb);
    } else {
      cb.onHurtHero(b.x + b.width / 2);
    }
  }
}

void damageBoss(BossEntity? b, int dmg, CombatCallbacks cb) {
  if (b == null || !b.alive) return;
  b.hp -= dmg;
  b.hurtFlash = 0.25;
  cb.onSfx?.call('sfx_stomp.wav');
  if (b.hp <= 0) {
    b.alive = false;
    cb.onAddScore(1000);
    cb.onAddCoins(15);
    cb.onCoinBurst(b.x + b.width / 2, b.y + b.height / 2);
    cb.onSfx?.call('sfx_powerup.wav');
  }
}

void updateProjectilesPhysics({
  required double dt,
  required List<ProjectileEntity> projectiles,
  required List<PlatformEntity> platforms,
  required List<EnemyEntity> enemies,
  required BossEntity? boss,
  required double heroX,
  required double heroY,
  required double heroW,
  required double heroH,
  required CombatCallbacks cb,
}) {
  for (final pr in projectiles) {
    if (!pr.active) continue;
    pr.life -= dt;
    if (pr.life <= 0) {
      pr.active = false;
      continue;
    }
    if (pr.fromHero) pr.vy += 900.0 * dt;
    pr.x += pr.vx * dt;
    pr.y += pr.vy * dt;

    for (final p in platforms) {
      if (p.fallen || p.type == 'lava_surface' || p.type == 'bamboo_spikes') {
        continue;
      }
      if (pr.fromHero &&
          pr.x > p.x &&
          pr.x < p.x + p.width &&
          pr.y + pr.radius >= p.y &&
          pr.y - pr.radius <= p.y + 18 &&
          pr.vy > 0) {
        pr.y = p.y - pr.radius;
        pr.vy = -310;
      }
    }

    if (pr.fromHero) {
      for (final e in enemies) {
        if (!e.alive) continue;
        if (rectsOverlap(pr.x - pr.radius, pr.y - pr.radius, pr.radius * 2,
            pr.radius * 2, e.x, e.y, e.width, e.height)) {
          pr.active = false;
          damageEnemy(e, 1, cb);
          break;
        }
      }
      if (pr.active && boss != null && boss.alive && boss.active) {
        if (rectsOverlap(pr.x - pr.radius, pr.y - pr.radius, pr.radius * 2,
            pr.radius * 2, boss.x, boss.y, boss.width, boss.height)) {
          pr.active = false;
          damageBoss(boss, 1, cb);
        }
      }
    } else if (rectsOverlap(pr.x - pr.radius, pr.y - pr.radius, pr.radius * 2,
        pr.radius * 2, heroX, heroY, heroW, heroH)) {
      pr.active = false;
      cb.onHurtHero(pr.x);
    }
  }
  projectiles.removeWhere((p) => !p.active);
}
