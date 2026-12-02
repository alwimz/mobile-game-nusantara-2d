import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../domain/models/game_models.dart';
import '../../services/audio_service.dart';
import '../../theme/nusantara_theme.dart';
import 'game_ui_widgets.dart';

class GameplayPauseModal extends StatelessWidget {
  final AudioService audio;
  final String? levelTitle;
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onToggleMute;
  final VoidCallback onExit;

  const GameplayPauseModal({
    super.key,
    required this.audio,
    this.levelTitle,
    required this.onResume,
    required this.onRestart,
    required this.onToggleMute,
    required this.onExit,
  });

  @override
  Widget build(BuildContext context) {
    return _OverlayBackdrop(
      child: SingleChildScrollView(
        child: NusantaraModalPanel(
          maxWidth: 440,
          headerTitle: 'Petualangan Dijeda',
          headerSubtitle: levelTitle,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TactileWoodButton(
                label: 'Lanjutkan',
                icon: LucideIcons.play,
                tone: TactileButtonTone.emerald,
                audio: audio,
                expanded: true,
                onPressed: onResume,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TactileWoodButton(
                      label: 'Ulangi Stage',
                      icon: LucideIcons.rotateCcw,
                      tone: TactileButtonTone.gold,
                      audio: audio,
                      expanded: true,
                      onPressed: onRestart,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TactileWoodButton(
                      label: audio.isMuted ? 'Suara: Mati' : 'Suara: Aktif',
                      icon: audio.isMuted
                          ? LucideIcons.volumeX
                          : LucideIcons.volume2,
                      tone: TactileButtonTone.wood,
                      audio: audio,
                      expanded: true,
                      onPressed: onToggleMute,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TactileWoodButton(
                label: 'Keluar ke Peta',
                icon: LucideIcons.map,
                tone: TactileButtonTone.crimson,
                audio: audio,
                expanded: true,
                onPressed: onExit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class GameplayVictoryModal extends StatelessWidget {
  final String levelTitle;
  final int stars;
  final int score;
  final int coins;
  final SaveRunResultDto? saveResult;
  final bool hasNextLevel;
  final AudioService audio;
  final VoidCallback onNextLevel;
  final VoidCallback onRestart;
  final VoidCallback onExit;

  const GameplayVictoryModal({
    super.key,
    required this.levelTitle,
    required this.stars,
    required this.score,
    required this.coins,
    required this.saveResult,
    required this.hasNextLevel,
    required this.audio,
    required this.onNextLevel,
    required this.onRestart,
    required this.onExit,
  });

  @override
  Widget build(BuildContext context) {
    final unlockedCodex = saveResult?.newlyUnlockedCodexTitles ?? const [];
    return _OverlayBackdrop(
      child: SingleChildScrollView(
        child: NusantaraModalPanel(
          maxWidth: 440,
          headerTitle: 'Stage Selesai!',
          headerSubtitle: levelTitle,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (i) {
                  final earned = i < stars;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Icon(
                      Icons.star_rounded,
                      size: 38,
                      color: earned
                          ? NusantaraColors.goldBright
                          : const Color(0xFF4A3525),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: NusantaraColors.obsidianPanel,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(
                    color: NusantaraColors.inkOutline,
                    width: 1.6,
                  ),
                ),
                child: Column(
                  children: [
                    _MetricRow(label: 'Total Skor', value: '$score'),
                    const SizedBox(height: 6),
                    _MetricRow(
                      label: 'Koin Didapat',
                      value: '+$coins Koin',
                      highlight: NusantaraColors.goldBright,
                    ),
                    if (saveResult?.newlyUnlockedLevelId != null) ...[
                      const SizedBox(height: 6),
                      _MetricRow(
                        label: 'Stage Baru Terbuka',
                        value: 'Level ${saveResult!.newlyUnlockedLevelId}',
                        highlight: NusantaraColors.emeraldBright,
                      ),
                    ],
                  ],
                ),
              ),
              if (unlockedCodex.isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        NusantaraColors.parchmentLight,
                        NusantaraColors.parchmentEdge,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: NusantaraColors.inkOutline,
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    'Pustaka Budaya Terbuka: ${unlockedCodex.join(", ")}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: NusantaraColors.textOnParchment,
                      fontWeight: FontWeight.w800,
                      fontSize: 12.5,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              if (hasNextLevel) ...[
                TactileWoodButton(
                  label: 'Level Berikutnya',
                  icon: LucideIcons.arrowRight,
                  tone: TactileButtonTone.emerald,
                  audio: audio,
                  expanded: true,
                  onPressed: onNextLevel,
                ),
                const SizedBox(height: 10),
              ],
              Row(
                children: [
                  Expanded(
                    child: TactileWoodButton(
                      label: 'Ulangi',
                      icon: LucideIcons.rotateCcw,
                      tone: TactileButtonTone.gold,
                      audio: audio,
                      onPressed: onRestart,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TactileWoodButton(
                      label: 'Peta Dunia',
                      icon: LucideIcons.map,
                      tone: TactileButtonTone.wood,
                      audio: audio,
                      onPressed: onExit,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class GameplayGameOverModal extends StatelessWidget {
  final String reason;
  final int score;
  final int coins;
  final AudioService audio;
  final VoidCallback onRetry;
  final VoidCallback onExit;

  const GameplayGameOverModal({
    super.key,
    required this.reason,
    required this.score,
    required this.coins,
    required this.audio,
    required this.onRetry,
    required this.onExit,
  });

  @override
  Widget build(BuildContext context) {
    return _OverlayBackdrop(
      child: SingleChildScrollView(
        child: NusantaraModalPanel(
          maxWidth: 410,
          headerTitle: 'Petualangan Terhenti',
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                LucideIcons.shieldAlert,
                size: 40,
                color: Color(0xFFFCA5A5),
              ),
              const SizedBox(height: 8),
              Text(
                reason,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: NusantaraColors.textOnDark,
                  fontSize: 13.5,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: NusantaraColors.obsidianPanel,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(
                    color: NusantaraColors.inkOutline,
                    width: 1.6,
                  ),
                ),
                child: Column(
                  children: [
                    _MetricRow(label: 'Skor Terkumpul', value: '$score'),
                    const SizedBox(height: 4),
                    _MetricRow(
                      label: 'Koin Disimpan',
                      value: '+$coins Koin',
                      highlight: NusantaraColors.goldBright,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TactileWoodButton(
                      label: 'Main Lagi',
                      icon: LucideIcons.rotateCcw,
                      tone: TactileButtonTone.gold,
                      audio: audio,
                      expanded: true,
                      onPressed: onRetry,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TactileWoodButton(
                      label: 'Kembali ke Peta',
                      icon: LucideIcons.map,
                      tone: TactileButtonTone.wood,
                      audio: audio,
                      expanded: true,
                      onPressed: onExit,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OverlayBackdrop extends StatelessWidget {
  final Widget child;
  const _OverlayBackdrop({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xAA0F0B09),
      padding: const EdgeInsets.all(16),
      child: Center(child: child),
    );
  }
}

class _MetricRow extends StatelessWidget {
  final String label;
  final String value;
  final Color highlight;

  const _MetricRow({
    required this.label,
    required this.value,
    this.highlight = NusantaraColors.textOnDark,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: NusantaraColors.textSubtleOnDark,
            fontSize: 13,
          ),
        ),
        Text(
          value,
          style: NusantaraTheme.tabularNumber(
            size: 14,
            color: highlight,
          ),
        ),
      ],
    );
  }
}
