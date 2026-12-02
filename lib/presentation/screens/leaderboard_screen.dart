import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../data/repositories/game_repositories.dart';
import '../../domain/models/game_models.dart';
import '../../services/audio_service.dart';
import '../../theme/nusantara_theme.dart';
import '../widgets/game_ui_widgets.dart';
import '../widgets/leaderboard_widgets.dart';
import '../widgets/screen_shell.dart';

class LeaderboardScreen extends StatefulWidget {
  final LeaderboardRepository leaderboardRepo;
  final AudioService audio;

  const LeaderboardScreen({
    super.key,
    required this.leaderboardRepo,
    required this.audio,
  });

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  int? _worldFilter;
  RunSort _sort = RunSort.highestScore;
  int _page = 1;
  bool _loading = true;
  String? _error;
  PlayerSummaryDto? _summary;
  PaginatedRunsDto? _runs;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final sum = await widget.leaderboardRepo.getPlayerSummary();
      final runs = await widget.leaderboardRepo.getRunHistory(
        worldId: _worldFilter,
        sort: _sort,
        page: _page,
        pageSize: 10,
      );
      if (!mounted) return;
      setState(() {
        _summary = sum;
        _runs = runs;
        _loading = false;
      });
    } catch (e) {
      debugPrint('LeaderboardScreen load error: $e');
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Gagal memuat riwayat skor lokal.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return NusantaraScreenShell(
      title: 'Papan Skor & Riwayat',
      subtitle: 'Catatan petualangan dan rekor terbaikmu di memori HP',
      coins: _summary?.totalCoins,
      audio: widget.audio,
      child: _loading
          ? ListView(
              padding: const EdgeInsets.all(16),
              children: const [
                NusantaraShimmerBox(height: 96),
                SizedBox(height: 12),
                NusantaraShimmerBox(height: 160),
              ],
            )
          : _error != null
              ? NusantaraErrorState(
                  message: _error!,
                  audio: widget.audio,
                  onRetry: _load,
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    _buildSummaryMetrics(),
                    const SizedBox(height: 12),
                    _buildFilterToolbar(),
                    const SizedBox(height: 12),
                    if (_runs == null || _runs!.items.isEmpty)
                      NusantaraEmptyState(
                        title: 'Belum Ada Riwayat Petualangan',
                        subtitle: _worldFilter != null
                            ? 'Belum ada riwayat pada pulau ini. Coba reset filter atau mainkan stage sekarang!'
                            : 'Mainkan Stage 1-1 Sumatra atau 3-1 Toraja Land untuk mencatat rekor pertamamu!',
                        ctaLabel: _worldFilter != null
                            ? 'Reset Filter'
                            : 'Kembali ke Beranda',
                        audio: widget.audio,
                        onAction: () {
                          if (_worldFilter != null) {
                            setState(() {
                              _worldFilter = null;
                              _page = 1;
                            });
                            _load();
                          } else {
                            Navigator.of(context).pop();
                          }
                        },
                      )
                    else ...[
                      RunHistoryResponsiveList(items: _runs!.items),
                      const SizedBox(height: 14),
                      _buildPaginationBar(_runs!),
                    ],
                  ],
                ),
    );
  }

  Widget _buildSummaryMetrics() {
    final s = _summary;
    final cards = [
      ('Total Skor', '${s?.totalScore ?? 0}', LucideIcons.trophy),
      ('Total Koin', '${s?.totalCoins ?? 0}', LucideIcons.coins),
      (
        'Bintang',
        '${s?.totalStars ?? 0}/${s?.maxStars ?? 180}',
        LucideIcons.star,
      ),
      (
        'Stage Selesai',
        '${s?.levelsCompleted ?? 0}/${s?.totalLevels ?? 60}',
        LucideIcons.flag,
      ),
    ];

    return LayoutBuilder(
      builder: (context, c) {
        final cols = c.maxWidth >= 720 ? 4 : 2;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            mainAxisExtent: 82,
          ),
          itemCount: cards.length,
          itemBuilder: (context, i) {
            final item = cards[i];
            return WoodPlaquePanel(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  NusantaraArtworkFrame(
                    width: 40,
                    height: 40,
                    borderRadius: 10,
                    backgroundColor: NusantaraColors.obsidianPanel,
                    child: Icon(
                      item.$3,
                      color: NusantaraColors.goldBright,
                      size: 19,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          item.$1,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: NusantaraColors.textSubtleOnDark,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          item.$2,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: NusantaraTheme.tabularNumber(
                            size: 16.5,
                            color: NusantaraColors.goldBright,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFilterToolbar() {
    return WoodPlaquePanel(
      overrideBg: NusantaraColors.obsidianSurface,
      padding: const EdgeInsets.all(12),
      child: LayoutBuilder(
        builder: (context, c) {
          final isWide = c.maxWidth >= 600;
          final worldDrop = LabeledWoodDropdown<int?>(
            label: 'Filter Pulau',
            value: _worldFilter,
            items: const [
              DropdownMenuItem(value: null, child: Text('Semua Pulau')),
              DropdownMenuItem(value: 1, child: Text('Pulau Sumatra')),
              DropdownMenuItem(value: 2, child: Text('Pulau Jawa')),
              DropdownMenuItem(value: 3, child: Text('Toraja / Sulawesi')),
              DropdownMenuItem(value: 4, child: Text('Pulau Bali')),
              DropdownMenuItem(value: 5, child: Text('Pulau Borneo')),
              DropdownMenuItem(value: 6, child: Text('Pulau Papua')),
            ],
            onChanged: (v) {
              setState(() {
                _worldFilter = v;
                _page = 1;
              });
              _load();
            },
          );

          final sortDrop = LabeledWoodDropdown<RunSort>(
            label: 'Urutkan',
            value: _sort,
            items: const [
              DropdownMenuItem(
                value: RunSort.highestScore,
                child: Text('Skor Tertinggi'),
              ),
              DropdownMenuItem(
                value: RunSort.fastestTime,
                child: Text('Sisa Waktu Tercepat'),
              ),
              DropdownMenuItem(
                value: RunSort.newest,
                child: Text('Terbaru'),
              ),
            ],
            onChanged: (v) {
              if (v == null) return;
              setState(() {
                _sort = v;
                _page = 1;
              });
              _load();
            },
          );

          if (isWide) {
            return Row(
              children: [
                Expanded(child: worldDrop),
                const SizedBox(width: 12),
                Expanded(child: sortDrop),
              ],
            );
          }
          return Column(
            children: [
              worldDrop,
              const SizedBox(height: 10),
              sortDrop,
            ],
          );
        },
      ),
    );
  }

  Widget _buildPaginationBar(PaginatedRunsDto runs) {
    final prevButton = TactileWoodButton(
      label: 'Sebelumnya',
      icon: LucideIcons.chevronLeft,
      tone: TactileButtonTone.wood,
      audio: widget.audio,
      expanded: true,
      onPressed: _page > 1
          ? () {
              setState(() => _page -= 1);
              _load();
            }
          : null,
    );

    final nextButton = TactileWoodButton(
      label: 'Berikutnya',
      icon: LucideIcons.chevronRight,
      tone: TactileButtonTone.wood,
      audio: widget.audio,
      expanded: true,
      onPressed: _page < runs.totalPages
          ? () {
              setState(() => _page += 1);
              _load();
            }
          : null,
    );

    final pagePill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: NusantaraColors.obsidianPanel,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: NusantaraColors.woodInnerBevel,
          width: 1.4,
        ),
      ),
      child: Text(
        'Halaman ${runs.page} dari ${runs.totalPages}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: NusantaraTheme.tabularNumber(
          size: 13,
          color: NusantaraColors.goldBright,
        ),
      ),
    );

    return WoodPlaquePanel(
      overrideBg: NusantaraColors.obsidianSurface,
      padding: const EdgeInsets.all(12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 460) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                pagePill,
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: prevButton),
                    const SizedBox(width: 10),
                    Expanded(child: nextButton),
                  ],
                ),
              ],
            );
          }

          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(width: 156, child: prevButton),
              const SizedBox(width: 12),
              pagePill,
              const SizedBox(width: 12),
              SizedBox(width: 156, child: nextButton),
            ],
          );
        },
      ),
    );
  }
}
