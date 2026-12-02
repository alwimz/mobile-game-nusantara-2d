import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../../data/repositories/game_repositories.dart';
import '../../domain/models/game_models.dart';
import '../../services/audio_service.dart';
import '../widgets/game_ui_widgets.dart';
import '../widgets/screen_shell.dart';
import '../widgets/world_map_widgets.dart';
import 'gameplay_screen.dart';

class WorldMapScreen extends StatefulWidget {
  final CampaignRepository campaignRepo;
  final ShopRepository shopRepo;
  final SettingsRepository settingsRepo;
  final AudioService audio;

  const WorldMapScreen({
    super.key,
    required this.campaignRepo,
    required this.shopRepo,
    required this.settingsRepo,
    required this.audio,
  });

  @override
  State<WorldMapScreen> createState() => _WorldMapScreenState();
}

class _WorldMapScreenState extends State<WorldMapScreen> {
  bool _loading = true;
  String? _error;
  int? _activeWorldId;
  List<WorldWithLevelsDto> _worlds = [];
  int _coins = 0;

  @override
  void initState() {
    super.initState();
    _loadWorlds();
  }

  Future<void> _loadWorlds() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await widget.campaignRepo.getWorldsWithLevels();
      final shop = await widget.shopRepo.getShopOverview();
      if (!mounted) return;
      final selectedId = (_activeWorldId != null &&
              list.any((w) => w.world.id == _activeWorldId))
          ? _activeWorldId!
          : (list.isNotEmpty ? list.first.world.id : null);
      final initialWorld = list.isEmpty
          ? null
          : list.firstWhere(
              (w) => w.world.id == selectedId,
              orElse: () => list.first,
            );
      if (kIsWeb && initialWorld != null && mounted) {
        final critical = <ImageProvider>[
          ResizeImage(
            const AssetImage('assets/images/world_map_nusantara.png'),
            width: 1100,
          ),
          if (initialWorld.world.cardAsset.isNotEmpty)
            ResizeImage(AssetImage(initialWorld.world.cardAsset), width: 900),
          if (initialWorld.levels.isNotEmpty &&
              initialWorld.levels.first.backgroundAsset.isNotEmpty)
            ResizeImage(
              AssetImage(initialWorld.levels.first.backgroundAsset),
              width: 960,
            ),
        ];
        await Future.wait(
          critical.map(
            (p) => precacheImage(p, context).catchError((Object e) {
              debugPrint('WorldMap initial precache skipped: $e');
            }),
          ),
        ).timeout(const Duration(milliseconds: 1800), onTimeout: () => []);
      }
      if (!mounted) return;
      setState(() {
        _worlds = list;
        _activeWorldId = selectedId;
        _coins = shop.totalCoins;
        _loading = false;
      });
      _precacheWorldAssets(list);
    } catch (e) {
      debugPrint('WorldMap load error: $e');
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Gagal memuat peta pulau Nusantara.';
      });
    }
  }

  List<ImageProvider> _providersForWorld(
    WorldWithLevelsDto item, {
    bool allLevels = true,
  }) {
    return [
      if (item.world.cardAsset.isNotEmpty)
        ResizeImage(AssetImage(item.world.cardAsset), width: 900),
      if (allLevels)
        for (final lvl in item.levels)
          if (lvl.backgroundAsset.isNotEmpty)
            ResizeImage(AssetImage(lvl.backgroundAsset), width: 960)
          else if (item.levels.isNotEmpty &&
              item.levels.first.backgroundAsset.isNotEmpty)
            ResizeImage(
              AssetImage(item.levels.first.backgroundAsset),
              width: 960,
            ),
    ];
  }

  Future<void> _precacheSelectedWorld(int worldId) async {
    if (!mounted) return;
    final match = _worlds.where((w) => w.world.id == worldId);
    if (match.isEmpty) return;
    for (final provider in _providersForWorld(match.first)) {
      if (!mounted) return;
      await precacheImage(provider, context).catchError((Object e) {
        debugPrint('WorldMap selected precache skipped: $e');
      });
    }
  }

  void _selectWorld(int worldId) {
    widget.audio.playSfx('sfx_click.wav');
    setState(() => _activeWorldId = worldId);
    _precacheSelectedWorld(worldId);
  }

  Future<void> _precacheWorldAssets(List<WorldWithLevelsDto> list) async {
    if (!mounted) return;
    final targets = <ImageProvider>{
      ResizeImage(
        const AssetImage('assets/images/world_map_nusantara.png'),
        width: 1100,
      ),
      for (final item in list) ..._providersForWorld(item),
    };
    for (final provider in targets) {
      if (!mounted) return;
      try {
        await precacheImage(provider, context);
      } catch (e) {
        debugPrint('WorldMap precache skipped: $e');
      }
    }
  }

  void _openStagePreview(LevelSummaryDto lvl, WorldDto world) {
    showStagePreviewSheet(
      context: context,
      lvl: lvl,
      world: world,
      audio: widget.audio,
      onStart: () async {
        await Navigator.of(context).push(
          nusantaraRoute(
            GameplayScreen(
              levelId: lvl.id,
              campaignRepo: widget.campaignRepo,
              shopRepo: widget.shopRepo,
              settingsRepo: widget.settingsRepo,
              audio: widget.audio,
            ),
          ),
        );
        _loadWorlds();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeItem = _worlds.isEmpty
        ? null
        : _worlds.firstWhere(
            (w) => w.world.id == _activeWorldId,
            orElse: () => _worlds.first,
          );

    return NusantaraScreenShell(
      title: 'Peta Dunia Nusantara',
      subtitle: 'Ketuk pulau di peta untuk memilih stage petualangan',
      coins: _coins,
      audio: widget.audio,
      backgroundAsset: activeItem != null && activeItem.levels.isNotEmpty
          ? activeItem.levels.first.backgroundAsset
          : (activeItem?.world.cardAsset ??
              'assets/images/bg_world_toraja.png'),
      child: _loading
          ? const Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(flex: 44, child: NusantaraShimmerBox(height: 260)),
                  SizedBox(width: 12),
                  Expanded(flex: 56, child: NusantaraShimmerBox(height: 260)),
                ],
              ),
            )
          : _error != null
              ? NusantaraErrorState(
                  message: _error!,
                  audio: widget.audio,
                  onRetry: _loadWorlds,
                )
              : _worlds.isEmpty || activeItem == null
                  ? NusantaraEmptyState(
                      title: 'Pulau Tidak Ditemukan',
                      subtitle:
                          'Muat ulang peta untuk menampilkan seluruh pulau Nusantara.',
                      ctaLabel: 'Muat Ulang Peta',
                      audio: widget.audio,
                      onAction: _loadWorlds,
                    )
                  : Column(
                      children: [
                        _buildIslandSelectorBar(),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                            child: LayoutBuilder(
                              builder: (context, c) {
                                final isHorizontal = c.maxWidth >= 560;
                                if (!isHorizontal) {
                                  final mapHeight =
                                      (c.maxHeight * 0.34).clamp(212.0, 260.0);
                                  return Column(
                                    children: [
                                      SizedBox(
                                        height: mapHeight,
                                        child: WorldMapInteractivePanel(
                                          worlds: _worlds,
                                          activeWorldId: activeItem.world.id,
                                          onSelectWorld: _selectWorld,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Expanded(
                                        child: WorldShowcaseAndLevelsPanel(
                                          item: activeItem,
                                          audio: widget.audio,
                                          onSelectLevel: _openStagePreview,
                                        ),
                                      ),
                                    ],
                                  );
                                }
                                return Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(
                                      flex: 48,
                                      child: WorldMapInteractivePanel(
                                        worlds: _worlds,
                                        activeWorldId: activeItem.world.id,
                                        onSelectWorld: _selectWorld,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      flex: 52,
                                      child: WorldShowcaseAndLevelsPanel(
                                        item: activeItem,
                                        audio: widget.audio,
                                        onSelectLevel: _openStagePreview,
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
    );
  }

  Widget _buildIslandSelectorBar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
      child: Row(
        children: _worlds.map((w) {
          final active = w.world.id == _activeWorldId;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: NusantaraTactileChip(
              label: '${w.world.sortOrder}. ${w.world.islandName}',
              active: active,
              minHeight: 38,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              fontSize: 12,
              onTap: () => _selectWorld(w.world.id),
            ),
          );
        }).toList(),
      ),
    );
  }
}
