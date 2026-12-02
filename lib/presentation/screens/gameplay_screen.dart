import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';

import '../../data/repositories/game_repositories.dart';
import '../../domain/models/game_models.dart';
import '../../game/game_entities.dart';
import '../../game/game_engine.dart';
import '../../game/gameplay_painter.dart';
import '../../game/sprite_atlas.dart';
import '../../services/audio_service.dart';
import '../../theme/nusantara_theme.dart';
import '../widgets/game_ui_widgets.dart';
import '../widgets/gameplay_hud.dart';
import '../widgets/gameplay_modals.dart';

class GameplayScreen extends StatefulWidget {
  final String levelId;
  final CampaignRepository campaignRepo;
  final ShopRepository shopRepo;
  final SettingsRepository settingsRepo;
  final AudioService audio;

  const GameplayScreen({
    super.key,
    required this.levelId,
    required this.campaignRepo,
    required this.shopRepo,
    required this.settingsRepo,
    required this.audio,
  });

  @override
  State<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends State<GameplayScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final SpriteAtlas _atlas = SpriteAtlas();
  final GameInputState _input = GameInputState();
  final FocusNode _focusNode = FocusNode();

  Ticker? _ticker;
  Duration _lastTick = Duration.zero;

  bool _loading = true;
  String? _error;
  GameEngine? _engine;
  ControlSize _controlSize = ControlSize.medium;

