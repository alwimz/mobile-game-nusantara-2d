import 'package:flutter/material.dart';

import '../../theme/nusantara_theme.dart';
import 'title_pixel_icons.dart';

export 'home_footer_bar.dart';
export 'title_pixel_icons.dart';

/// Tactile Wooden Feature Card for Home screen (Pilih Pulau, Toko Pustaka, Pusaka Budaya)
/// matching the reference's sculpted wood frame, crisp artwork, folded red ribbon,
/// warm parchment bottom, and pixel golden indicator arrow.
class HomeFeatureCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final String imageAsset;
  final HomeRibbonIconKind ribbonKind;
  final bool isHighlighted;
  final Animation<double> bounceAnimation;
  final double scale;
  final VoidCallback onTap;

  const HomeFeatureCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.imageAsset,
    required this.ribbonKind,
    required this.isHighlighted,
    required this.bounceAnimation,
    required this.scale,
    required this.onTap,
  });

  @override
  State<HomeFeatureCard> createState() => _HomeFeatureCardState();
}

class _HomeFeatureCardState extends State<HomeFeatureCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.scale;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 90),
        child: LayoutBuilder(
          builder: (context, cardBox) {
            final ribbonCenterY = cardBox.maxHeight * 0.59;
            final ribbonH = (32 * s).clamp(26.0, 40.0);
            final arrowSize = (31 * s).clamp(25.0, 38.0);

            return Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.topCenter,
              children: [
                // Sculpted Wood Outer Frame + Inner Cream Bevel + Clipped Content
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        NusantaraColors.woodHighlight,
                        NusantaraColors.woodBase,
                        NusantaraColors.woodBorderDark,
                      ],
                    ),
                    border: Border.all(
                      color: widget.isHighlighted
                          ? NusantaraColors.goldBright
                          : NusantaraColors.inkOutline,
                      width: widget.isHighlighted ? 3.0 : 2.2,
                    ),
                    boxShadow: [
                      if (widget.isHighlighted)
                        const BoxShadow(
                          color: Color(0xCCFFD54F),
                          blurRadius: 18,
                          spreadRadius: 2,
                        ),
                      const BoxShadow(
                        color: Color(0x99000000),
                        offset: Offset(0, 5),
                        blurRadius: 7,
                      ),
                    ],
                  ),
                  padding: EdgeInsets.all((5 * s).clamp(3.5, 6.5)),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color(0xFFE6C288),
                        width: 1.4,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8.5),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Artwork area (top 59%)
                          Expanded(
                            flex: 59,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.asset(
                                  widget.imageAsset,
                                  fit: BoxFit.cover,
                                  alignment: const Alignment(0, -0.2),
                                  gaplessPlayback: true,
                                  filterQuality: FilterQuality.medium,
                                ),
                                Positioned(
                                  left: 0,
                                  right: 0,
                                  bottom: 0,
                                  height: 16,
                                  child: Container(
                                    decoration: const BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Color(0x00000000),
                                          Color(0x551F140E),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Warm Parchment Description Area (bottom 41%)
                          Expanded(
                            flex: 41,
                            child: Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0xFFF8E7C0),
                                    Color(0xFFEBD09C),
                                  ],
                                ),
                              ),
                              padding: EdgeInsets.fromLTRB(
                                10,
                                (16 * s).clamp(13.0, 20.0),
                                10,
                                5,
                              ),
                              child: Center(
                                child: Text(
                                  widget.subtitle,
                                  textAlign: TextAlign.center,
                                  maxLines: 3,
                                  softWrap: true,
                                  overflow: TextOverflow.visible,
                                  style: TextStyle(
                                    fontFamily: NusantaraTheme.bodyFontFamily,
                                    fontSize: (10.2 * s).clamp(8.5, 12.6),
                                    fontWeight: FontWeight.w800,
                                    height: 1.15,
                                    color: NusantaraColors.textOnParchment,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Folded 3D Red Ribbon Overlapping the Artwork / Parchment Seam
                Positioned(
                  top: ribbonCenterY - ribbonH / 2,
                  left: -3,
                  right: -3,
                  height: ribbonH,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.centerLeft,
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _FoldedRibbonPainter(),
                          child: Padding(
                            padding: EdgeInsets.only(
                              left: (36 * s).clamp(31.0, 44.0),
                              right: (10 * s).clamp(8.0, 13.0),
                            ),
                            child: Center(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  widget.title,
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontFamily: NusantaraTheme.displayFontFamily,
                                    fontSize: (15 * s).clamp(12.0, 18.5),
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFFFFF8E7),
                                    shadows: const [
                                      Shadow(
                                        color: NusantaraColors.inkOutline,
                                        offset: Offset(0, 1.8),
                                        blurRadius: 1.5,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: (5 * s).clamp(4.0, 7.0),
                        child: PixelRibbonIcon(
                          kind: widget.ribbonKind,
                          size: (28 * s).clamp(24.0, 34.0),
                        ),
                      ),
                    ],
                  ),
                ),

                // Pixel Golden Bouncing Indicator Arrow on Highlighted Card
                if (widget.isHighlighted)
                  Positioned(
                    top: -(arrowSize + 10.5 * s),
                    child: AnimatedBuilder(
                      animation: widget.bounceAnimation,
                      builder: (context, child) {
                        return Transform.translate(
                          offset: Offset(
                            0,
                            (widget.bounceAnimation.value - 0.5) * 4.0,
                          ),
                          child: child,
                        );
                      },
                      child: Image.asset(
                        'assets/images/ui/home_arrow_down.png',
                        width: arrowSize,
                        height: arrowSize,
                        gaplessPlayback: true,
                        filterQuality: FilterQuality.none,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _FoldedRibbonPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    const tail = 9.0;

    // Left & right dark folded shadow wings
    final wingPaint = Paint()..color = const Color(0xFF7F1414);
    final outlinePaint = Paint()
      ..color = NusantaraColors.inkOutline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeJoin = StrokeJoin.round;

    final leftWing = Path()
      ..moveTo(tail, 4)
      ..lineTo(0, 8)
      ..lineTo(4, h / 2 + 2)
      ..lineTo(0, h - 2)
      ..lineTo(tail + 2, h - 4)
      ..close();
    final rightWing = Path()
      ..moveTo(w - tail, 4)
      ..lineTo(w, 8)
      ..lineTo(w - 4, h / 2 + 2)
      ..lineTo(w, h - 2)
      ..lineTo(w - tail - 2, h - 4)
      ..close();
    canvas.drawPath(leftWing, wingPaint);
    canvas.drawPath(leftWing, outlinePaint);
    canvas.drawPath(rightWing, wingPaint);
    canvas.drawPath(rightWing, outlinePaint);

    // Main center crimson ribbon body with subtle arch highlight
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(tail - 2, 0, w - (tail - 2) * 2, h),
      const Radius.circular(7),
    );
    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFEF4444),
          NusantaraColors.crimsonToraja,
          Color(0xFF8E1B1B),
        ],
      ).createShader(rect.outerRect);
    canvas.drawRRect(rect, bodyPaint);
    canvas.drawRRect(rect, outlinePaint);

    // Top inner highlight bevel
    final hiPaint = Paint()
      ..color = const Color(0x55FFF8E7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawLine(
      Offset(tail + 4, 2.5),
      Offset(w - tail - 4, 2.5),
      hiPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
