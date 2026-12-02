import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/repositories/game_repositories.dart';
import '../../domain/models/game_models.dart';
import '../../services/audio_service.dart';
import '../../theme/nusantara_theme.dart';
import '../widgets/game_ui_widgets.dart';
import '../widgets/screen_shell.dart';
import '../widgets/title_widgets.dart';
import 'codex_screen.dart';
import 'leaderboard_screen.dart';
import 'settings_screen.dart';
import 'shop_screen.dart';
import 'world_map_screen.dart';

class TitleScreen extends StatefulWidget {
  final CampaignRepository campaignRepo;
  final ShopRepository shopRepo;
  final CodexRepository codexRepo;
  final LeaderboardRepository leaderboardRepo;
  final SettingsRepository settingsRepo;
  final AudioService audio;

  const TitleScreen({
    super.key,
    required this.campaignRepo,
    required this.shopRepo,
    required this.codexRepo,
    required this.leaderboardRepo,
    required this.settingsRepo,
    required this.audio,
  });

  @override
  State<TitleScreen> createState() => _TitleScreenState();
}

class _TitleScreenState extends State<TitleScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatCtrl;
  PlayerSummaryDto? _summary;
  bool _loading = true;
  String? _error;
  int _highlightedCard = 0;
  Timer? _precacheTimer;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _loadData();
    }
  }

  static const _staticPrecachePaths = <String>[
    'assets/images/ui/home_title_crest.png',
    'assets/images/ui/card_home_pilih_pulau.png',
    'assets/images/ui/card_home_toko_pustaka.png',
    'assets/images/ui/card_home_pusaka_budaya.png',
    'assets/images/ui/ribbon_icon_map.png',
    'assets/images/ui/ribbon_icon_book.png',
    'assets/images/ui/ribbon_icon_gunungan.png',
    'assets/images/ui/home_arrow_down.png',
    'assets/images/tiles/tile_grass_terracotta.png',
    'assets/images/props/heart_pixel.png',
    'assets/images/props/coin_gold.png',
  ];

  Future<void> _precacheProviders(
    List<ImageProvider> providers, {
    required Duration timeout,
  }) async {
    if (!mounted) return;
    final completer = Completer<void>();
    _precacheTimer?.cancel();
    _precacheTimer = Timer(timeout, () {
      if (!completer.isCompleted) completer.complete();
    });

    unawaited(
      Future.wait(
        providers.map(
          (provider) => precacheImage(provider, context).catchError(
            (Object e) {
              debugPrint('TitleScreen precache skipped ($provider): $e');
            },
          ),
        ),
      ).whenComplete(() {
        _precacheTimer?.cancel();
        _precacheTimer = null;
        if (!completer.isCompleted) completer.complete();
      }),
    );

    await completer.future;
  }

  Future<void> _loadData() async {
    final isFirstLoad = _summary == null;
    if (isFirstLoad && (!_loading || _error != null) && mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      // Kick off background + static title asset decoding immediately in parallel with profile fetch.
      Future<void>? earlyStaticFuture;
      if (isFirstLoad && mounted) {
        final staticProviders = <ImageProvider>[
          ResizeImage.resizeIfNeeded(
            1376,
            null,
            const AssetImage('assets/images/bg_home_nusantara.png'),
          ),
          ..._staticPrecachePaths.map((path) => AssetImage(path)),
        ];
        earlyStaticFuture = Future.wait(
          staticProviders.map(
            (provider) => precacheImage(provider, context).catchError(
              (Object e) {
                debugPrint('TitleScreen early precache skipped ($provider): $e');
              },
            ),
          ),
        );
      }

      final summary = await widget.leaderboardRepo.getPlayerSummary();
      final settings = await widget.settingsRepo.getSettings();
      if (!mounted) return;

      final portraitPath = summary.activeHeroPortrait;
      final sheetPath = portraitPath.replaceFirst('_portrait.png', '_sheet.png');
      final heroProviders = <ImageProvider>[
        AssetImage(portraitPath),
        AssetImage(sheetPath),
      ];

      if (isFirstLoad) {
        final combined = Future.wait([
          ?earlyStaticFuture,
          _precacheProviders(
            heroProviders,
            timeout: Duration(milliseconds: kIsWeb ? 3500 : 320),
          ),
        ]);
        await combined.timeout(
          Duration(milliseconds: kIsWeb ? 3500 : 320),
          onTimeout: () => const <void>[],
        );
      } else {
        unawaited(
          _precacheProviders(
            heroProviders,
            timeout: Duration(milliseconds: kIsWeb ? 1500 : 320),
          ),
        );
      }
      if (!mounted) return;
      setState(() {
        _summary = summary;
        _loading = false;
      });
      // Non-blocking so Web/Safari autoplay restrictions never freeze the title UI.
      unawaited(
        widget.audio
            .applySettings(settings)
            .timeout(const Duration(milliseconds: 800))
            .then(
              (_) => widget.audio
                  .playBgm(BgmTrack.menu)
                  .timeout(const Duration(milliseconds: 800)),
            )
            .catchError((Object e) {
          debugPrint('TitleScreen audio init deferred: $e');
        }),
      );
    } catch (e) {
      debugPrint('TitleScreen load error: $e');
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Tidak dapat memuat profil petualang lokal.';
      });
    }
  }

  Future<void> _openAndRefresh(Widget page) async {
    widget.audio.playSfx('sfx_click.wav', triggerHaptic: true);
    await Navigator.of(context).push(nusantaraRoute(page));
    _loadData();
  }

  void _openShop() {
    setState(() => _highlightedCard = 1);
    _openAndRefresh(
      ShopScreen(
        shopRepo: widget.shopRepo,
        audio: widget.audio,
      ),
    );
  }

  void _openWorldMap() {
    setState(() => _highlightedCard = 0);
    _openAndRefresh(
      WorldMapScreen(
        campaignRepo: widget.campaignRepo,
        shopRepo: widget.shopRepo,
        settingsRepo: widget.settingsRepo,
        audio: widget.audio,
      ),
    );
  }

  void _openCodex() {
    setState(() => _highlightedCard = 2);
    _openAndRefresh(
      CodexScreen(
        codexRepo: widget.codexRepo,
        leaderboardRepo: widget.leaderboardRepo,
        audio: widget.audio,
      ),
    );
  }

  Future<void> _confirmExit() async {
    widget.audio.playSfx('sfx_click.wav', triggerHaptic: true);
    final shouldExit = await showTitleExitDialog(context, widget.audio);
    if (shouldExit == true && mounted) {
      await SystemNavigator.pop();
    }
  }

  @override
  void dispose() {
    _precacheTimer?.cancel();
    _floatCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => unawaited(widget.audio.unlockAudioOnGesture()),
      child: Scaffold(
        backgroundColor: NusantaraColors.skyDeep,
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/bg_home_nusantara.png',
              fit: BoxFit.cover,
              cacheWidth: 1376,
              gaplessPlayback: true,
              filterQuality: FilterQuality.none,
            ),
            // Subtle edge scrim so top HUD & bottom plaque remain ultra-legible
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.0, 0.25, 0.78, 1.0],
                  colors: [
                    Color(0x44120C09),
                    Color(0x00000000),
                    Color(0x00000000),
                    Color(0x66120C09),
                  ],
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // Responsive scale tuned for 844x390 (scale ~0.82), 1024x768 (~1.05), 1280x800 (~1.15)
                  final hScale = constraints.maxHeight / 460.0;
                  final wScale = constraints.maxWidth / 960.0;
                  final scale = (hScale < wScale ? hScale : wScale).clamp(0.76, 1.22);
                  final isLandscape = constraints.maxWidth >= 560;
                  final heroAreaW = (constraints.maxWidth * 0.245).clamp(158.0, 265.0);
                  final horizPad = (18 * scale).clamp(12.0, 28.0);
                  final bottomSafe = MediaQuery.paddingOf(context).bottom;

                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      if (isLandscape && !_loading && _error == null)
                        Positioned(
                          left: 0,
                          bottom: 0,
                          width: heroAreaW,
                          child: HomeHeroMascot(
                            floatAnimation: _floatCtrl,
                            summary: _summary,
                            scale: scale,
                            flushLeft: true,
                            cliffExtraDrop: 52 * scale,
                          ),
                        ),
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1280),
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              horizPad,
                              (6 * scale).clamp(4.0, 12.0),
                              horizPad,
                              ((6 * scale) + bottomSafe).clamp(6.0, 24.0),
                            ),
                            child: Column(
                              children: [
                                HomeTopBar(
                                  summary: _summary,
                                  scale: scale,
                                  onOpenShop: _openShop,
                                  onOpenSettings: () => _openAndRefresh(
                                    SettingsScreen(
                                      settingsRepo: widget.settingsRepo,
                                      leaderboardRepo: widget.leaderboardRepo,
                                      audio: widget.audio,
                                    ),
                                  ),
                                  onOpenLeaderboard: () => _openAndRefresh(
                                    LeaderboardScreen(
                                      leaderboardRepo: widget.leaderboardRepo,
                                      audio: widget.audio,
                                    ),
                                  ),
                                  onExit: _confirmExit,
                                ),
                                Expanded(
                                  child: _loading
                                      ? const Center(
                                          child: SizedBox(
                                            width: 360,
                                            child: NusantaraShimmerBox(height: 160),
                                          ),
                                        )
                                      : _error != null
                                          ? NusantaraErrorState(
                                              message: _error!,
                                              audio: widget.audio,
                                              onRetry: _loadData,
                                            )
                                          : _buildMainStage(
                                              constraints,
                                              scale,
                                              isLandscape: isLandscape,
                                              heroAreaW: heroAreaW - horizPad,
                                            ),
                                ),
                                if (isLandscape)
                                  Row(
                                    children: [
                                      SizedBox(
                                        width: (heroAreaW - horizPad) * 0.86,
                                      ),
                                      Expanded(
                                        child: Center(
                                          child: HomeFooterBar(scale: scale),
                                        ),
                                      ),
                                    ],
                                  )
                                else
                                  HomeFooterBar(scale: scale),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainStage(
    BoxConstraints constraints,
    double scale, {
    required bool isLandscape,
    required double heroAreaW,
  }) {
    final maxCardHeight = (constraints.maxHeight * 0.49).clamp(154.0, 295.0);
    if (!isLandscape) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          HomeHeroMascot(
            floatAnimation: _floatCtrl,
            summary: _summary,
            scale: scale * 0.85,
            cliffExtraDrop: 24,
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: (constraints.maxHeight * 0.34).clamp(150.0, 230.0),
            child: _buildCardsRow(scale * 0.92),
          ),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        SizedBox(width: heroAreaW.clamp(120.0, 230.0)),
        SizedBox(width: (12 * scale).clamp(8.0, 20.0)),
        // Right 3 Feature Cards in horizontal row with breathing room for floating top arrow
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              top: (22 * scale).clamp(16.0, 30.0),
              bottom: (4 * scale).clamp(2.0, 8.0),
            ),
            child: Center(
              child: SizedBox(
                height: (maxCardHeight - 8 * scale).clamp(148.0, 285.0),
                child: _buildCardsRow(scale),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCardsRow(double scale) {
    return HomeFeatureCardsRow(
      highlightedCard: _highlightedCard,
      bounceAnimation: _floatCtrl,
      scale: scale,
      onOpenWorldMap: _openWorldMap,
      onOpenShop: _openShop,
      onOpenCodex: _openCodex,
    );
  }
}
