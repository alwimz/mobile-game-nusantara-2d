import 'package:flutter/material.dart';

import '../../domain/models/game_models.dart';
import '../../theme/nusantara_theme.dart';
import 'game_ui_widgets.dart';

class RunHistoryResponsiveList extends StatelessWidget {
  final List<RunHistoryEntryDto> items;
  const RunHistoryResponsiveList({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth >= 720) {
          return WoodPlaquePanel(
            overrideBg: NusantaraColors.obsidianSurface,
            padding: const EdgeInsets.all(12),
            child: Table(
              columnWidths: const {
                0: FlexColumnWidth(2.2),
                1: FlexColumnWidth(1.8),
                2: FlexColumnWidth(1.1),
                3: FlexColumnWidth(1.0),
                4: FlexColumnWidth(0.9),
                5: FlexColumnWidth(1.1),
              },
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              children: [
                const TableRow(
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: NusantaraColors.woodBorderDark,
                        width: 1.5,
                      ),
                    ),
                  ),
                  children: [
                    _Th('Stage'),
                    _Th('Ksatria'),
                    _Th('Skor'),
                    _Th('Bintang'),
                    _Th('Koin'),
                    _Th('Status'),
                  ],
                ),
                ...items.map((r) => TableRow(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Text(
                            '${r.levelId} ${r.levelTitle}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            NusantaraArtworkFrame(
                              width: 28,
                              height: 28,
                              borderRadius: 7,
                              backgroundColor: NusantaraColors.skyDeep,
                              child: Image.asset(
                                r.heroPortraitAsset,
                                fit: BoxFit.cover,
                                filterQuality: FilterQuality.none,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                r.heroName,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12.5),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '${r.score}',
                          style: NusantaraTheme.tabularNumber(
                            size: 13.5,
                            color: NusantaraColors.goldBright,
                          ),
                        ),
                        Text(
                          '${r.starsEarned}/3',
                          style: NusantaraTheme.tabularNumber(size: 13),
                        ),
                        Text(
                          '+${r.coinsCollected}',
                          style: NusantaraTheme.tabularNumber(size: 13),
                        ),
                        _OutcomeBadge(outcome: r.outcome),
                      ],
                    )),
              ],
            ),
          );
        }

        return Column(
          children: items.map((r) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: WoodPlaquePanel(
                overrideBg: NusantaraColors.obsidianSurface,
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    NusantaraArtworkFrame(
                      width: 48,
                      height: 48,
                      borderRadius: 10,
                      backgroundColor: NusantaraColors.skyDeep,
                      child: Image.asset(
                        r.heroPortraitAsset,
                        fit: BoxFit.cover,
                        filterQuality: FilterQuality.none,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Level ${r.levelId}: ${r.levelTitle}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: NusantaraColors.textOnDark,
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${r.heroName} • +${r.coinsCollected} Koin • ${r.starsEarned}/3 Bintang',
                            style: const TextStyle(
                              color: NusantaraColors.textSubtleOnDark,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${r.score}',
                          style: NusantaraTheme.tabularNumber(
                            size: 15,
                            color: NusantaraColors.goldBright,
                          ),
                        ),
                        const SizedBox(height: 4),
                        _OutcomeBadge(outcome: r.outcome),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _Th extends StatelessWidget {
  final String text;
  const _Th(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          color: NusantaraColors.goldBright,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _OutcomeBadge extends StatelessWidget {
  final RunOutcome outcome;
  const _OutcomeBadge({required this.outcome});

  @override
  Widget build(BuildContext context) {
    final win = outcome == RunOutcome.victory;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color:
            win ? NusantaraColors.emeraldGrass : NusantaraColors.crimsonToraja,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: NusantaraColors.inkOutline,
          width: 1.4,
        ),
      ),
      child: Text(
        win ? 'Menang' : 'Gugur',
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
