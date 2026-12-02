import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../domain/models/game_models.dart';
import '../../services/audio_service.dart';
import '../../theme/nusantara_theme.dart';
import 'difficulty_badge.dart';
import 'game_ui_widgets.dart';

void showStagePreviewSheet({
  required BuildContext context,
  required LevelSummaryDto lvl,
  required WorldDto world,
  required AudioService audio,
  required VoidCallback onStart,
}) {
  audio.playSfx('sfx_click.wav', triggerHaptic: true);
  final diffMeta = DifficultyMeta.resolve(
    lvl.difficulty,
    isBoss: lvl.bossId != null,
  );
  final hasDedicatedBg = lvl.backgroundAsset.isNotEmpty;
  final previewBg = hasDedicatedBg ? lvl.backgroundAsset : world.cardAsset;
  final bannerCacheWidth = hasDedicatedBg ? 960 : 900;
  final usesDedicatedSubBiome = !previewBg.contains('bg_world_');
  precacheImage(
    ResizeImage(AssetImage(previewBg), width: bannerCacheWidth),
    context,
  ).catchError((Object e) {
    debugPrint('StagePreview precache skipped: $e');
  });
  final biomeTint = usesDedicatedSubBiome
      ? null
      : switch (lvl.biomeLabel) {
          'Kawah Malam' => const Color(0xFF4F5D99),
          'Ngarai Badai' => const Color(0xFF6B84A3),
          'Kawah Lahar' || 'Lereng Vulkanik' => const Color(0xFFDF8768),
          'Tebing Senja' => const Color(0xFFF3B28E),
          'Puncak Gletser' => const Color(0xFFCDEEFF),
          _ => null,
        };

  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (ctx) {
      return SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(14),
            child: NusantaraModalPanel(
              maxWidth: 560,
              headerTitle: 'Level ${lvl.id}: ${lvl.title}',
              headerSubtitle: '${world.islandName} • ${lvl.tribeLabel}',
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  NusantaraArtworkFrame(
                    height: 76,
                    width: double.infinity,
                    borderRadius: 12,
                    backgroundColor: NusantaraColors.obsidianPanel,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          previewBg,
                          fit: BoxFit.cover,
                          cacheWidth: bannerCacheWidth,
                          filterQuality: FilterQuality.low,
                          color: biomeTint,
                          colorBlendMode:
                              biomeTint != null ? BlendMode.modulate : null,
                        ),
                        Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color(0x331F140E),
                                Color(0xDD1F140E),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 10,
                          bottom: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: NusantaraColors.obsidianPanel
                                  .withValues(alpha: 0.88),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: NusantaraColors.woodInnerBevel,
                              ),
                            ),
                            child: Text(
                              lvl.biomeLabel,
                              style: const TextStyle(
                                color: NusantaraColors.textOnDark,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 10,
                          bottom: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: NusantaraColors.obsidianPanel
                                  .withValues(alpha: 0.92),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: diffMeta.color),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                DifficultySvgBadge(
                                  meta: diffMeta,
                                  size: 14,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  diffMeta.label,
                                  style: TextStyle(
                                    color: diffMeta.color,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(3, (i) {
                      return Icon(
                        Icons.star_rounded,
                        size: 26,
                        color: i < lvl.starsEarned
                            ? NusantaraColors.goldBright
                            : const Color(0xFF4A3525),
                      );
                    }),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    alignment: WrapAlignment.center,
                    children: [
                      StageInfoBadge(
                        icon: LucideIcons.clock,
                        text: '${lvl.timeLimitSec} dtk',
                      ),
                      StageInfoBadge(
                        icon: LucideIcons.coins,
                        text: '${lvl.maxCoins} Koin',
                      ),
                      if (lvl.bossName != null)
                        StageInfoBadge(
                          icon: LucideIcons.crown,
                          text: 'Boss: ${lvl.bossName}',
                        ),
                      for (final tag in lvl.mechanicTags)
                        StageInfoBadge(
                          icon: DifficultyMeta.iconForMechanic(tag),
                          text: tag,
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TactileWoodButton(
                    label: lvl.isUnlocked
                        ? 'Mulai Petualangan'
                        : 'Selesaikan Level Sebelumnya',
                    icon: lvl.isUnlocked ? LucideIcons.play : LucideIcons.lock,
                    tone: lvl.isUnlocked
                        ? TactileButtonTone.emerald
                        : TactileButtonTone.wood,
                    audio: audio,
                    expanded: true,
                    onPressed: lvl.isUnlocked
                        ? () {
                            Navigator.of(ctx).pop();
                            onStart();
                          }
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

class StageInfoBadge extends StatelessWidget {
  final IconData icon;
  final String text;
  const StageInfoBadge({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: NusantaraColors.obsidianPanel,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: NusantaraColors.woodBorderDark),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: NusantaraColors.goldBright),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              color: NusantaraColors.textOnDark,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
