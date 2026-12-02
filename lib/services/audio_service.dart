import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../domain/models/game_models.dart';

enum BgmTrack { menu, gameplay }

class AudioService {
  static const Duration _audioTimeout = Duration(milliseconds: 800);

  final bool enabled;
  late final AudioPlayer _bgmPlayer;
  late final List<AudioPlayer> _sfxPool;
  int _poolIndex = 0;

  AudioService({this.enabled = true}) {
    if (enabled) {
      _bgmPlayer = AudioPlayer();
      _sfxPool = List.generate(4, (_) => AudioPlayer(), growable: false);
    } else {
      _sfxPool = const [];
    }
  }

  double _bgmVolume = 0.7;
  double _sfxVolume = 0.85;
  bool _hapticEnabled = true;
  bool _muted = false;
  BgmTrack? _currentTrack;
  BgmTrack? _pendingTrack;
  bool _bgmPlaying = false;
  bool _disposed = false;

  double get bgmVolume => _bgmVolume;
  double get sfxVolume => _sfxVolume;
  bool get hapticEnabled => _hapticEnabled;
  bool get isMuted => _muted;

  Future<void> applySettings(AppSettingsDto settings) async {
    _bgmVolume = settings.bgmVolume.clamp(0.0, 1.0);
    _sfxVolume = settings.sfxVolume.clamp(0.0, 1.0);
    _hapticEnabled = settings.hapticEnabled;
    await _syncBgmVolume();
  }

  Future<void> toggleMute() async {
    _muted = !_muted;
    await _syncBgmVolume();
    if (!_muted && !_bgmPlaying && _pendingTrack != null) {
      await unlockAudioOnGesture();
    }
  }

  Future<void> _syncBgmVolume() async {
    if (_disposed || !enabled) return;
    try {
      await _bgmPlayer
          .setVolume(_muted ? 0.0 : _bgmVolume)
          .timeout(_audioTimeout);
    } catch (e) {
      debugPrint('AudioService setVolume skipped: $e');
    }
  }

  Future<void> playBgm(BgmTrack track) async {
    if (_disposed || !enabled) return;
    _pendingTrack = track;
    if (_currentTrack == track && _bgmPlaying) {
      await _syncBgmVolume();
      return;
    }
    final asset = track == BgmTrack.menu
        ? 'audio/bgm_menu.wav'
        : 'audio/bgm_gameplay.wav';
    try {
      await _bgmPlayer.setReleaseMode(ReleaseMode.loop).timeout(_audioTimeout);
      await _bgmPlayer
          .setVolume(_muted ? 0.0 : _bgmVolume)
          .timeout(_audioTimeout);
      await _bgmPlayer.play(AssetSource(asset)).timeout(_audioTimeout);
      _currentTrack = track;
      _bgmPlaying = true;
    } catch (e) {
      _bgmPlaying = false;
      debugPrint('AudioService playBgm($asset) deferred/unavailable: $e');
    }
  }

  /// Retries starting deferred BGM once the browser receives a user gesture.
  Future<void> unlockAudioOnGesture() async {
    if (_disposed || !enabled || _bgmPlaying) return;
    final track = _pendingTrack;
    if (track == null) return;
    unawaited(playBgm(track));
  }

  Future<void> pauseBgm() async {
    if (_disposed || !enabled) return;
    try {
      await _bgmPlayer.pause().timeout(_audioTimeout);
      _bgmPlaying = false;
    } catch (e) {
      debugPrint('AudioService pauseBgm unavailable: $e');
    }
  }

  Future<void> resumeBgm() async {
    if (_disposed || !enabled) return;
    try {
      await _bgmPlayer
          .setVolume(_muted ? 0.0 : _bgmVolume)
          .timeout(_audioTimeout);
      await _bgmPlayer.resume().timeout(_audioTimeout);
      _bgmPlaying = true;
    } catch (e) {
      _bgmPlaying = false;
      debugPrint('AudioService resumeBgm unavailable: $e');
      if (_pendingTrack != null) {
        unawaited(playBgm(_pendingTrack!));
      }
    }
  }

  Future<void> playSfx(String fileName, {bool triggerHaptic = false}) async {
    if (_disposed || !enabled) return;
    if (!_bgmPlaying && _pendingTrack != null) {
      unawaited(unlockAudioOnGesture());
    }
    if (triggerHaptic && _hapticEnabled && !kIsWeb) {
      try {
        await HapticFeedback.lightImpact();
      } catch (e) {
        debugPrint('HapticFeedback skipped: $e');
      }
    }
    if (_muted || _sfxVolume <= 0.01) return;

    final player = _sfxPool[_poolIndex];
    _poolIndex = (_poolIndex + 1) % _sfxPool.length;
    try {
      await player.setReleaseMode(ReleaseMode.stop).timeout(_audioTimeout);
      await player.setVolume(_sfxVolume).timeout(_audioTimeout);
      await player.play(AssetSource('audio/$fileName')).timeout(_audioTimeout);
    } catch (e) {
      debugPrint('AudioService playSfx($fileName) unavailable: $e');
    }
  }

  Future<void> dispose() async {
    _disposed = true;
    if (!enabled) return;
    try {
      await _bgmPlayer.dispose().timeout(_audioTimeout);
      for (final p in _sfxPool) {
        await p.dispose().timeout(_audioTimeout);
      }
    } catch (e) {
      debugPrint('AudioService dispose warning: $e');
    }
  }
}
