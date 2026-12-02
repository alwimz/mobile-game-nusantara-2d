import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../game/game_engine.dart';
import '../../theme/nusantara_theme.dart';
import 'difficulty_badge.dart';
import 'game_ui_widgets.dart';

class HudLeftStatusZone extends StatelessWidget {
  final GameEngine engine;
  final bool compact;
  const HudLeftStatusZone({
    super.key,
    required this.engine,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    final portraitSize = compact ? 40.0 : 52.0;
    final heartSize = compact ? 13.5 : 18.0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: portraitSize,
          height: portraitSize,
          decoration: BoxDecoration(
            color: NusantaraColors.skyDeep,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 2.2),
            boxShadow: const [
              BoxShadow(
                color: NusantaraColors.inkOutline,
                blurRadius: 0,
                spreadRadius: 1.2,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(
              engine.hero.portraitAsset,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.none,
            ),
          ),
        ),
        SizedBox(width: compact ? 6 : 8),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(engine.maxHp, (i) {
                    final full = i < engine.hp;
                    return Padding(
                      padding: EdgeInsets.only(right: compact ? 1.5 : 2),
                      child: Opacity(
                        opacity: full ? 1.0 : 0.3,
                        child: Image.asset(
                          'assets/images/props/heart_pixel.png',
                          width: heartSize,
                          height: heartSize,
                          filterQuality: FilterQuality.none,
                        ),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'x ${engine.lives}',
                      style: NusantaraTheme.tabularNumber(
                        size: compact ? 11.5 : 14,
                        color: Colors.white,
                        withShadow: true,
                      ),
                    ),
                    SizedBox(width: compact ? 7 : 10),
                    Image.asset(
                      'assets/images/props/coin_gold.png',
                      width: compact ? 15 : 18,
                      height: compact ? 15 : 18,
                      filterQuality: FilterQuality.none,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'x ${engine.coinsCollected}',
                      style: NusantaraTheme.tabularNumber(
                        size: compact ? 11.5 : 14,
                        color: NusantaraColors.goldBright,
                        withShadow: true,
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
  }
}

class HudCenterLevelPlaque extends StatelessWidget {
  final String levelId;
  final String title;
  final String difficulty;
  final bool hasBoss;
  final bool compact;
  const HudCenterLevelPlaque({
    super.key,
    required this.levelId,
    required this.title,
    required this.difficulty,
    required this.hasBoss,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    final diffMeta = DifficultyMeta.resolve(difficulty, isBoss: hasBoss);
    return WoodPlaquePanel(
      showTorajaTrim: !compact,
      frameThickness: 3.0,
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 14,
        vertical: compact ? 3 : 5,
      ),
      borderRadius: 12,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Level $levelId',
                  maxLines: 1,
                  style: TextStyle(
                    color: NusantaraColors.textOnDark,
                    fontSize: compact ? 11 : 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 6),
                DifficultySvgBadge(meta: diffMeta, size: compact ? 12 : 13.5),
              ],
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              title,
              maxLines: 1,
              style: NusantaraTheme.displayTitle(
                size: compact ? 14 : 17,
                color: NusantaraColors.goldBright,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class HudRightScoreZone extends StatelessWidget {
  final int score;
  final int timeRemaining;
  final VoidCallback onPause;
  final bool compact;
  const HudRightScoreZone({
    super.key,
    required this.score,
    required this.timeRemaining,
    required this.onPause,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    final scoreStr = score.toString().padLeft(6, '0');
    final pauseSize = compact ? 44.0 : 48.0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: WoodPlaquePanel(
              frameThickness: 3.0,
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 8 : 10,
                vertical: compact ? 3 : 5,
              ),
              borderRadius: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const MerahPutihFlagBadge(width: 16, height: 11),
                      const SizedBox(width: 6),
                      Text(
                        'Skor : $scoreStr',
                        style: NusantaraTheme.tabularNumber(
                          size: compact ? 11 : 13,
                          color: NusantaraColors.textOnDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        LucideIcons.clock,
                        size: 13,
                        color: NusantaraColors.goldBright,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Waktu : $timeRemaining',
                        style: NusantaraTheme.tabularNumber(
                          size: compact ? 11 : 13,
                          color: timeRemaining <= 30
                              ? const Color(0xFFFCA5A5)
                              : NusantaraColors.textOnDark,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(width: compact ? 6 : 8),
        GestureDetector(
          onTap: onPause,
          child: Container(
            width: pauseSize,
            height: pauseSize,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [NusantaraColors.goldBright, NusantaraColors.goldPrimary],
              ),
              border: Border.all(color: NusantaraColors.inkOutline, width: 2.2),
              boxShadow: const [
                BoxShadow(
                  color: NusantaraColors.goldDarkLip,
                  offset: Offset(0, 3.5),
                ),
                BoxShadow(
                  color: Color(0x66000000),
                  offset: Offset(0, 5),
                  blurRadius: 6,
                ),
              ],
            ),
            padding: const EdgeInsets.all(2.2),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: const Color(0x88FFF8E7),
                  width: 1.2,
                ),
              ),
              child: Icon(
                Icons.pause_rounded,
                color: NusantaraColors.inkOutline,
                size: compact ? 22 : 26,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
