import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

import 'game_engine.dart';
import 'gameplay_atmosphere_painter.dart';
import 'sprite_atlas.dart';

class GameplayPainter extends CustomPainter {
  final GameEngine engine;
  final SpriteAtlas atlas;

  GameplayPainter({
    required this.engine,
    required this.atlas,
  });

  static final _pixelPaint = Paint()..filterQuality = FilterQuality.none;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.height / engine.mapHeightPx;
    final viewWorldW = size.width / scale;
    final maxCamX = math.max(0.0, engine.mapWidthPx - viewWorldW);
    final targetCamX = (engine.heroX - viewWorldW * 0.36).clamp(0.0, maxCamX);
    engine.cameraX = targetCamX;

    drawGameplayParallaxBackground(canvas, size, engine, atlas);
    drawGameplayBiomeAtmosphere(canvas, size, engine);

    canvas.save();
    canvas.scale(scale, scale);
    canvas.translate(-engine.cameraX, 0);

    _drawProps(canvas);
    _drawPlatforms(canvas);
    _drawBlocks(canvas);
    _drawCoins(canvas);
    _drawCheckpointAndGoal(canvas);
    _drawEnemies(canvas);
    _drawBoss(canvas);
    _drawHero(canvas);
    _drawProjectiles(canvas);
    _drawParticles(canvas);
    _drawMysteryRewards(canvas);

    canvas.restore();