  late String _runId;
  bool _outcomeSaved = false;
  SaveRunResultDto? _saveResult;
  String? _nextLevelIdValue;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _runId = const Uuid().v4();
    _loadStage(widget.levelId);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      if (_engine != null && _engine!.state == GamePlayState.playing) {
        setState(() => _engine!.pause());
        widget.audio.pauseBgm();
      }
    }
  }

  Future<void> _loadStage(String levelId) async {
    setState(() {
      _loading = true;
      _error = null;
      _outcomeSaved = false;
      _saveResult = null;
      _runId = const Uuid().v4();
    });
    try {
      final level = await widget.campaignRepo.getLevelDefinition(levelId);
      final nextLevelId = await widget.campaignRepo.getNextLevelId(levelId);
      final shop = await widget.shopRepo.getShopOverview();
      final settings = await widget.settingsRepo.getSettings();
      final activeHero = shop.heroes.firstWhere(
        (h) => h.id == shop.activeHeroId,
        orElse: () => shop.heroes.first,
      );
      await _atlas.loadForLevel(level, activeHero);

      final engine = GameEngine(
        level: level,
        hero: activeHero,
        equippedPusaka: shop.pusakaItems,
        onSfx: (sfx) => widget.audio.playSfx(sfx),
      );
      engine.start();

      _ticker?.dispose();
      _lastTick = Duration.zero;
      _ticker = createTicker(_onTick)..start();

      if (!mounted) return;
      setState(() {
        _engine = engine;
        _nextLevelIdValue = nextLevelId;
        _controlSize = settings.controlSize;
        _loading = false;
      });

      // Non-blocking so Web/Safari autoplay restrictions never freeze gameplay load.
      unawaited(
        widget.audio
            .applySettings(settings)
            .timeout(const Duration(milliseconds: 800))
            .then(
              (_) => widget.audio
                  .playBgm(BgmTrack.gameplay)
                  .timeout(const Duration(milliseconds: 800)),
            )
            .catchError((Object e) {
          debugPrint('GameplayScreen audio init deferred: $e');
        }),
      );
    } catch (e, st) {
      debugPrint('Failed loading stage $levelId: $e\n$st');
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Gagal memuat stage $levelId. Silakan coba lagi.';
      });
    }
  }

  void _onTick(Duration elapsed) {
    final eng = _engine;
    if (eng == null) return;
    if (_lastTick == Duration.zero) {
      _lastTick = elapsed;
      return;
    }
    final dt = (elapsed - _lastTick).inMicroseconds / 1000000.0;
    _lastTick = elapsed;

    eng.step(dt, _input);
    _input.jumpJustPressed = false;
    _input.fireJustPressed = false;

    if ((eng.state == GamePlayState.victory ||
            eng.state == GamePlayState.gameOver) &&
        !_outcomeSaved) {
      _outcomeSaved = true;
      _persistOutcome(eng);
    }

    if (mounted) setState(() {});
  }

  Future<void> _persistOutcome(GameEngine eng) async {
    try {
      final req = SaveRunRequestDto(
        runId: _runId,
        levelId: eng.level.id,
        heroId: eng.hero.id,
        score: eng.score,
        coinsCollected: eng.coinsCollected,
        starsEarned: eng.computeStars(),
        timeRemainingSec: eng.timeRemaining.round(),
        outcome: eng.state == GamePlayState.victory
            ? RunOutcome.victory
            : RunOutcome.gameOver,
      );
      final res = await widget.campaignRepo.recordRunOutcome(req);
      if (mounted) {
        setState(() => _saveResult = res);
      }
    } catch (e) {
      debugPrint('Failed saving run outcome: $e');
    }
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    final isDown = event is KeyDownEvent || event is KeyRepeatEvent;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowLeft || key == LogicalKeyboardKey.keyA) {
      _input.left = isDown;
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowRight || key == LogicalKeyboardKey.keyD) {
      _input.right = isDown;
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.space ||
        key == LogicalKeyboardKey.arrowUp ||
        key == LogicalKeyboardKey.keyW) {
      if (event is KeyDownEvent) _input.jumpJustPressed = true;
      _input.jumpHeld = isDown;
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.keyF || key == LogicalKeyboardKey.enter) {
      if (event is KeyDownEvent) _input.fireJustPressed = true;
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.escape && event is KeyDownEvent) {
      if (_engine != null && _engine!.state == GamePlayState.playing) {
        setState(() => _engine!.pause());
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.dispose();
    _focusNode.dispose();
    _atlas.dispose();
    unawaited(
      widget.audio.playBgm(BgmTrack.menu).catchError((Object e) {
        debugPrint('GameplayScreen dispose BGM skipped: $e');
      }),
    );
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        backgroundColor: NusantaraColors.obsidianPanel,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                NusantaraShimmerBox(height: 180),
                SizedBox(height: 16),
                Text(
                  'Memuat Panggung Nusantara...',
                  style: TextStyle(
                    color: NusantaraColors.goldBright,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_error != null || _engine == null) {
      return Scaffold(
        backgroundColor: NusantaraColors.obsidianPanel,
        body: SafeArea(
          child: NusantaraErrorState(
            message: _error ?? 'Terjadi kesalahan saat memuat stage.',
            audio: widget.audio,
            onRetry: () => _loadStage(widget.levelId),
          ),
        ),
      );
    }

    final eng = _engine!;
    final nextId = _nextLevelIdValue;

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => unawaited(widget.audio.unlockAudioOnGesture()),
      child: Scaffold(
        backgroundColor: NusantaraColors.skyDeep,
      body: Focus(
        focusNode: _focusNode,
        autofocus: true,
        onKeyEvent: _handleKeyEvent,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: GameplayPainter(engine: eng, atlas: _atlas),
              size: Size.infinite,
            ),
            GameplayHud(
              engine: eng,
              controlSize: _controlSize,
              onPause: () {
                widget.audio.playSfx('sfx_click.wav');
                setState(() => eng.pause());
              },
              onLeftChanged: (v) => _input.left = v,
              onRightChanged: (v) => _input.right = v,
              onJumpChanged: (v) {
                if (v && !_input.jumpHeld) _input.jumpJustPressed = true;
                _input.jumpHeld = v;
              },
              onFirePressed: () => _input.fireJustPressed = true,
            ),
            if (eng.state == GamePlayState.bossIntro && eng.boss != null)
              IgnorePointer(
                child: Center(
                  child: WoodPlaquePanel(
                    showTorajaTrim: true,
                    highlighted: true,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 14),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'PENJAGA ARENA MUNCUL!',
                          style: TextStyle(
                            color: Color(0xFFFCA5A5),
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          eng.boss!.name,
                          style: NusantaraTheme.displayTitle(size: 22),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            if (eng.state == GamePlayState.paused)
              GameplayPauseModal(
                audio: widget.audio,
                levelTitle: 'Level ${eng.level.id}: ${eng.level.title}',
                onResume: () => setState(() => eng.resume()),
                onRestart: () => _loadStage(eng.level.id),
                onToggleMute: () async {
                  await widget.audio.toggleMute();
                  if (mounted) setState(() {});
                },
                onExit: () => Navigator.of(context).pop(true),
              ),
            if (eng.state == GamePlayState.victory)
              GameplayVictoryModal(
                levelTitle: 'Level ${eng.level.id}: ${eng.level.title}',
                stars: eng.computeStars(),
                score: eng.score,
                coins: eng.coinsCollected,
                saveResult: _saveResult,
                hasNextLevel: nextId != null,
                audio: widget.audio,
                onNextLevel: () {
                  if (nextId != null) {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (_) => GameplayScreen(
                          levelId: nextId,
                          campaignRepo: widget.campaignRepo,
                          shopRepo: widget.shopRepo,
                          settingsRepo: widget.settingsRepo,
                          audio: widget.audio,
                        ),
                      ),
                    );
                  }
                },
                onRestart: () => _loadStage(eng.level.id),
                onExit: () => Navigator.of(context).pop(true),
              ),
            if (eng.state == GamePlayState.gameOver)
              GameplayGameOverModal(
                reason: eng.gameOverReason ?? 'Tetap semangat, Ksatria!',
                score: eng.score,
                coins: eng.coinsCollected,
                audio: widget.audio,
                onRetry: () => _loadStage(eng.level.id),
                onExit: () => Navigator.of(context).pop(true),
              ),
          ],
        ),
      ),
      ),
    );
  }
}
