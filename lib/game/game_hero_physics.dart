import 'dart:math' as math;

import 'game_combat_system.dart';
import 'game_entities.dart';

class HeroPhysicsState {
  double x;
  double y;
  double vx = 0;
  double vy = 0;
  bool facingRight = true;
  bool onGround = false;
  bool onIce = false;
  double coyoteTimer = 0;
  double jumpBufferTimer = 0;
  double runAnimTime = 0;

  HeroPhysicsState({required this.x, required this.y});
}

void stepHeroPhysics({
  required double dt,
  required GameInputState input,
  required HeroPhysicsState hero,
  required double heroW,
  required double heroH,
  required double speedFactor,
  required double tileSize,
  required double mapWidthPx,
  required double mapHeightPx,
  required double fireCooldown,
  required double fireDelay,
  required bool hasFireUpgrade,
  required List<PlatformEntity> platforms,
  required List<BlockEntity> blocks,
  required List<ProjectileEntity> projectiles,
  required void Function() onConsumeFireCooldown,
  required void Function(BlockEntity block) onBlockHitBelow,
  required void Function(double x, double y) onDust,
  required void Function(double hazardCenterX) onLavaHit,
  required void Function() onPitfall,
  required void Function(String sfxName)? onSfx,
}) {
  const gravity = 1580.0;
  final maxMoveSpeed = (hero.onIce ? 310.0 : 275.0) * speedFactor;
  final accel = hero.onIce ? 1280.0 : 1850.0;
  final friction = hero.onIce ? 360.0 : 1650.0;

  if (input.left && !input.right) {
    hero.vx = math.max(-maxMoveSpeed, hero.vx - accel * dt);
    hero.facingRight = false;
  } else if (input.right && !input.left) {
    hero.vx = math.min(maxMoveSpeed, hero.vx + accel * dt);
    hero.facingRight = true;
  } else {
    if (hero.vx.abs() <= friction * dt) {
      hero.vx = 0;
    } else {
      hero.vx -= hero.vx.sign * friction * dt;
    }
  }

  if (hero.onGround) {
    hero.coyoteTimer = 0.085;
    if (hero.vx.abs() > 40) {
      hero.runAnimTime += dt;
      if (math.Random().nextDouble() < dt * 7.5) {
        onDust(hero.x + heroW / 2, hero.y + heroH);
      }
    } else {
      hero.runAnimTime = 0;
    }
  } else {
    hero.coyoteTimer = math.max(0, hero.coyoteTimer - dt);
  }

  if (input.jumpJustPressed) {
    hero.jumpBufferTimer = 0.11;
  } else {
    hero.jumpBufferTimer = math.max(0, hero.jumpBufferTimer - dt);
  }

  if (hero.jumpBufferTimer > 0 && hero.coyoteTimer > 0) {
    hero.vy = -650.0;
    hero.onGround = false;
    hero.coyoteTimer = 0;
    hero.jumpBufferTimer = 0;
    onDust(hero.x + heroW / 2, hero.y + heroH);
    onSfx?.call('sfx_jump.wav');
  }

  if (!input.jumpHeld && hero.vy < -240) {
    hero.vy *= 0.85;
  }

  if (input.fireJustPressed && fireCooldown <= 0) {
    onConsumeFireCooldown();
    final dir = hero.facingRight ? 1.0 : -1.0;
    projectiles.add(ProjectileEntity(
      fromHero: true,
      x: hero.x + (hero.facingRight ? heroW + 4 : -14),
      y: hero.y + heroH * 0.45,
      vx: dir * (hasFireUpgrade ? 490.0 : 420.0),
      vy: -40.0,
    ));
    onSfx?.call('sfx_fireball.wav');
  }

  hero.vy = math.min(920.0, hero.vy + gravity * dt);

  hero.x = (hero.x + hero.vx * dt).clamp(0.0, mapWidthPx - heroW);
  for (final b in blocks) {
    if (b.broken) continue;
    if (rectsOverlap(hero.x, hero.y, heroW, heroH, b.x, b.y, b.size, b.size)) {
      if (hero.vx > 0) {
        hero.x = b.x - heroW;
        hero.vx = 0;
      } else if (hero.vx < 0) {
        hero.x = b.x + b.size;
        hero.vx = 0;
      }
    }
  }

  final prevBottom = hero.y + heroH;
  hero.y += hero.vy * dt;
  hero.onGround = false;
  hero.onIce = false;

  for (final p in platforms) {
    if (p.fallen) continue;
    if (p.type == 'lava_surface' || p.type == 'bamboo_spikes') {
      final isSpike = p.type == 'bamboo_spikes';
      final hitW = isSpike ? math.max(8.0, p.width - 12) : math.max(8.0, p.width - 8);
      if (rectsOverlap(
          hero.x, hero.y, heroW, heroH, p.x + (isSpike ? 6 : 4), p.y + (isSpike ? 6 : 6), hitW, p.height)) {
        hero.y = p.y - heroH - 2;
        hero.vy = isSpike ? -470.0 : -540.0;
        hero.onGround = false;
        onDust(hero.x + heroW / 2, p.y);
        onLavaHit(p.x + p.width / 2);
      }
      continue;
    }
    final horiz = hero.x + heroW > p.x + 2 && hero.x < p.x + p.width - 2;
    if (horiz &&
        hero.vy >= 0 &&
        prevBottom <= p.y + 14 &&
        hero.y + heroH >= p.y) {
      hero.y = p.y - heroH;
      if (p.springX != null &&
          (hero.x + heroW / 2 - (p.springX! + tileSize / 2)).abs() <
              tileSize * 0.75) {
        hero.vy = -860.0;
        hero.onGround = false;
        onSfx?.call('sfx_jump.wav');
      } else {
        hero.vy = 0;
        hero.onGround = true;
        if (p.type == 'snow_ice') hero.onIce = true;
        hero.x += (p.x - p.prevX);
        if (p.crumbling && !p.triggeredCrumble) {
          p.triggeredCrumble = true;
          p.crumbleTimer = 0.55;
        }
      }
    } else if (p.height > tileSize * 1.2 &&
        rectsOverlap(
            hero.x, hero.y, heroW, heroH, p.x, p.y, p.width, p.height)) {
      if (hero.x + heroW / 2 < p.x + p.width / 2) {
        hero.x = p.x - heroW;
      } else {
        hero.x = p.x + p.width;
      }
      hero.vx = 0;
    }
  }

  for (final b in blocks) {
    if (b.broken) continue;
    if (rectsOverlap(hero.x, hero.y, heroW, heroH, b.x, b.y, b.size, b.size)) {
      if (hero.vy >= 0 && prevBottom <= b.y + 12) {
        hero.y = b.y - heroH;
        hero.vy = 0;
        hero.onGround = true;
      } else if (hero.vy < 0) {
        hero.y = b.y + b.size;
        hero.vy = 80;
        onBlockHitBelow(b);
      }
    }
  }

  if (hero.y > mapHeightPx + 72) {
    onPitfall();
  }
}
