import 'package:flutter/material.dart';

import '../../theme/nusantara_theme.dart';

enum HomeRibbonIconKind { map, book, gunungan }

/// Crisp HD pixel-art icon for the 3 Home feature card ribbons (map, book, gunungan).
class PixelRibbonIcon extends StatelessWidget {
  final HomeRibbonIconKind kind;
  final double size;

  const PixelRibbonIcon({super.key, required this.kind, required this.size});

  String get _assetPath => switch (kind) {
        HomeRibbonIconKind.map => 'assets/images/ui/ribbon_icon_map.png',
        HomeRibbonIconKind.book => 'assets/images/ui/ribbon_icon_book.png',
        HomeRibbonIconKind.gunungan =>
          'assets/images/ui/ribbon_icon_gunungan.png',
      };

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Image.asset(
        _assetPath,
        fit: BoxFit.contain,
        gaplessPlayback: true,
        filterQuality: FilterQuality.medium,
      ),
    );
  }
}

class PixelHibiscusBadge extends StatelessWidget {
  final double size;
  const PixelHibiscusBadge({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: const _PixelHibiscusPainter(),
    );
  }
}

class _PixelHibiscusPainter extends CustomPainter {
  const _PixelHibiscusPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const rows = [
      '...OO..OO...',
      '..ORROORRO..',
      '.ORRRRRRRRO.',
      '.ORRYYYYRRO.',
      '..ORRRRRRO..',
      '.GORRYYRROG.',
      'GGORRRRRROGG',
      '.G.OOOOOO.G.',
    ];
    const palette = <String, Color>{
      'O': NusantaraColors.inkOutline,
      'R': Color(0xFFF43F5E),
      'Y': Color(0xFFFFD54F),
      'G': Color(0xFF4ADE80),
    };
    final px = size.width / 12;
    final py = size.height / 8;
    for (var y = 0; y < rows.length; y++) {
      for (var x = 0; x < 12; x++) {
        final ch = rows[y][x];
        final c = palette[ch];
        if (c == null) continue;
        canvas.drawRect(
          Rect.fromLTWH(x * px, y * py, px + 0.3, py + 0.3),
          Paint()..color = c,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