    drawGameplayWeatherParticles(canvas, size, engine);
  }

  void _drawProps(Canvas canvas) {
    final ts = engine.tileSize;
    for (final pr in engine.level.props) {
      final img = atlas[pr.asset];
      if (img == null) continue;
      final dst = Rect.fromLTWH(pr.tx * ts, pr.ty * ts, pr.w * ts, pr.h * ts);
      if (pr.asset.contains('prop_temple_torch')) {
        final flicker = 0.85 + 0.15 * math.sin(engine.timeRemaining * 11 + pr.tx);
        canvas.drawCircle(
          Offset(dst.center.dx, dst.top + dst.height * 0.24),
          28 * flicker,
          Paint()..color = const Color(0x44F59E0B),
        );
      }
      final src = Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble());
      canvas.drawImageRect(img, src, dst, _pixelPaint);
    }
  }

  void _drawPlatforms(Canvas canvas) {
    final ts = engine.tileSize;
    for (final p in engine.platforms) {
      if (p.fallen) continue;
      final asset = p.crumbling
          ? 'assets/images/tiles/tile_crumble_plank.png'
          : switch (p.type) {
              'bamboo_spikes' => 'assets/images/props/prop_bamboo_spikes.png',
              'grass_andesit' => 'assets/images/tiles/tile_grass_andesit.png',
              'stone_candi' => 'assets/images/tiles/tile_stone_candi.png',
              'wood_bridge' => 'assets/images/tiles/tile_wood_bridge.png',
              'brick' => 'assets/images/tiles/tile_brick.png',
              'volcanic_rock' => 'assets/images/tiles/tile_volcanic_rock.png',
              'snow_ice' => 'assets/images/tiles/tile_snow_ice.png',
              'sand_beach' => 'assets/images/tiles/tile_sand_beach.png',
              'mossy_temple' => 'assets/images/tiles/tile_mossy_temple.png',
              'lava_surface' => 'assets/images/tiles/tile_lava_surface.png',
              _ => 'assets/images/tiles/tile_grass_terracotta.png',
            };
      final img = atlas[asset];
      if (img == null) continue;

      final shakeX = p.triggeredCrumble
          ? math.sin(engine.timeRemaining * 55.0) * 2.5
          : 0.0;
      final paint = p.triggeredCrumble
          ? (Paint()
            ..filterQuality = FilterQuality.none
            ..color = const Color(0xBBFFFFFF))
          : _pixelPaint;

      final cols = (p.width / ts).ceil();
      final rows = (p.height / ts).ceil();
      if (p.type == 'bamboo_spikes') {
        final src =
            Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble());
        for (var c = 0; c < cols; c++) {
          final w = math.min(ts, p.width - c * ts);
          final dst = Rect.fromLTWH(p.x + c * ts, p.y, w, p.height);
          canvas.drawImageRect(img, src, dst, paint);
        }
      } else if (p.crumbling || p.type == 'wood_bridge') {
        final src =
            Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble());
        for (var c = 0; c < cols; c += 2) {
          final w = math.min(ts * 2, p.width - c * ts);
          final dst = Rect.fromLTWH(p.x + shakeX + c * ts, p.y, w, ts * 0.85);
          canvas.drawImageRect(img, src, dst, paint);
        }
      } else {
        final src =
            Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble());
        final hasTopCrust = p.type == 'grass_terracotta' ||
            p.type == 'grass_andesit' ||
            p.type == 'volcanic_rock' ||
            p.type == 'snow_ice' ||
            p.type == 'sand_beach' ||
            p.type == 'mossy_temple';
        final dirtSrc = hasTopCrust
            ? Rect.fromLTWH(
                0,
                img.height * 0.34,
                img.width.toDouble(),
                img.height * 0.66,
              )
            : src;
        if (p.type == 'lava_surface') {
          final glowPulse =
              0.24 + 0.14 * math.sin(engine.timeRemaining * 6.5 + p.x * 0.02);
          canvas.drawRect(
            Rect.fromLTWH(p.x, p.y - 8, p.width, 14),
            Paint()..color = Color.fromRGBO(251, 146, 60, glowPulse),
          );
        }
        for (var r = 0; r < rows; r++) {
          final rowSrc = r == 0 ? src : dirtSrc;
          for (var c = 0; c < cols; c++) {
            final dst = Rect.fromLTWH(p.x + c * ts, p.y + r * ts, ts, ts);
            canvas.drawImageRect(img, rowSrc, dst, paint);
          }
        }
      }

      if (p.springX != null) {
        final springImg = atlas['assets/images/props/prop_spring_pad.png'];
        if (springImg != null) {
          canvas.drawImageRect(
            springImg,
            Rect.fromLTWH(
                0, 0, springImg.width.toDouble(), springImg.height.toDouble()),
            Rect.fromLTWH(p.springX!, p.y - 24, ts, 24),
            _pixelPaint,
          );
        }
      }
    }
  }

  void _drawBlocks(Canvas canvas) {
    for (final b in engine.blocks) {
      if (b.broken) continue;
      final isMystery = b.type.startsWith('mystery');
      final asset = isMystery
          ? 'assets/images/tiles/tile_mystery_block.png'
          : 'assets/images/tiles/tile_brick.png';
      final img = atlas[asset];
      if (img == null) continue;

      final paint = b.used
          ? (Paint()
            ..filterQuality = FilterQuality.none
            ..color = const Color(0xFF9E8A78)
            ..colorFilter = const ColorFilter.mode(
                Color(0x664A2511), BlendMode.multiply))
          : _pixelPaint;
      if (isMystery && !b.used) {
        final glowAlpha =
            (0.18 + 0.12 * math.sin(engine.timeRemaining * 5.2 + b.x * 0.05))
                .clamp(0.08, 0.34);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(b.x - 3, b.y - 3, b.size + 6, b.size + 6),
            const Radius.circular(8),
          ),
          Paint()..color = Color.fromRGBO(255, 213, 79, glowAlpha),
        );
      }
      canvas.drawImageRect(
        img,
        Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
        Rect.fromLTWH(b.x, b.y, b.size, b.size),
        paint,
      );
    }
  }

  void _drawCoins(Canvas canvas) {
    final img = atlas['assets/images/props/coin_gold.png'];
    if (img == null) return;
    final src = Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble());
    for (final c in engine.coins) {
      if (c.collected) continue;
      final pulse = 0.82 + 0.18 * math.cos(c.animTime * 5.0);
      final w = c.size * pulse;
      final dx = (c.size - w) / 2;
      canvas.drawImageRect(
        img,
        src,
        Rect.fromLTWH(c.x + dx, c.y, w, c.size),
        _pixelPaint,
      );
    }
  }

  void _drawCheckpointAndGoal(Canvas canvas) {
    final ts = engine.tileSize;
    final cpImg = atlas['assets/images/props/prop_checkpoint.png'];
    if (cpImg != null) {
      final src =
          Rect.fromLTWH(0, 0, cpImg.width.toDouble(), cpImg.height.toDouble());
      final cpX = engine.level.checkpoint.tx * ts;
      final cpY = engine.level.checkpoint.ty * ts - 28;
      final cpPaint = engine.checkpointReached
          ? _pixelPaint
          : (Paint()
            ..filterQuality = FilterQuality.none
            ..color = const Color(0xBBFFFFFF));
      if (engine.checkpointReached) {
        canvas.drawCircle(
          Offset(cpX + 19, cpY + 20),
          26,
          Paint()..color = const Color(0x444ADE80),
        );
        canvas.drawCircle(
          Offset(cpX + 19, cpY + 18),
          14,
          Paint()..color = const Color(0x7786EFAC),
        );
      }
      canvas.drawImageRect(
        cpImg,
        src,
        Rect.fromLTWH(cpX, cpY, 38, 76),
        cpPaint,
      );
    }

    // Goal Flag Beacon & fallback draw if not already placed in props
    final gx = engine.level.goalFlag.tx * ts;
    final gy = engine.level.goalFlag.ty * ts;
    final bossCleared = engine.boss == null || !engine.boss!.alive;
    if (bossCleared) {
      final pulse = 0.75 + 0.25 * math.sin(engine.timeRemaining * 5.0);
      canvas.drawCircle(
        Offset(gx + ts * 0.75, gy - ts * 1.2),
        34 * pulse,
        Paint()..color = const Color(0x33FFD54F),
      );
    }
    final hasFlagProp = engine.level.props
        .any((pr) => pr.asset.contains('prop_flag_merah_putih'));
    if (!hasFlagProp) {
      final goalImg = atlas['assets/images/props/prop_flag_merah_putih.png'];
      if (goalImg != null) {
        canvas.drawImageRect(
          goalImg,
          Rect.fromLTWH(
              0, 0, goalImg.width.toDouble(), goalImg.height.toDouble()),
          Rect.fromLTWH(gx, gy - ts * 3, ts * 2, ts * 4),
          _pixelPaint,
        );
      }
    }
  }

  void _drawEnemies(Canvas canvas) {
    for (final e in engine.enemies) {
      if (!e.alive) continue;
      final asset = switch (e.type) {
        'pendekar_silat' => 'assets/images/enemies/enemy_pendekar_silat.png',
        'harimau_rimba' => 'assets/images/enemies/enemy_harimau_rimba.png',
        'toraja_minion' || 'toraja_jumper' =>
          'assets/images/enemies/enemy_toraja_minion.png',
        'toraja_elite_guard' =>
          'assets/images/enemies/boss_panglima_toraja.png',
        'leyak' => 'assets/images/enemies/enemy_leyak.png',
        'cakra_guard' => 'assets/images/enemies/enemy_cakra_guard.png',
        'pemburu_rawa' => 'assets/images/enemies/enemy_pemburu_rawa.png',
        'roh_burung' => 'assets/images/enemies/enemy_roh_burung.png',
        'siluman_batu' => 'assets/images/enemies/enemy_siluman_batu.png',
        _ => 'assets/images/enemies/enemy_topeng_kayu.png',
      };
      final img = atlas[asset];
      if (img == null) continue;
      final hoverY = e.type == 'roh_burung'
          ? math.sin(engine.timeRemaining * 6.0 + e.x * 0.05) * 4.0
          : 0.0;
      final dst = Rect.fromLTWH(
          e.x - 4, e.y - 4 + hoverY, e.width + 8, e.height + 6);
      final paint = e.hurtFlash > 0
          ? (Paint()
            ..filterQuality = FilterQuality.none
            ..color = const Color(0xAAFF5252))
          : _pixelPaint;
      _drawFlippedImage(canvas, img, dst, flipX: e.facingRight, paint: paint);
      if (e.maxHp >= 2) {
        final barW = e.width * 0.72;
        final barX = e.x + (e.width - barW) / 2;
        final barY = e.y - 10 + hoverY;
        canvas.drawRect(
          Rect.fromLTWH(barX - 1, barY - 1, barW + 2, 6),
          Paint()..color = const Color(0xCC1F140E),
        );
        canvas.drawRect(
          Rect.fromLTWH(barX, barY, barW * (e.hp / e.maxHp).clamp(0.0, 1.0), 4),
          Paint()..color = e.maxHp >= 3 ? const Color(0xFFC084FC) : const Color(0xFFF59E0B),
        );
      }
    }
  }

  void _drawBoss(Canvas canvas) {
    final b = engine.boss;
    if (b == null || !b.alive) return;
    final img = atlas[b.asset];
    if (img == null) return;
    final dst = Rect.fromLTWH(b.x, b.y, b.width, b.height);
    final paint = b.hurtFlash > 0
        ? (Paint()
          ..filterQuality = FilterQuality.none
          ..color = const Color(0xAAFF5252))
        : _pixelPaint;
    _drawFlippedImage(canvas, img, dst, flipX: b.facingRight, paint: paint);
  }

  void _drawHero(Canvas canvas) {
    if (engine.invulnTimer > 0 && ((engine.invulnTimer * 14).floor() % 2 == 0)) {
      return;
    }
    final sheet = atlas[engine.hero.sheetAsset];
    if (sheet == null) return;

    // 4 frames horizontally in 512x128 sheet: 0=idle, 1=run1, 2=run2, 3=jump
    var frameIndex = 0;
    if (!engine.heroOnGround) {
      frameIndex = 3;
    } else if (engine.heroVx.abs() > 25) {
      frameIndex = 1 + ((engine.runAnimTime * 9).floor() % 2);
    }

    final frameW = sheet.width / 4.0;
    final src = Rect.fromLTWH(
        frameIndex * frameW, 0, frameW, sheet.height.toDouble());
    // Scale hero visually to ~1.50x tile height (accounting for ~12% transparent sprite sheet padding)
    // and bottom-anchor feet flush onto the physics ground plane.
    final renderSize = engine.tileSize * 1.72;
    final dst = Rect.fromLTWH(
      engine.heroX + (engine.heroW - renderSize) / 2,
      engine.heroY + engine.heroH - renderSize + 3.5,
      renderSize,
      renderSize,
    );

    if (!engine.heroFacingRight) {
      canvas.save();
      canvas.translate(dst.center.dx, dst.center.dy);
      canvas.scale(-1, 1);
      canvas.translate(-dst.center.dx, -dst.center.dy);
      canvas.drawImageRect(sheet, src, dst, _pixelPaint);
      canvas.restore();
    } else {
      canvas.drawImageRect(sheet, src, dst, _pixelPaint);
    }
  }

  void _drawProjectiles(Canvas canvas) {
    final fireImg = atlas['assets/images/props/fire_orb.png'];
    for (final pr in engine.projectiles) {
      if (fireImg != null) {
        final src = Rect.fromLTWH(
            0, 0, fireImg.width.toDouble(), fireImg.height.toDouble());
        final r = pr.radius * 1.4;
        final paint = pr.fromHero
            ? _pixelPaint
            : (Paint()
              ..filterQuality = FilterQuality.none
              ..colorFilter = const ColorFilter.mode(
                  Color(0xFF9333EA), BlendMode.modulate));
        canvas.drawImageRect(
          fireImg,
          src,
          Rect.fromCenter(
              center: Offset(pr.x, pr.y), width: r * 2, height: r * 2),
          paint,
        );
      }
    }
  }

  void _drawParticles(Canvas canvas) {
    final dustImg = atlas['assets/images/props/dust_puff.png'];
    final coinImg = atlas['assets/images/props/coin_gold.png'];
    for (final p in engine.particles) {
      final alpha = (p.life / p.maxLife).clamp(0.0, 1.0);
      final img = p.kind == 'spark' ? coinImg : dustImg;
      if (img == null) continue;
      final paint = Paint()
        ..filterQuality = FilterQuality.none
        ..color = Color.fromRGBO(255, 255, 255, alpha);
      final size = p.kind == 'spark' ? 14.0 : 24.0;
      canvas.drawImageRect(
        img,
        Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
        Rect.fromCenter(center: Offset(p.x, p.y), width: size, height: size),
        paint,
      );
    }
  }

  void _drawMysteryRewards(Canvas canvas) {
    final sparkleImg = atlas['assets/images/props/mystery_sparkle.png'];
    for (final r in engine.mysteryRewards) {
      final progress = (1.0 - (r.life / r.maxLife)).clamp(0.0, 1.0);
      final alpha = r.life < 0.35 ? (r.life / 0.35).clamp(0.0, 1.0) : 1.0;
      final popScale = progress < 0.22
          ? 0.7 + (progress / 0.22) * 0.48
          : (progress < 0.4 ? 1.18 - ((progress - 0.22) / 0.18) * 0.18 : 1.0);
      final accent = Color(r.accentColorValue).withValues(alpha: alpha * 0.42);

      canvas.drawCircle(
        Offset(r.x, r.y),
        22 * popScale,
        Paint()..color = accent,
      );

      if (sparkleImg != null) {
        final sPaint = Paint()
          ..filterQuality = FilterQuality.none
          ..color = Color.fromRGBO(255, 255, 255, alpha * 0.85);
        final sparkleSize = 36.0 * popScale;
        canvas.drawImageRect(
          sparkleImg,
          Rect.fromLTWH(
              0, 0, sparkleImg.width.toDouble(), sparkleImg.height.toDouble()),
          Rect.fromCenter(
            center: Offset(r.x, r.y),
            width: sparkleSize,
            height: sparkleSize,
          ),
          sPaint,
        );
      }

      final itemImg = atlas[r.asset];
      if (itemImg != null) {
        final itemSize = 32.0 * popScale;
        final iPaint = Paint()
          ..filterQuality = FilterQuality.none
          ..color = Color.fromRGBO(255, 255, 255, alpha);
        canvas.drawImageRect(
          itemImg,
          Rect.fromLTWH(
              0, 0, itemImg.width.toDouble(), itemImg.height.toDouble()),
          Rect.fromCenter(
            center: Offset(r.x, r.y),
            width: itemSize,
            height: itemSize,
          ),
          iPaint,
        );
      }

      final tp = TextPainter(
        text: TextSpan(
          text: '${r.label} ${r.subLabel}',
          style: TextStyle(
            color: Color(r.accentColorValue).withValues(alpha: alpha),
            fontSize: 11.5,
            fontWeight: FontWeight.w900,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final pillW = tp.width + 14;
      final pillH = tp.height + 6;
      final pillRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(r.x, r.y - 26),
          width: pillW,
          height: pillH,
        ),
        const Radius.circular(8),
      );
      canvas.drawRRect(
        pillRect,
        Paint()..color = Color.fromRGBO(31, 20, 14, alpha * 0.92),
      );
      canvas.drawRRect(
        pillRect,
        Paint()
          ..color = Color(r.accentColorValue).withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
      tp.paint(
        canvas,
        Offset(r.x - tp.width / 2, r.y - 26 - tp.height / 2),
      );
    }
  }

  void _drawFlippedImage(
    Canvas canvas,
    ui.Image img,
    Rect dst, {
    required bool flipX,
    required Paint paint,
  }) {
    final src = Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble());
    if (flipX) {
      canvas.save();
      canvas.translate(dst.center.dx, dst.center.dy);
      canvas.scale(-1, 1);
      canvas.translate(-dst.center.dx, -dst.center.dy);
      canvas.drawImageRect(img, src, dst, paint);
      canvas.restore();
    } else {
      canvas.drawImageRect(img, src, dst, paint);
    }
  }

  @override
  bool shouldRepaint(covariant GameplayPainter oldDelegate) => true;
}
