import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../domain/models/game_models.dart';
import '../../theme/nusantara_theme.dart';
import 'game_ui_widgets.dart';

/// Returns normalized (x, y) anchor position on `world_map_nusantara.png` (1376x768)
/// centered cleanly on each island landmass without obscuring adjacent islands.
Offset pinPositionForWorld(WorldDto world) {
  final code = world.code.toLowerCase();
  final key = '$code ${world.islandName}'.toLowerCase();
  if (code == 'sumatra' || key.contains('sumatra')) {
    return const Offset(0.185, 0.445);
  }
  if (code == 'jawa' || key.contains('jawa')) {
    return const Offset(0.320, 0.725);
  }
  if (code == 'toraja' ||
      code == 'sulawesi' ||
      key.contains('toraja') ||
      key.contains('sulawesi')) {
    return const Offset(0.625, 0.505);
  }
  if (code == 'bali' || key.contains('bali')) {
    return const Offset(0.545, 0.775);
  }
  if (code == 'borneo' ||
      code == 'kalimantan' ||
      key.contains('borneo') ||
      key.contains('kalimantan')) {
    return const Offset(0.440, 0.345);
  }
  return const Offset(0.865, 0.555);
}

String shortLabelForWorld(WorldDto world) {
  final code = world.code.toLowerCase();
  final key = '$code ${world.islandName}'.toLowerCase();
  if (code == 'sumatra' || key.contains('sumatra')) return 'Sumatra';
  if (code == 'jawa' || key.contains('jawa')) return 'Jawa';
  if (code == 'toraja' ||
      code == 'sulawesi' ||
      key.contains('toraja') ||
      key.contains('sulawesi')) {
    return 'Toraja';
  }
  if (code == 'borneo' ||
      code == 'kalimantan' ||
      key.contains('borneo') ||
      key.contains('kalimantan')) {
    return 'Borneo';
  }
  if (code == 'papua' || key.contains('papua')) return 'Papua';
  if (code == 'bali' || key.contains('bali')) return 'Bali';
  return world.islandName;
}

({String heroName, String portraitAsset}) heroMetaForWorld(WorldDto world) {
  final code = world.code.toLowerCase();
  final key = '$code ${world.islandName}'.toLowerCase();
  if (code == 'sumatra' || key.contains('sumatra')) {
    return (
      heroName: 'Sutan Muda',
      portraitAsset: 'assets/images/heroes/hero_sumatra_portrait.png',
    );
  }
  if (code == 'jawa' || key.contains('jawa')) {
    return (
      heroName: 'Satria Bagus',
      portraitAsset: 'assets/images/heroes/hero_jawa_portrait.png',
    );
  }
  if (code == 'toraja' ||
      code == 'sulawesi' ||
      key.contains('toraja') ||
      key.contains('sulawesi')) {
    return (
      heroName: 'Lando Toraja',
      portraitAsset: 'assets/images/heroes/hero_toraja_portrait.png',
    );
  }
  if (code == 'bali' || key.contains('bali')) {
    return (
      heroName: 'Made Agung',
      portraitAsset: 'assets/images/heroes/hero_bali_portrait.png',
    );
  }
  if (code == 'borneo' ||
      code == 'kalimantan' ||
      key.contains('borneo') ||
      key.contains('kalimantan')) {
    return (
      heroName: 'Rangga Dayak',
      portraitAsset: 'assets/images/heroes/hero_dayak_portrait.png',
    );
  }
  return (
    heroName: 'Wira Papua',
    portraitAsset: 'assets/images/heroes/hero_papua_portrait.png',
  );
}

class WorldMapIslandPin extends StatelessWidget {
  final String label;
  final int earnedStars;
  final bool active;
  final bool compact;
  final VoidCallback onTap;

