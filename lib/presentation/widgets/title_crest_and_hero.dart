import 'package:flutter/material.dart';

import '../../domain/models/game_models.dart';
import '../../theme/nusantara_theme.dart';

/// Center Title Crest using crisp 16-bit pixel art matching the client reference
/// ("Petualangan Nusantara - Jelajahi Keindahan Indonesia" + Garuda + Merah-Putih).
class HomeTitleCrest extends StatelessWidget {
  final double scale;

  const HomeTitleCrest({super.key, required this.scale});

  @override
  Widget build(BuildContext context) {
    final crestHeight = (118 * scale).clamp(96.0, 168.0);
    return Semantics(
      header: true,
      label: 'Petualangan Nusantara - Jelajahi Keindahan Indonesia',
      child: SizedBox(
        height: crestHeight,
        child: Image.asset(
          'assets/images/ui/home_title_crest.png',
          fit: BoxFit.contain,
          gaplessPlayback: true,
          filterQuality: FilterQuality.none,
        ),
      ),
    );
  }
}

/// Left Hero Mascot standing on crisp 16-bit grass/terracotta cliff with speech bubble.
class HomeHeroMascot extends StatelessWidget {
  final Animation<double> floatAnimation;
  final PlayerSummaryDto? summary;
  final double scale;
  final double cliffExtraDrop;
  final bool flushLeft;

  const HomeHeroMascot({
    super.key,
    required this.floatAnimation,
    required this.summary,
    required this.scale,
    this.cliffExtraDrop = 28.0,
    this.flushLeft = false,
  });

