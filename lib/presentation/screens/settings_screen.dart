import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../data/repositories/game_repositories.dart';
import '../../domain/models/game_models.dart';
import '../../services/audio_service.dart';
import '../../theme/nusantara_theme.dart';
import '../widgets/game_ui_widgets.dart';
import '../widgets/screen_shell.dart';
import '../widgets/settings_widgets.dart';

class SettingsScreen extends StatefulWidget {
  final SettingsRepository settingsRepo;
  final LeaderboardRepository leaderboardRepo;
  final AudioService audio;

  const SettingsScreen({
    super.key,
    required this.settingsRepo,
    required this.leaderboardRepo,
    required this.audio,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _nameCtrl = TextEditingController();
  bool _loading = true;
  String? _error;
  String? _nameValidationError;
  AppSettingsDto _settings = const AppSettingsDto(
    bgmVolume: 0.7,
    sfxVolume: 0.85,
    hapticEnabled: true,
    controlSize: ControlSize.medium,
  );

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
      final s = await widget.settingsRepo.getSettings();
      final sum = await widget.leaderboardRepo.getPlayerSummary();
      if (!mounted) return;
      _nameCtrl.text = sum.nickname;
      setState(() {
        _settings = s;
        _loading = false;
      });
    } catch (e) {
      debugPrint('SettingsScreen load error: $e');
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Gagal memuat pengaturan lokal.';
      });
    }
  }

  void _validateName(String val) {
    final clean = val.trim();
    if (!RegExp(r'^[a-zA-Z0-9 ]{2,20}$').hasMatch(clean)) {
      setState(() {
        _nameValidationError =
            'Nama minimal 2 dan maksimal 20 karakter huruf, angka, atau spasi.';
      });
    } else {
      setState(() => _nameValidationError = null);
    }
  }

  Future<void> _saveName() async {
    _validateName(_nameCtrl.text);
    if (_nameValidationError != null) {
      widget.audio.playSfx('sfx_hurt.wav');
      return;
    }
    try {
      await widget.settingsRepo.updateNickname(_nameCtrl.text);
      await widget.audio.playSfx('sfx_powerup.wav', triggerHaptic: true);
      if (!mounted) return;
      showNusantaraToast(context, 'Nama petualang berhasil disimpan!');
    } on ValidationException catch (e) {
      setState(() => _nameValidationError = e.message);
    } catch (e) {
      debugPrint('Save nickname error: $e');
      if (!mounted) return;
      showNusantaraToast(context, 'Gagal menyimpan nama.', isError: true);
    }
  }

  Future<void> _saveSettings(AppSettingsDto next) async {
    setState(() => _settings = next);
    await widget.audio.applySettings(next);
    try {
      await widget.settingsRepo.updateSettings(next);
    } catch (e) {
      debugPrint('Update settings error: $e');
    }
  }

  Future<void> _confirmReset() async {
    final confirmed = await showConfirmResetDialog(context, widget.audio);
    if (confirmed != true) return;
    try {
      await widget.settingsRepo.resetAllProgress();
      await _load();
      await widget.audio.applySettings(_settings);
      if (!mounted) return;
      showNusantaraToast(context, 'Seluruh progres permainan telah direset.');
    } catch (e) {
      debugPrint('Reset progress error: $e');
      if (!mounted) return;
      showNusantaraToast(context, 'Gagal mereset progres.', isError: true);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return NusantaraScreenShell(
      title: 'Pengaturan & Profil',
      subtitle: 'Atur audio nyata, ukuran kontrol sentuh, dan profil lokal',
      audio: widget.audio,
      child: _loading
          ? ListView(
              padding: const EdgeInsets.all(16),
              children: const [
                NusantaraShimmerBox(height: 130),
                SizedBox(height: 12),
                NusantaraShimmerBox(height: 180),
              ],
            )
          : _error != null
              ? NusantaraErrorState(
                  message: _error!,
                  audio: widget.audio,
                  onRetry: _load,
                )
              : LayoutBuilder(
                  builder: (context, constraints) {
                    final resetCard = WoodPlaquePanel(
                      overrideBg: const Color(0xFF2B1414),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Zona Data Lokal',
                            style: NusantaraTheme.displayTitle(
                              size: 16.5,
                              color: const Color(0xFFFCA5A5),
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Menghapus seluruh progres lokal yang tersimpan di memori perangkat dan mengembalikan stage ke kondisi awal.',
                            style: TextStyle(
                              color: NusantaraColors.textSubtleOnDark,
                              fontSize: 12.5,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TactileWoodButton(
                            label: 'Reset Seluruh Progres',
                            icon: LucideIcons.trash2,
                            tone: TactileButtonTone.crimson,
                            audio: widget.audio,
                            expanded: true,
                            onPressed: _confirmReset,
                          ),
                        ],
                      ),
                    );

                    final isHorizontal = constraints.maxWidth >= 660;
                    if (!isHorizontal) {
                      return ListView(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        children: [
                          SettingsProfileCard(
                            controller: _nameCtrl,
                            validationError: _nameValidationError,
                            onChanged: _validateName,
                            onSave: _saveName,
                            audio: widget.audio,
                          ),
                          const SizedBox(height: 12),
                          SettingsAudioCard(
                            settings: _settings,
                            onChanged: _saveSettings,
                            audio: widget.audio,
                          ),
                          const SizedBox(height: 12),
                          SettingsControlsCard(
                            settings: _settings,
                            onChanged: _saveSettings,
                            audio: widget.audio,
                          ),
                          const SizedBox(height: 12),
                          const SettingsDeveloperCard(),
                          const SizedBox(height: 12),
                          resetCard,
                        ],
                      );
                    }

                    return SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              children: [
                                SettingsProfileCard(
                                  controller: _nameCtrl,
                                  validationError: _nameValidationError,
                                  onChanged: _validateName,
                                  onSave: _saveName,
                                  audio: widget.audio,
                                ),
                                const SizedBox(height: 12),
                                SettingsAudioCard(
                                  settings: _settings,
                                  onChanged: _saveSettings,
                                  audio: widget.audio,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              children: [
                                SettingsControlsCard(
                                  settings: _settings,
                                  onChanged: _saveSettings,
                                  audio: widget.audio,
                                ),
                                const SizedBox(height: 12),
                                const SettingsDeveloperCard(),
                                const SizedBox(height: 12),
                                resetCard,
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
