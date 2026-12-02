import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../domain/models/game_models.dart';
import '../../services/audio_service.dart';
import '../../theme/nusantara_theme.dart';
import 'game_ui_widgets.dart';
import 'level_node_tile.dart';

class WorldShowcaseAndLevelsPanel extends StatelessWidget {
  final WorldWithLevelsDto item;
  final AudioService audio;
  final void Function(LevelSummaryDto lvl, WorldDto world) onSelectLevel;

  const WorldShowcaseAndLevelsPanel({
    super.key,
    required this.item,
    required this.audio,
    required this.onSelectLevel,
  });

  @override
  Widget build(BuildContext context) {
    final w = item.world;
    final nextPlayable = item.levels.lastWhere(
      (l) => l.isUnlocked,
      orElse: () => item.levels.first,
    );

    return WoodPlaquePanel(
      padding: const EdgeInsets.all(6),
      frameThickness: 4.5,
      borderRadius: 16,
      overrideBg: NusantaraColors.obsidianSurface,
      child: LayoutBuilder(
        builder: (context, panelConstraints) {
          final compactPanel = panelConstraints.maxHeight < 290;
          final showcaseHeight = compactPanel ? 74.0 : 102.0;
          final thumbWidth = compactPanel ? 114.0 : 162.0;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: showcaseHeight,
                child: WoodPlaquePanel(
                  borderRadius: 13,
                  frameThickness: 3.0,
                  padding: EdgeInsets.all(compactPanel ? 4.5 : 6),
                  innerGradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF8B4D27),
                      NusantaraColors.woodBase,
                      Color(0xFF5D3117),
                    ],
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        width: thumbWidth,
                        child: NusantaraArtworkFrame(
                          borderRadius: 9,
                          backgroundColor: NusantaraColors.woodBorderDark,
                          innerBorderColor: NusantaraColors.woodInnerBevel,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.asset(
                                w.cardAsset,
                                fit: BoxFit.cover,
                                cacheWidth: 900,
                                filterQuality: FilterQuality.none,
                              ),
                              Positioned(
                                left: 4,
                                top: 4,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                    vertical: 1.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: NusantaraColors.ribbonRed,
                                    borderRadius: BorderRadius.circular(5),
                                    border: Border.all(
                                      color: NusantaraColors.inkOutline,
                                      width: 1.2,
                                    ),
                                  ),
                                  child: Text(
                                    '#${w.sortOrder}',
                                    style: NusantaraTheme.tabularNumber(
                                      size: compactPanel ? 8.5 : 9.5,
                                      color: NusantaraColors.textOnDark,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(width: compactPanel ? 7 : 10),
                      Expanded(
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: compactPanel ? 7 : 10,
                            vertical: compactPanel ? 3.5 : 5,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(9),
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                NusantaraColors.parchmentLight,
                                NusantaraColors.parchmentEdge,
                              ],
                            ),
                            border: Border.all(
                              color: NusantaraColors.inkOutline,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        w.name,
                                        maxLines: 1,
                                        style: TextStyle(
                                          fontFamily:
                                              NusantaraTheme.displayFontFamily,
                                          fontSize: compactPanel ? 13.5 : 16.5,
                                          fontWeight: FontWeight.w700,
                                          color: NusantaraColors.ribbonRedDark,
                                          height: 1.08,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 1),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        '${w.islandName} • ${w.tribeName}',
                                        maxLines: 1,
                                        style: TextStyle(
                                          color: NusantaraColors.textOnParchment,
                                          fontSize: compactPanel ? 9.2 : 10.8,
                                          fontWeight: FontWeight.w800,
                                          height: 1.1,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.star_rounded,
                                          size: 13,
                                          color: Color(0xFFD97706),
                                        ),
                                        const SizedBox(width: 3),
                                        Flexible(
                                          child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            alignment: Alignment.centerLeft,
                                            child: Text(
                                              '${item.earnedStars}/${item.maxStars} Bintang • ${item.levels.length} Stage',
                                              maxLines: 1,
                                              style: NusantaraTheme.tabularNumber(
                                                size: compactPanel ? 9.2 : 10.8,
                                                color: NusantaraColors
                                                    .textMutedOnParchment,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 6),
                              TactileWoodButton(
                                label: 'Main ${nextPlayable.id}',
                                icon: LucideIcons.play,
                                tone: TactileButtonTone.emerald,
                                audio: audio,
                                minHeight: compactPanel ? 34 : 40,
                                onPressed: () =>
                                    onSelectLevel(nextPlayable, w),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: compactPanel ? 5 : 9),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, c) {
                    // On tall tablet/desktop panels (>=420px tall & >=420px wide), use 2 wide
                    // columns x 5 rows with full biome & score details so the panel is balanced.
                    // On 844x390 landscape, use 5x2 compact tiles; on 390x844 portrait, use 3x4.
                    final useWideDesktopGrid = c.maxHeight >= 420 &&
                        c.maxWidth >= 420 &&
                        item.levels.length > 5;
                    final cols = item.levels.length <= 3
                        ? item.levels.length
                        : (useWideDesktopGrid
                            ? 2
                            : (c.maxWidth >= 365
                                ? 5
                                : (c.maxWidth >= 260 ? 3 : 2)));
                    final rows = (item.levels.length / cols).ceil();
                    final mainSpacing = compactPanel
                        ? 4.0
                        : (useWideDesktopGrid ? 8.0 : 6.0);
                    final fitAllHeight =
                        (c.maxHeight - mainSpacing * (rows - 1)) / rows;
                    final double idealExtent;
                    if (useWideDesktopGrid) {
                      idealExtent = fitAllHeight.clamp(70.0, 108.0);
                    } else if (cols >= 5 && rows == 2) {
                      idealExtent =
                          ((c.maxHeight - mainSpacing) / 2).clamp(62.0, 112.0);
                    } else if (fitAllHeight >= 66.0) {
                      idealExtent = fitAllHeight.clamp(66.0, 92.0);
                    } else {
                      idealExtent =
                          ((c.maxHeight - mainSpacing) / 2).clamp(64.0, 86.0);
                    }
                    return GridView.builder(
                      padding: EdgeInsets.zero,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: cols,
                        crossAxisSpacing: useWideDesktopGrid
                            ? 8
                            : (cols >= 5 && compactPanel ? 4 : 6),
                        mainAxisSpacing: mainSpacing,
                        mainAxisExtent: idealExtent,
                      ),
                      itemCount: item.levels.length,
                      itemBuilder: (context, idx) {
                        final lvl = item.levels[idx];
                        return LevelNodeTile(
                          level: lvl,
                          compactGrid: cols >= 3,
                          onTap: () => onSelectLevel(lvl, w),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