  @override
  Widget build(BuildContext context) {
    final portraitPath = summary?.activeHeroPortrait ??
        'assets/images/heroes/hero_toraja_portrait.png';
    final sheetPath = portraitPath.replaceFirst('_portrait.png', '_sheet.png');
    final spriteSize = (144 * scale).clamp(110.0, 186.0);
    final tileW = (36 * scale).clamp(28.0, 46.0);

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment:
          flushLeft ? CrossAxisAlignment.stretch : CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Mascot & speech bubble centered cleanly over the cliff top plateau
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Warm parchment speech bubble
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: (10 * scale).clamp(8.0, 14.0),
                  vertical: (5 * scale).clamp(4.0, 8.0),
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8E7),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: NusantaraColors.woodBorderDark,
                    width: 2.2,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x55000000),
                      offset: Offset(0, 3),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: Text(
                  'Ayo jelajahi\npulau-pulau Indonesia!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: NusantaraTheme.bodyFontFamily,
                    fontSize: (10.5 * scale).clamp(9.0, 12.5),
                    fontWeight: FontWeight.w800,
                    height: 1.18,
                    color: NusantaraColors.textOnParchment,
                  ),
                ),
              ),
              CustomPaint(
                size: const Size(16, 8),
                painter: _BubbleTailPainter(),
              ),
              AnimatedBuilder(
                animation: floatAnimation,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(0, 2.0 + floatAnimation.value * 2.5),
                    child: child,
                  );
                },
                child: SizedBox(
                  width: spriteSize,
                  height: spriteSize,
                  child: ClipRect(
                    child: OverflowBox(
                      alignment: Alignment.centerLeft,
                      minWidth: spriteSize * 4,
                      maxWidth: spriteSize * 4,
                      minHeight: spriteSize,
                      maxHeight: spriteSize,
                      child: Image.asset(
                        sheetPath,
                        width: spriteSize * 4,
                        height: spriteSize,
                        fit: BoxFit.fill,
                        gaplessPlayback: true,
                        filterQuality: FilterQuality.none,
                        errorBuilder: (ctx, err, st) => Image.asset(
                          portraitPath,
                          width: spriteSize,
                          height: spriteSize,
                          gaplessPlayback: true,
                          filterQuality: FilterQuality.none,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        // Grounded 16-bit Pixel Grass & Terracotta Cliff anchored flush to bottom-left
        _GroundedCliffPedestal(
          tileSize: tileW,
          scale: scale,
          extraDrop: cliffExtraDrop,
          flushLeft: flushLeft,
        ),
      ],
    );
  }
}

class _GroundedCliffPedestal extends StatelessWidget {
  final double tileSize;
  final double scale;
  final double extraDrop;
  final bool flushLeft;

  const _GroundedCliffPedestal({
    required this.tileSize,
    required this.scale,
    required this.extraDrop,
    required this.flushLeft,
  });

  @override
  Widget build(BuildContext context) {
    final topRowH = (24 * scale).clamp(18.0, 32.0);
    final earthRows = extraDrop > 36 ? 3 : 2;
    final earthRowH = (22 * scale).clamp(16.0, 30.0);

    Widget buildCliffBody(double width) {
      final cols = (width / tileSize).ceil().clamp(4, 10);
      final cornerRadius = flushLeft
          ? const BorderRadius.only(topRight: Radius.circular(18))
          : const BorderRadius.only(
              topLeft: Radius.circular(14),
              topRight: Radius.circular(14),
            );

      return SizedBox(
        width: width,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Organic grounded terracotta rock cliff with vibrant grass overhang
            Container(
              decoration: BoxDecoration(
                border: Border(
                  top: const BorderSide(
                      color: NusantaraColors.inkOutline, width: 2.4),
                  right: const BorderSide(
                      color: NusantaraColors.inkOutline, width: 2.4),
                  left: flushLeft
                      ? BorderSide.none
                      : const BorderSide(
                          color: NusantaraColors.inkOutline, width: 2.4),
                  bottom: flushLeft
                      ? BorderSide.none
                      : const BorderSide(
                          color: NusantaraColors.inkOutline, width: 2.4),
                ),
                borderRadius: cornerRadius,
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x80000000),
                    offset: Offset(4, 3),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: cornerRadius,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Top vibrant grassy ledge overhang
                    Row(
                      children: List.generate(cols, (_) {
                        return Expanded(
                          child: Image.asset(
                            'assets/images/tiles/tile_grass_terracotta.png',
                            height: topRowH,
                            fit: BoxFit.cover,
                            alignment: Alignment.topCenter,
                            gaplessPlayback: true,
                            filterQuality: FilterQuality.none,
                          ),
                        );
                      }),
                    ),
                    // Multi-layered terracotta rock cliff body extending down to ground
                    ...List.generate(earthRows, (_) {
                      return Row(
                        children: List.generate(cols, (_) {
                          return Expanded(
                            child: SizedBox(
                              height: earthRowH,
                              child: ClipRect(
                                child: Align(
                                  alignment: Alignment.bottomCenter,
                                  heightFactor: 0.66,
                                  child: Image.asset(
                                    'assets/images/tiles/tile_grass_terracotta.png',
                                    width: double.infinity,
                                    height: earthRowH / 0.66,
                                    fit: BoxFit.cover,
                                    gaplessPlayback: true,
                                    filterQuality: FilterQuality.none,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      );
                    }),
                  ],
                ),
              ),
            ),
            // Lush 16-bit foreground grass tufts + red hibiscus flowers grounding the cliff base
            Positioned(
              left: flushLeft ? 2 : 6,
              bottom: 0,
              child: CustomPaint(
                size: Size(42 * scale, 24 * scale),
                painter: const _CliffFoliagePainter(withFlower: true),
              ),
            ),
            Positioned(
              right: -8,
              bottom: 2,
              child: CustomPaint(
                size: Size(36 * scale, 20 * scale),
                painter:
                    const _CliffFoliagePainter(mirrored: true, withFlower: true),
              ),
            ),
          ],
        ),
      );
    }

    if (flushLeft) {
      return LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth.isFinite ? c.maxWidth : tileSize * 5;
          return buildCliffBody(w);
        },
      );
    }

    return buildCliffBody(tileSize * 5);
  }
}

class _CliffFoliagePainter extends CustomPainter {
  final bool mirrored;
  final bool withFlower;
  const _CliffFoliagePainter({this.mirrored = false, this.withFlower = false});

  @override
  void paint(Canvas canvas, Size size) {
    final px = size.width / 12;
    final py = size.height / 7;
    const pixels = [
      [1, 3, 2], [2, 2, 2], [3, 2, 1], [4, 1, 1], [5, 2, 2],
      [6, 3, 1], [7, 2, 2], [8, 3, 2], [9, 3, 1], [10, 4, 2],
      [0, 4, 2], [1, 4, 1], [2, 3, 1], [3, 3, 2], [4, 2, 1],
      [5, 3, 1], [6, 4, 2], [7, 3, 1], [8, 4, 1], [9, 4, 2], [10, 5, 3], [11, 5, 2],
      [0, 5, 3], [1, 5, 2], [2, 4, 2], [3, 4, 1], [4, 3, 2],
      [5, 4, 2], [6, 5, 3], [7, 4, 2], [8, 5, 2], [9, 5, 3],
      [0, 6, 0], [1, 6, 3], [2, 6, 3], [3, 6, 2], [4, 6, 3],
      [5, 6, 3], [6, 6, 2], [7, 6, 3], [8, 6, 3], [9, 6, 3], [10, 6, 0],
    ];
    final colors = [
      NusantaraColors.inkOutline,
      const Color(0xFF4ADE80),
      const Color(0xFF16A34A),
      const Color(0xFF14532D),
      const Color(0xFFF43F5E), // hibiscus red
      const Color(0xFFFFD54F), // hibiscus yellow center
    ];
    for (final p in pixels) {
      final gx = mirrored ? (11 - p[0]) : p[0];
      canvas.drawRect(
        Rect.fromLTWH(gx * px, p[1] * py, px + 0.4, py + 0.4),
        Paint()..color = colors[p[2]],
      );
    }
    if (withFlower) {
      const flowerPx = [
        [4, 2, 4], [5, 2, 4], [3, 3, 4], [4, 3, 5], [5, 3, 4], [4, 4, 4],
      ];
      for (final p in flowerPx) {
        final gx = mirrored ? (11 - p[0]) : p[0];
        canvas.drawRect(
          Rect.fromLTWH(gx * px, p[1] * py, px + 0.4, py + 0.4),
          Paint()..color = colors[p[2]],
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CliffFoliagePainter oldDelegate) =>
      oldDelegate.mirrored != mirrored || oldDelegate.withFlower != withFlower;
}

class _BubbleTailPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = const Color(0xFFFFF8E7);
    final stroke = Paint()
      ..color = NusantaraColors.woodBorderDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;
    final path = Path()
      ..moveTo(2, 0)
      ..lineTo(size.width * 0.65, size.height)
      ..lineTo(size.width - 2, 0)
      ..close();
    canvas.drawPath(path, fill);
    canvas.drawLine(
      const Offset(2, 0),
      Offset(size.width * 0.65, size.height),
      stroke,
    );
    canvas.drawLine(
      Offset(size.width * 0.65, size.height),
      Offset(size.width - 2, 0),
      stroke,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
