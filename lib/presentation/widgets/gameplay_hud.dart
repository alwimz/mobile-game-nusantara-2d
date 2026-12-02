import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/models/game_models.dart';
import '../../game/game_engine.dart';
import '../../theme/nusantara_theme.dart';
import 'hud_controls.dart';
import 'hud_top_zones.dart';

class GameplayHud extends StatelessWidget {
  final GameEngine engine;
  final ControlSize controlSize;
  final VoidCallback onPause;
  final ValueChanged<bool> onLeftChanged;
  final ValueChanged<bool> onRightChanged;
  final ValueChanged<bool> onJumpChanged;
  final VoidCallback onFirePressed;

  const GameplayHud({
    super.key,
    required this.engine,
    required this.controlSize,
    required this.onPause,
    required this.onLeftChanged,
    required this.onRightChanged,
    required this.onJumpChanged,
    required this.onFirePressed,
  });

  @override
  Widget build(BuildContext context) {
    final baseBtnDiameter = switch (controlSize) {
      ControlSize.small => 52.0,
      ControlSize.medium => 62.0,
      ControlSize.large => 72.0,
    };

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 560;
          final btnDiameter = math.min(
            baseBtnDiameter,
            math.max(46.0, (constraints.maxWidth - 48) / 4.4),
          );
          final gap = isNarrow ? 8.0 : 14.0;
          return Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isNarrow ? 8 : 16,
              vertical: isNarrow ? 6 : 10,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildTopHudBar(isNarrow),
                    if (engine.lastRewardTimer > 0 &&
                        engine.lastRewardLabel != null &&
                        engine.lastRewardAsset != null)
                      IgnorePointer(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: _MysteryRewardBanner(
                            asset: engine.lastRewardAsset!,
                            label: engine.lastRewardLabel!,
                          ),
                        ),
                      ),
                    if (engine.boss != null &&
                        engine.boss!.active &&
                        engine.boss!.alive)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: BossHpBar(boss: engine.boss!),
                      ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TouchCircleButton(
                          diameter: btnDiameter,
                          onHoldChanged: onLeftChanged,
                          child: const Icon(
                            Icons.arrow_back_rounded,
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                        SizedBox(width: gap),
                        TouchCircleButton(
                          diameter: btnDiameter,
                          onHoldChanged: onRightChanged,
                          child: const Icon(
                            Icons.arrow_forward_rounded,
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: TouchCircleButton(
                            diameter: btnDiameter * 0.92,
                            onTapOnly: onFirePressed,
                            glowColor: engine.fireCooldown <= 0
                                ? NusantaraColors.goldPrimary
                                : null,
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Image.asset(
                                'assets/images/props/fire_orb.png',
                                filterQuality: FilterQuality.none,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: gap),
                        TouchCircleButton(
                          diameter: btnDiameter,
                          onHoldChanged: onJumpChanged,
                          child: const Icon(
                            Icons.arrow_upward_rounded,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTopHudBar(bool isNarrow) {
    final leftZone = HudLeftStatusZone(engine: engine, compact: isNarrow);
    final centerPlaque = HudCenterLevelPlaque(
      levelId: engine.level.id,
      title: engine.level.title,
      difficulty: engine.level.difficulty,
      hasBoss: engine.level.boss != null,
      compact: isNarrow,
    );
    final rightZone = HudRightScoreZone(
      score: engine.score,
      timeRemaining: engine.timeRemaining.ceil(),
      onPause: onPause,
      compact: isNarrow,
    );

    if (isNarrow) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Flexible(child: leftZone),
              const SizedBox(width: 6),
              Flexible(child: rightZone),
            ],
          ),
          const SizedBox(height: 6),
          centerPlaque,
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Flexible(flex: 4, child: leftZone),
        const SizedBox(width: 8),
        Flexible(flex: 4, child: centerPlaque),
        const SizedBox(width: 8),
        Flexible(flex: 4, child: rightZone),
      ],
    );
  }
}

class _MysteryRewardBanner extends StatelessWidget {
  final String asset;
  final String label;

  const _MysteryRewardBanner({
    required this.asset,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: NusantaraColors.obsidianPanel.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: NusantaraColors.goldBright,
          width: 1.8,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x88000000),
            offset: Offset(0, 3),
            blurRadius: 6,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            asset,
            width: 18,
            height: 18,
            filterQuality: FilterQuality.none,
          ),
          const SizedBox(width: 7),
          Text(
            'Blok ?: $label',
            style: const TextStyle(
              color: NusantaraColors.goldBright,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
