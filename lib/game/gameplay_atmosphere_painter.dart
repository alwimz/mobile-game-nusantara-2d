import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'game_engine.dart';
import 'sprite_atlas.dart';

/// Draws the parallax world backdrop with horizontal seamless wrapping & mood tint.
void drawGameplayParallaxBackground(
  Canvas canvas,
  Size size,
  GameEngine engine,
  SpriteAtlas atlas,
) {
  final bgAsset = engine.level.backgroundAsset;
  final bg = atlas[bgAsset];
  if (bg == null) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF1E88E5),
    );
    return;
  }
  final scaleFactor = size.height / bg.height;
  final drawW = bg.width * scaleFactor;
  final rawScroll = engine.cameraX * 0.28;
  // All world & sub-biome backgrounds wrap horizontally with seamless edges.
  final tx = -(rawScroll % drawW);
  const tileModeX = TileMode.repeated;

  final matrix = Float64List.fromList(<double>[
    scaleFactor, 0, 0, 0,
    0, scaleFactor, 0, 0,
    0, 0, 1, 0,
    tx, 0, 0, 1,
  ]);

  final bgTint = switch (engine.level.biomeMood) {
    'night' => const ColorFilter.mode(Color(0xFF6B7BB8), BlendMode.modulate),
    'storm' => const ColorFilter.mode(Color(0xFF8CA0B8), BlendMode.modulate),
    'volcano' => const ColorFilter.mode(Color(0xFFE09E82), BlendMode.modulate),
    'dusk' => const ColorFilter.mode(Color(0xFFF5BFA0), BlendMode.modulate),
    'glacier' => const ColorFilter.mode(Color(0xFFD8F0FF), BlendMode.modulate),
    _ => null,
  };

  final shaderPaint = Paint()
    ..filterQuality = FilterQuality.none
    ..colorFilter = bgTint
    ..shader = ui.ImageShader(
      bg,
      tileModeX,
      TileMode.clamp,
      matrix,
    );

  canvas.drawRect(Offset.zero & size, shaderPaint);
}

/// Draws atmospheric gradient, moon/stars or dusk sun for the active biome mood.
void drawGameplayBiomeAtmosphere(
  Canvas canvas,
  Size size,
  GameEngine engine,
) {
  final mood = engine.level.biomeMood;
  final Gradient? grad = switch (mood) {
    'volcano' => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0x662A0A08), Color(0x3D7C2D12), Color(0x55EA580C)],
      ),
    'night' => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0x88090D24), Color(0x551E1B4B), Color(0x33312E81)],
      ),
    'storm' => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0x660F172A), Color(0x44334155), Color(0x28475569)],
      ),
    'dusk' => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0x523B0764), Color(0x30C2410C), Color(0x24F59E0B)],
      ),
    'mist' => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0x28064E3B), Color(0x1E10B981), Color(0x3DCBD5E1)],
      ),
    'glacier' => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0x3CE0F2FE), Color(0x20BAE6FD), Color(0x30F8FAFC)],
      ),
    'coastal' => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0x180EA5E9), Color(0x1038BDF8), Color(0x22FEF3C7)],
      ),
    _ => null,
  };
  if (grad != null) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..shader = grad.createShader(Offset.zero & size),
    );
  }

  final t = engine.level.timeLimitSec - engine.timeRemaining;
  if (mood == 'night') {
    final moonCenter = Offset(size.width * 0.82, size.height * 0.2);
    canvas.drawCircle(
      moonCenter,
      28,
      Paint()..color = const Color(0x28E0E7FF),
    );
    canvas.drawCircle(
      moonCenter,
      16,
      Paint()..color = const Color(0xFFEEF2FF),
    );
    canvas.drawCircle(
      moonCenter.translate(6, -3),
      13,
      Paint()..color = const Color(0xFF1E1B4B),
    );
    for (var i = 0; i < 20; i++) {
      final sx = ((i * 151 + 29) % 1000) / 1000.0 * size.width;
      final sy = ((i * 83 + 17) % 1000) / 1000.0 * (size.height * 0.45);
      final twinkle = 0.4 + 0.6 * (0.5 + 0.5 * math.sin(t * 2.8 + i));
      canvas.drawRect(
        Rect.fromLTWH(sx, sy, 2.5, 2.5),
        Paint()..color = Color.fromRGBO(224, 231, 255, twinkle),
      );
    }
  } else if (mood == 'dusk') {
    final sunCenter = Offset(size.width * 0.76, size.height * 0.3);
    canvas.drawCircle(
      sunCenter,
      40,
      Paint()..color = const Color(0x33F97316),
    );
    canvas.drawCircle(
      sunCenter,
      22,
      Paint()..color = const Color(0xBBFDE047),
    );
  }
}

