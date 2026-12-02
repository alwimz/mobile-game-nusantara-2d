import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../domain/models/game_models.dart';
import '../../theme/nusantara_theme.dart';
import 'title_crest_and_hero.dart';

/// Top bar of the Horizontal-Only Home screen matching the reference artwork:
/// Left (Hero portrait + Lv + 5 Hearts + Coin wallet/+), Center (Garuda Title Crest),
/// Right (Pengaturan, Leaderboard, Keluar square wood buttons).
class HomeTopBar extends StatelessWidget {
  final PlayerSummaryDto? summary;
  final double scale;
  final VoidCallback onOpenShop;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenLeaderboard;
  final VoidCallback onExit;

  const HomeTopBar({
    super.key,
    required this.summary,
    required this.scale,
    required this.onOpenShop,
    required this.onOpenSettings,
    required this.onOpenLeaderboard,
    required this.onExit,
  });

  @override
  Widget build(BuildContext context) {
    final s = summary;
    final portraitSize = (46 * scale).clamp(40.0, 56.0);
    final playerLevel = (s?.levelsCompleted ?? 0) + 1;

    final leftHud = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: portraitSize,
          height: portraitSize,
          decoration: BoxDecoration(
            color: NusantaraColors.skyMid,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: NusantaraColors.inkOutline,
              width: 2.5,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x66000000),
                offset: Offset(0, 3),
                blurRadius: 4,
              ),
            ],
          ),
          padding: const EdgeInsets.all(2),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(
                  color: const Color(0xFFFFF8E7),
                  width: 1.5,
                ),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Image.asset(
                s?.activeHeroPortrait ??
                    'assets/images/heroes/hero_toraja_portrait.png',
                fit: BoxFit.cover,
                gaplessPlayback: true,
                filterQuality: FilterQuality.none,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // 5 Hearts Row (wrapped in FittedBox so it never overflows on tight widths)
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(5, (index) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 2),
                      child: Image.asset(
                        'assets/images/props/heart_pixel.png',
                        width: (18 * scale).clamp(15.0, 22.0),
                        height: (18 * scale).clamp(15.0, 22.0),
                        gaplessPlayback: true,
                        filterQuality: FilterQuality.none,
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 4),
              // Lv. badge + Coin wallet + '+' button in 1 clean horizontal row
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: NusantaraColors.inkOutline,
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(
                          color: NusantaraColors.woodHighlight,
                          width: 1.4,
                        ),
                      ),
                      child: Text(
                        'Lv. $playerLevel',
                        style: NusantaraTheme.tabularNumber(
                          size: (11.5 * scale).clamp(10.5, 13.5),
                          color: NusantaraColors.textOnDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.fromLTRB(5, 2, 3, 2),
                      decoration: BoxDecoration(
                        color: const Color(0xCC1E1713),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: NusantaraColors.inkOutline,
                          width: 1.8,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            'assets/images/props/coin_gold.png',
                            width: (17 * scale).clamp(15.0, 20.0),
                            height: (17 * scale).clamp(15.0, 20.0),
                            gaplessPlayback: true,
                            filterQuality: FilterQuality.none,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '${s?.totalCoins ?? 0}',
                            style: NusantaraTheme.tabularNumber(
                              size: (13 * scale).clamp(11.5, 15.0),
                              color: NusantaraColors.textOnDark,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Semantics(
                            button: true,
                            label: 'Tambah koin di Toko Pustaka',
                            child: GestureDetector(
                              onTap: onOpenShop,
                              child: Container(
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      NusantaraColors.goldBright,
                                      NusantaraColors.goldPrimary,
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all(
                                    color: NusantaraColors.inkOutline,
                                    width: 1.5,
                                  ),
                                ),
                                child: const Icon(
                                  LucideIcons.plus,
                                  size: 13,
                                  color: NusantaraColors.inkOutline,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );

    final rightButtons = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.topRight,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _TopUtilityButton(
            icon: LucideIcons.settings,
            label: 'Pengaturan',
            iconColor: const Color(0xFFE5E7EB),
            bgTop: const Color(0xFFA35E31),
            bgBottom: const Color(0xFF6A381A),
            scale: scale,
            onTap: onOpenSettings,
          ),
          SizedBox(width: (8 * scale).clamp(5.0, 12.0)),
          _TopUtilityButton(
            icon: LucideIcons.trophy,
            label: 'Leaderboard',
            iconColor: NusantaraColors.goldBright,
            bgTop: const Color(0xFFA35E31),
            bgBottom: const Color(0xFF6A381A),
            scale: scale,
            onTap: onOpenLeaderboard,
          ),
          SizedBox(width: (8 * scale).clamp(5.0, 12.0)),
          _TopUtilityButton(
            icon: LucideIcons.x,
            label: 'Keluar',
            iconColor: const Color(0xFFEF4444),
            bgTop: const Color(0xFFA35E31),
            bgBottom: const Color(0xFF6A381A),
            scale: scale,
            onTap: onExit,
          ),
        ],
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 540) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 56,
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: leftHud,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 44,
                    child: Align(
                      alignment: Alignment.topRight,
                      child: rightButtons,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              HomeTitleCrest(scale: scale * 0.95),
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 29,
              child: Align(
                alignment: Alignment.topLeft,
                child: leftHud,
              ),
            ),
            Expanded(
              flex: 41,
              child: Center(
                child: HomeTitleCrest(scale: scale),
              ),
            ),
            Expanded(
              flex: 30,
              child: Align(
                alignment: Alignment.topRight,
                child: rightButtons,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TopUtilityButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color iconColor;
  final Color bgTop;
  final Color bgBottom;
  final double scale;
  final VoidCallback onTap;

  const _TopUtilityButton({
    required this.icon,
    required this.label,
    required this.iconColor,
    required this.bgTop,
    required this.bgBottom,
    required this.scale,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final btnSize = (42 * scale).clamp(38.0, 48.0);
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        label: label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(10),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: btnSize,
                    height: btnSize,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [bgTop, bgBottom],
                      ),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: NusantaraColors.inkOutline,
                        width: 2.2,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: NusantaraColors.woodBorderDark,
                          offset: Offset(0, 3),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: Icon(
                      icon,
                      size: (22 * scale).clamp(18.0, 26.0),
                      color: iconColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.visible,
                    style: TextStyle(
                      fontSize: (10 * scale).clamp(9.0, 11.5),
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFFFFF8E7),
                      shadows: const [
                        Shadow(
                          color: NusantaraColors.inkOutline,
                          offset: Offset(0, 1.5),
                          blurRadius: 2,
                        ),
                        Shadow(
                          color: NusantaraColors.inkOutline,
                          offset: Offset(1, 0),
                          blurRadius: 1,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
