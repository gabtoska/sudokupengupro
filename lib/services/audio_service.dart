import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class AudioService {
  late final AudioPlayer _sfxPlayer = AudioPlayer();
  late final AudioPlayer _musicPlayer = AudioPlayer();

  bool _soundEnabled = true;
  bool _musicEnabled = false;
  double _soundVolume = 0.7;
  double _musicVolume = 0.4;

  bool get soundEnabled => _soundEnabled;
  bool get musicEnabled => _musicEnabled;
  double get soundVolume => _soundVolume;
  double get musicVolume => _musicVolume;

  Future<void> init() async {
    await _sfxPlayer.setPlayerMode(PlayerMode.lowLatency);
    await _sfxPlayer.setReleaseMode(ReleaseMode.release);
    await _musicPlayer.setPlayerMode(PlayerMode.mediaPlayer);
    await _musicPlayer.setReleaseMode(ReleaseMode.loop);
    await _musicPlayer.setVolume(_musicVolume);
    await _sfxPlayer.setVolume(_soundVolume);
  }

  void updateSettings({
    bool? soundEnabled,
    bool? musicEnabled,
    double? soundVolume,
    double? musicVolume,
  }) {
    if (soundEnabled != null) _soundEnabled = soundEnabled;
    if (musicEnabled != null) {
      _musicEnabled = musicEnabled;
      if (musicEnabled) {
        playBackgroundMusic();
      } else {
        stopBackgroundMusic();
      }
    }
    if (soundVolume != null) {
      _soundVolume = soundVolume;
      _sfxPlayer.setVolume(soundVolume);
    }
    if (musicVolume != null) {
      _musicVolume = musicVolume;
      _musicPlayer.setVolume(musicVolume);
    }
  }

  Future<void> playTap() async {
    if (!_soundEnabled) return;
    try {
      await _sfxPlayer.stop();
      await _sfxPlayer.play(AssetSource('audio/tap.wav'));
    } catch (e) {
      debugPrint('AudioService: tap sound failed: $e');
    }
  }

  Future<void> playSuccess() async {
    if (!_soundEnabled) return;
    try {
      await _sfxPlayer.stop();
      await _sfxPlayer.play(AssetSource('audio/success.wav'));
    } catch (e) {
      debugPrint('AudioService: success sound failed: $e');
    }
  }

  Future<void> playError() async {
    if (!_soundEnabled) return;
    try {
      await _sfxPlayer.stop();
      await _sfxPlayer.play(AssetSource('audio/error.wav'));
    } catch (e) {
      debugPrint('AudioService: error sound failed: $e');
    }
  }

  Future<void> playWin() async {
    if (!_soundEnabled) return;
    try {
      await _sfxPlayer.stop();
      await _sfxPlayer.play(AssetSource('audio/win.wav'));
    } catch (e) {
      debugPrint('AudioService: win sound failed: $e');
    }
  }

  Future<void> playBackgroundMusic() async {
    if (!_musicEnabled) return;
    try {
      await _musicPlayer.stop();
      await _musicPlayer.play(AssetSource('audio/background_loop.wav'));
    } catch (e) {
      debugPrint('AudioService: background music failed: $e');
    }
  }

  Future<void> stopBackgroundMusic() async {
    try {
      await _musicPlayer.stop();
    } catch (e) {
      debugPrint('AudioService: stop music failed: $e');
    }
  }

  /// Silences music while the app is in the background.
  Future<void> suspend() async {
    if (!_musicEnabled) return;
    try {
      await _musicPlayer.pause();
    } catch (_) {}
  }

  Future<void> unsuspend() async {
    if (!_musicEnabled) return;
    try {
      await _musicPlayer.resume();
    } catch (_) {}
  }

  Future<void> dispose() async {
    await _sfxPlayer.dispose();
    await _musicPlayer.dispose();
  }
}