/// Draws ambient biome weather particles (snow, rain, volcanic embers, fireflies).
void drawGameplayWeatherParticles(
  Canvas canvas,
  Size size,
  GameEngine engine,
) {
  final mood = engine.level.biomeMood;
  if (mood == 'day') return;
  final t = engine.level.timeLimitSec - engine.timeRemaining;
  final paint = Paint();
  final count = switch (mood) {
    'glacier' => 30,
    'storm' => 34,
    'night' => 20,
    'coastal' => 12,
    _ => 18,
  };
  for (var i = 0; i < count; i++) {
    final seedX = ((i * 197 + 43) % 1000) / 1000.0;
    final seedY = ((i * 313 + 79) % 1000) / 1000.0;
    if (mood == 'glacier') {
      final px = ((seedX * size.width) + t * (18 + (i % 4) * 7)) % size.width;
      final py = ((seedY * size.height) + t * (48 + (i % 5) * 14)) % size.height;
      paint.color = Color.fromRGBO(240, 249, 255, 0.6 + (i % 3) * 0.14);
      final s = 2.5 + (i % 3);
      canvas.drawRect(Rect.fromLTWH(px, py, s, s), paint);
    } else if (mood == 'storm') {
      final px = ((seedX * size.width) - t * (140 + (i % 3) * 25)) % size.width;
      final py = ((seedY * size.height) + t * (340 + (i % 4) * 45)) % size.height;
      paint
        ..color = const Color(0x77BAE6FD)
        ..strokeWidth = 1.6;
      canvas.drawLine(Offset(px, py), Offset(px - 6, py + 14), paint);
    } else if (mood == 'volcano') {
      final px = ((seedX * size.width) + math.sin(t * 2.0 + i) * 18) % size.width;
      final py = size.height -
          (((seedY * size.height) + t * (44 + (i % 4) * 16)) % size.height);
      paint.color = (i % 2 == 0)
          ? const Color(0xCCFB923C)
          : const Color(0xCCFACC15);
      final s = 2.5 + (i % 3);
      canvas.drawRect(Rect.fromLTWH(px, py, s, s), paint);
    } else if (mood == 'coastal') {
      final px = ((seedX * size.width) + t * (22 + (i % 3) * 8)) % size.width;
      final py = ((seedY * size.height * 0.65) + math.sin(t * 1.4 + i) * 8) %
          size.height;
      paint.color = const Color(0x66FEF9C3);
      canvas.drawRect(Rect.fromLTWH(px, py, 2.5, 2.5), paint);
    } else {
      final px = ((seedX * size.width) + math.sin(t * 0.9 + i) * 24) % size.width;
      final py = ((seedY * size.height) + math.cos(t * 1.1 + i * 0.7) * 16) %
          size.height;
      final pulse = 0.32 + 0.48 * (0.5 + 0.5 * math.sin(t * 3.0 + i));
      paint.color = switch (mood) {
        'night' => Color.fromRGBO(165, 243, 252, pulse),
        'dusk' => Color.fromRGBO(253, 224, 71, pulse),
        _ => Color.fromRGBO(167, 243, 208, pulse),
      };
      canvas.drawRect(Rect.fromLTWH(px, py, 3, 3), paint);
    }
  }
}
