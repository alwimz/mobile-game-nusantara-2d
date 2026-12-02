import 'package:flutter/material.dart';

import '../../theme/nusantara_theme.dart';
import 'title_pixel_icons.dart';

/// Bottom slogan wooden plaque + mandatory uppercase developer credit ("DEPELOPER BY MUH ALWI SYAHRIR").
class HomeFooterBar extends StatelessWidget {
  final double scale;

  const HomeFooterBar({super.key, required this.scale});

  @override
  Widget build(BuildContext context) {
    final hibiscusSize = (19 * scale).clamp(15.0, 23.0);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: (18 * scale).clamp(12.0, 26.0),
            vertical: (4.5 * scale).clamp(3.0, 6.5),
          ),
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
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: NusantaraColors.inkOutline,
              width: 2.2,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x88000000),
                offset: Offset(0, 3),
                blurRadius: 4,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PixelHibiscusBadge(size: hibiscusSize),
              const SizedBox(width: 8),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Mari lestarikan budaya Indonesia melalui petualangan yang seru!',
                    maxLines: 1,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: NusantaraTheme.displayFontFamily,
                      fontSize: (11.5 * scale).clamp(10.0, 14.0),
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFFFFF8E7),
                      shadows: const [
                        Shadow(
                          color: NusantaraColors.inkOutline,
                          offset: Offset(0, 1.5),
                          blurRadius: 1,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              PixelHibiscusBadge(size: hibiscusSize),
            ],
          ),
        ),
        SizedBox(height: (3 * scale).clamp(2.0, 5.0)),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2.5),
          decoration: BoxDecoration(
            color: const Color(0xD91A120E),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: NusantaraColors.goldPrimary,
              width: 1.3,
            ),
          ),
          child: Text(
            'DEPELOPER BY MUH ALWI SYAHRIR',
            style: TextStyle(
              fontFamily: NusantaraTheme.bodyFontFamily,
              fontSize: (10.5 * scale).clamp(9.5, 12.5),
              fontWeight: FontWeight.w800,
              letterSpacing: 0.7,
              color: NusantaraColors.goldBright,
            ),
          ),
        ),
      ],
    );
  }
}