  const WorldMapIslandPin({
    super.key,
    required this.label,
    required this.earnedStars,
    required this.active,
    required this.compact,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Pilih Pulau $label',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 4.5 : 6.5,
              vertical: compact ? 2.0 : 2.8,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: active
                    ? const [
                        NusantaraColors.goldBright,
                        NusantaraColors.goldPrimary,
                      ]
                    : const [
                        NusantaraColors.woodHighlight,
                        NusantaraColors.woodBase,
                        NusantaraColors.woodBorderDark,
                      ],
              ),
              borderRadius: BorderRadius.circular(7),
              border: Border.all(
                color: active
                    ? const Color(0xFFFFF8E7)
                    : NusantaraColors.inkOutline,
                width: active ? 1.8 : 1.5,
              ),
              boxShadow: [
                if (active)
                  const BoxShadow(
                    color: Color(0xCCFFD54F),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                BoxShadow(
                  color: active
                      ? NusantaraColors.goldDarkLip
                      : NusantaraColors.inkOutline,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: compact ? 5.5 : 6.5,
                  height: compact ? 5.5 : 6.5,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: active
                        ? NusantaraColors.ribbonRed
                        : NusantaraColors.goldBright,
                    border: Border.all(
                      color: NusantaraColors.inkOutline,
                      width: 1,
                    ),
                  ),
                ),
                const SizedBox(width: 3),
                Text(
                  label,
                  style: TextStyle(
                    color: active
                        ? NusantaraColors.inkOutline
                        : NusantaraColors.textOnDark,
                    fontSize: compact ? 8.2 : 9.2,
                    fontWeight: FontWeight.w800,
                    height: 1.05,
                  ),
                ),
                const SizedBox(width: 3),
                Text(
                  '★$earnedStars',
                  style: NusantaraTheme.tabularNumber(
                    size: compact ? 7.6 : 8.4,
                    color: active
                        ? NusantaraColors.inkOutline
                        : NusantaraColors.goldBright,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class WorldMapFooterCard extends StatelessWidget {
  final WorldWithLevelsDto activeItem;
  final bool tallPanel;

  const WorldMapFooterCard({
    super.key,
    required this.activeItem,
    required this.tallPanel,
  });

  @override
  Widget build(BuildContext context) {
    final heroMeta = heroMetaForWorld(activeItem.world);
    final unlockedCount =
        activeItem.levels.where((lvl) => lvl.isUnlocked).length;

    if (tallPanel) {
      return WoodPlaquePanel(
        frameThickness: 3.0,
        borderRadius: 12,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        innerGradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            NusantaraColors.parchmentLight,
            NusantaraColors.parchmentEdge,
          ],
        ),
        child: Row(
          children: [
            NusantaraArtworkFrame(
              width: 40,
              height: 40,
              borderRadius: 9,
              child: Image.asset(
                heroMeta.portraitAsset,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.none,
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Ksatria Ikonik: ${heroMeta.heroName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: NusantaraColors.textOnParchment,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    '${activeItem.world.tribeName} • $unlockedCount/${activeItem.levels.length} Stage Terbuka',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: NusantaraColors.textMutedOnParchment,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: NusantaraColors.woodBorderDark,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: NusantaraColors.inkOutline,
                  width: 1.4,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    LucideIcons.compass,
                    size: 13,
                    color: NusantaraColors.goldBright,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${activeItem.world.sortOrder}/6',
                    style: NusantaraTheme.tabularNumber(
                      size: 11,
                      color: NusantaraColors.goldBright,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return WoodPlaquePanel(
      frameThickness: 2.8,
      borderRadius: 11,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          NusantaraArtworkFrame(
            width: 22,
            height: 22,
            borderRadius: 6,
            child: Image.asset(
              heroMeta.portraitAsset,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.none,
            ),
          ),
          const SizedBox(width: 6),
          const Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                '6 Pulau • Ketuk pin untuk pilih stage',
                maxLines: 1,
                style: TextStyle(
                  color: NusantaraColors.textOnDark,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: NusantaraColors.woodBorderDark,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: NusantaraColors.inkOutline,
                width: 1.1,
              ),
            ),
            child: Text(
              heroMeta.heroName,
              maxLines: 1,
              style: const TextStyle(
                color: NusantaraColors.goldBright,
                fontSize: 9.2,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Subtle 16-bit ocean pixel ripples filling outer map margins seamlessly.
class NusantaraOceanRipplePainter extends CustomPainter {
  const NusantaraOceanRipplePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rippleLight = Paint()
      ..color = const Color(0x337DD3FC)
      ..style = PaintingStyle.fill;
    final rippleSoft = Paint()
      ..color = const Color(0x22045C78)
      ..style = PaintingStyle.fill;

    const stepX = 56.0;
    const stepY = 28.0;
    int row = 0;
    for (double y = 10; y < size.height; y += stepY) {
      final offsetX = (row.isOdd ? 26.0 : 8.0);
      for (double x = offsetX; x < size.width - 18; x += stepX) {
        canvas.drawRect(Rect.fromLTWH(x, y, 14, 2.5), rippleLight);
        canvas.drawRect(Rect.fromLTWH(x + 4, y + 3, 8, 2), rippleSoft);
      }
      row++;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
