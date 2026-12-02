import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../domain/models/game_models.dart';

class SpriteAtlas {
  final Map<String, ui.Image> _images = {};

  ui.Image? operator [](String assetPath) => _images[assetPath];

  Future<void> loadForLevel(LevelDefinitionDto level, HeroDto hero) async {
    final paths = <String>{
      level.backgroundAsset,
      hero.sheetAsset,
      'assets/images/tiles/tile_grass_terracotta.png',
      'assets/images/tiles/tile_grass_andesit.png',
      'assets/images/tiles/tile_stone_candi.png',
      'assets/images/tiles/tile_brick.png',
      'assets/images/tiles/tile_mystery_block.png',
      'assets/images/tiles/tile_wood_bridge.png',
      'assets/images/tiles/tile_volcanic_rock.png',
      'assets/images/tiles/tile_snow_ice.png',
      'assets/images/tiles/tile_sand_beach.png',
      'assets/images/tiles/tile_mossy_temple.png',
      'assets/images/tiles/tile_crumble_plank.png',
      'assets/images/tiles/tile_lava_surface.png',
      'assets/images/props/coin_gold.png',
      'assets/images/props/fire_orb.png',
      'assets/images/props/heart_pixel.png',
      'assets/images/props/mystery_sparkle.png',
      'assets/images/props/dust_puff.png',
      'assets/images/props/prop_flag_merah_putih.png',
      'assets/images/props/prop_checkpoint.png',
      'assets/images/props/prop_spring_pad.png',
      'assets/images/props/prop_bamboo_spikes.png',
      'assets/images/props/prop_temple_torch.png',
      'assets/images/props/prop_candi_majapahit.png',
      'assets/images/enemies/enemy_pendekar_silat.png',
      'assets/images/enemies/enemy_harimau_rimba.png',
      'assets/images/enemies/enemy_topeng_kayu.png',
      'assets/images/enemies/enemy_toraja_minion.png',
      'assets/images/enemies/enemy_leyak.png',
      'assets/images/enemies/enemy_pemburu_rawa.png',
      'assets/images/enemies/enemy_siluman_batu.png',
      'assets/images/enemies/enemy_cakra_guard.png',
      'assets/images/enemies/enemy_roh_burung.png',
      'assets/images/enemies/boss_panglima_toraja.png',
      for (final p in level.props) p.asset,
      if (level.boss != null) level.boss!.asset,
    };

    await Future.wait(paths.map(_loadImage));
  }

  Future<void> _loadImage(String assetPath) async {
    if (_images.containsKey(assetPath)) return;
    try {
      final data = await rootBundle.load(assetPath);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      _images[assetPath] = frame.image;
    } catch (e) {
      debugPrint('SpriteAtlas failed to load $assetPath: $e');
    }
  }

  void dispose() {
    for (final img in _images.values) {
      img.dispose();
    }
    _images.clear();
  }
}
