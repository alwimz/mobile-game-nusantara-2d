import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../domain/models/game_models.dart';
import '../../services/audio_service.dart';
import '../../theme/nusantara_theme.dart';
import 'game_ui_widgets.dart';

class SettingsProfileCard extends StatelessWidget {
  final TextEditingController controller;
  final String? validationError;
  final ValueChanged<String> onChanged;
  final VoidCallback onSave;
  final AudioService audio;

  const SettingsProfileCard({
    super.key,
    required this.controller,
    required this.validationError,
    required this.onChanged,
    required this.onSave,
    required this.audio,
  });

  @override
  Widget build(BuildContext context) {
    return WoodPlaquePanel(
      overrideBg: NusantaraColors.obsidianSurface,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Profil Petualang',
            style: NusantaraTheme.displayTitle(size: 17),
          ),
          const SizedBox(height: 12),
          const Text(
            'Nama Petualang',
            style: TextStyle(
              color: NusantaraColors.textSubtleOnDark,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            maxLength: 20,
            onChanged: onChanged,
            style: const TextStyle(
              color: NusantaraColors.textOnParchment,
              fontWeight: FontWeight.w700,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: NusantaraColors.parchmentBg,
              counterStyle: const TextStyle(
                color: NusantaraColors.textSubtleOnDark,
              ),
              hintText: 'Contoh: Raka Nusantara',
              hintStyle: const TextStyle(
                color: NusantaraColors.textMutedOnParchment,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(
                  color: NusantaraColors.inkOutline,
                  width: 1.8,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(
                  color: NusantaraColors.inkOutline,
                  width: 1.8,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(
                  color: NusantaraColors.goldBright,
                  width: 2.0,
                ),
              ),
            ),
          ),
          if (validationError != null) ...[
            const SizedBox(height: 4),
            Text(
              validationError!,
              style: const TextStyle(
                color: Color(0xFFFCA5A5),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(height: 10),
          TactileWoodButton(
            label: 'Simpan Nama',
            icon: LucideIcons.save,
            tone: TactileButtonTone.emerald,
            audio: audio,
            expanded: true,
            onPressed: validationError == null ? onSave : null,
          ),
        ],
      ),
    );
  }
}

class SettingsAudioCard extends StatelessWidget {
  final AppSettingsDto settings;
  final ValueChanged<AppSettingsDto> onChanged;
  final AudioService audio;

  const SettingsAudioCard({
    super.key,
    required this.settings,
    required this.onChanged,
    required this.audio,
  });

  Widget _buildVolumeSlider({
    required IconData icon,
    required String label,
    required double value,
    required ValueChanged<double> onSlide,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: NusantaraColors.goldBright),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                  color: NusantaraColors.textOnDark,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: NusantaraColors.obsidianPanel,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: NusantaraColors.inkOutline,
                  width: 1.4,
                ),
              ),
              child: Text(
                '${(value * 100).round()}%',
                style: NusantaraTheme.tabularNumber(
                  size: 13,
                  color: NusantaraColors.goldBright,
                ),
              ),
            ),
          ],
        ),
        Slider(
          value: value.clamp(0.0, 1.0),
          activeColor: NusantaraColors.goldPrimary,
          inactiveColor: NusantaraColors.woodBorderDark,
          onChanged: onSlide,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return WoodPlaquePanel(
      overrideBg: NusantaraColors.obsidianSurface,
      padding: const EdgeInsets.all(16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Audio Permainan',
                style: NusantaraTheme.displayTitle(size: 17),
              ),
              const SizedBox(height: 12),
              _buildVolumeSlider(
                icon: LucideIcons.music,
                label: 'Volume Musik Latar (BGM)',
                value: settings.bgmVolume,
                onSlide: (v) => onChanged(settings.copyWith(bgmVolume: v)),
              ),
              const SizedBox(height: 4),
              _buildVolumeSlider(
                icon: LucideIcons.volume2,
                label: 'Volume Efek Suara (SFX)',
                value: settings.sfxVolume,
                onSlide: (v) => onChanged(settings.copyWith(sfxVolume: v)),
              ),
              const SizedBox(height: 6),
              TactileWoodButton(
                label: 'Tes Suara SFX',
                icon: LucideIcons.volume2,
                tone: TactileButtonTone.gold,
                audio: audio,
                expanded: constraints.maxWidth < 440,
                onPressed: () => audio.playSfx('sfx_coin.wav'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class SettingsControlsCard extends StatelessWidget {
  final AppSettingsDto settings;
  final ValueChanged<AppSettingsDto> onChanged;
  final AudioService audio;

  const SettingsControlsCard({
    super.key,
    required this.settings,
    required this.onChanged,
    required this.audio,
  });

  @override
  Widget build(BuildContext context) {
    return WoodPlaquePanel(
      overrideBg: NusantaraColors.obsidianSurface,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Kontrol Sentuh & Haptik',
            style: NusantaraTheme.displayTitle(size: 17),
          ),
          const SizedBox(height: 10),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Getaran Haptik',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
            subtitle: const Text(
              'Getaran halus saat menekan tombol & melompat',
              style: TextStyle(
                color: NusantaraColors.textSubtleOnDark,
                fontSize: 12,
              ),
            ),
            value: settings.hapticEnabled,
            activeThumbColor: NusantaraColors.goldBright,
            onChanged: (v) => onChanged(settings.copyWith(hapticEnabled: v)),
          ),
          const SizedBox(height: 8),
          const Text(
            'Ukuran Tombol Kontrol',
            style: TextStyle(
              color: NusantaraColors.textSubtleOnDark,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: ControlSize.values.map((sz) {
              final label = switch (sz) {
                ControlSize.small => 'Kecil',
                ControlSize.medium => 'Sedang',
                ControlSize.large => 'Besar',
              };
              final active = settings.controlSize == sz;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: NusantaraTactileChip(
                    label: label,
                    active: active,
                    minHeight: 48,
                    fontSize: 13.5,
                    onTap: () {
                      audio.playSfx('sfx_click.wav');
                      onChanged(settings.copyWith(controlSize: sz));
                    },
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

Future<bool?> showConfirmResetDialog(
    BuildContext context, AudioService audio) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      child: NusantaraModalPanel(
        maxWidth: 410,
        headerTitle: 'Reset Progres?',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              LucideIcons.triangleAlert,
              size: 40,
              color: Color(0xFFFCA5A5),
            ),
            const SizedBox(height: 8),
            Text(
              'Reset Seluruh Progres?',
              textAlign: TextAlign.center,
              style: NusantaraTheme.displayTitle(
                size: 19,
                color: const Color(0xFFFCA5A5),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Semua koin, bintang, skor, ksatria yang dibuka, dan catatan pustaka budaya akan dikembalikan ke awal.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: NusantaraColors.textOnDark,
                fontSize: 13,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TactileWoodButton(
                    label: 'Batal',
                    tone: TactileButtonTone.wood,
                    audio: audio,
                    onPressed: () => Navigator.of(ctx).pop(false),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TactileWoodButton(
                    label: 'Ya, Reset Semua',
                    tone: TactileButtonTone.crimson,
                    audio: audio,
                    onPressed: () => Navigator.of(ctx).pop(true),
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

class SettingsDeveloperCard extends StatelessWidget {
  const SettingsDeveloperCard({super.key});

  @override
  Widget build(BuildContext context) {
    return WoodPlaquePanel(
      highlighted: true,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          const NusantaraArtworkFrame(
            width: 52,
            height: 52,
            borderRadius: 11,
            backgroundColor: NusantaraColors.obsidianPanel,
            innerBorderColor: NusantaraColors.goldBright,
            child: Icon(
              LucideIcons.award,
              size: 28,
              color: NusantaraColors.goldBright,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Petualangan Nusantara',
                  style: NusantaraTheme.displayTitle(size: 17),
                ),
                const SizedBox(height: 2),
                const Text(
                  'DEPELOPER BY MUH ALWI SYAHRIR',
                  style: TextStyle(
                    color: NusantaraColors.goldBright,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Jelajahi Keindahan & Warisan Budaya Indonesia • Offline-First 2D Platformer',
                  style: TextStyle(
                    color: NusantaraColors.textSubtleOnDark,
                    fontSize: 11.5,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
