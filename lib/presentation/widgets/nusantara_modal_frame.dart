import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../theme/nusantara_theme.dart';
import 'game_ui_widgets.dart';

/// Shared folded 3D crimson ribbon banner matching HomeFeatureCard ribbons.
class NusantaraFoldedRibbon extends StatelessWidget {
  final String title;
  final double height;
  final double fontSize;
  final bool showTorajaTrim;

  const NusantaraFoldedRibbon({
    super.key,
    required this.title,
    this.height = 36,
    this.fontSize = 16,
    this.showTorajaTrim = true,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: CustomPaint(
        painter: const _NusantaraFoldedRibbonPainter(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (showTorajaTrim) ...[
                    SvgPicture.asset(
                      'assets/images/ui/toraja_diamond_trim.svg',
                      width: 18,
                      height: 18,
                    ),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    title,
                    maxLines: 1,
                    style: TextStyle(
                      fontFamily: NusantaraTheme.displayFontFamily,
                      fontSize: fontSize,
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
                  if (showTorajaTrim) ...[
                    const SizedBox(width: 8),
                    SvgPicture.asset(
                      'assets/images/ui/toraja_diamond_trim.svg',
                      width: 18,
                      height: 18,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NusantaraFoldedRibbonPainter extends CustomPainter {
  const _NusantaraFoldedRibbonPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    const tail = 10.0;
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

    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(tail - 2, 0, w - (tail - 2) * 2, h),
      const Radius.circular(8),
    );
    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          NusantaraColors.ribbonRedLight,
          NusantaraColors.ribbonRed,
          NusantaraColors.ribbonRedDark,
        ],
      ).createShader(rect.outerRect);
    canvas.drawRRect(rect, bodyPaint);
    canvas.drawRRect(rect, outlinePaint);

    final hiPaint = Paint()
      ..color = const Color(0x66FFF8E7)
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

/// Sculpted Nusantara game modal container with a top overlapping folded crimson
/// header ribbon flanked by Toraja diamond ornaments and double-bevel wood frame.
class NusantaraModalPanel extends StatelessWidget {
  final String headerTitle;
  final String? headerSubtitle;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double maxWidth;
  final Color innerBg;
  final Widget? trailingHeaderAction;

  const NusantaraModalPanel({
    super.key,
    required this.headerTitle,
    required this.child,
    this.headerSubtitle,
    this.padding = const EdgeInsets.fromLTRB(16, 22, 16, 16),
    this.maxWidth = 440,
    this.innerBg = const Color(0xFF231914),
    this.trailingHeaderAction,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 18),
            child: WoodPlaquePanel(
              overrideBg: innerBg,
              highlighted: true,
              frameThickness: 5.0,
              borderRadius: 18,
              padding: padding,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (headerSubtitle != null && headerSubtitle!.isNotEmpty) ...[
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: trailingHeaderAction != null ? 40 : 0,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              NusantaraColors.parchmentLight,
                              NusantaraColors.parchmentEdge,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: NusantaraColors.inkOutline,
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          headerSubtitle!,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: NusantaraColors.textOnParchment,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  child,
                ],
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 16,
            right: 16,
            child: NusantaraFoldedRibbon(
              title: headerTitle,
              height: 36,
              fontSize: 16,
              showTorajaTrim: true,
            ),
          ),
          if (trailingHeaderAction != null)
            Positioned(
              top: 38,
              right: 12,
              child: trailingHeaderAction!,
            ),
        ],
      ),
    );
  }
}

/// Shared tactile wooden dropdown selector with 3D lip shadow and inner bevel.
class LabeledWoodDropdown<T> extends StatelessWidget {
  final String label;
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  const LabeledWoodDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: NusantaraColors.textSubtleOnDark,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 46,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                NusantaraColors.woodHighlight,
                NusantaraColors.woodBase,
                NusantaraColors.woodBorderDark,
              ],
            ),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: NusantaraColors.inkOutline,
              width: 1.8,
            ),
            boxShadow: const [
              BoxShadow(
                color: NusantaraColors.inkOutline,
                offset: Offset(0, 2.5),
              ),
            ],
          ),
          padding: const EdgeInsets.all(1.5),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 11),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(9),
              border: Border.all(
                color: const Color(0x44E6C288),
                width: 1.0,
              ),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<T>(
                value: value,
                isExpanded: true,
                dropdownColor: NusantaraColors.obsidianSurface,
                iconEnabledColor: NusantaraColors.goldBright,
                style: const TextStyle(
                  color: NusantaraColors.textOnDark,
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                ),
                items: items,
                onChanged: onChanged,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
