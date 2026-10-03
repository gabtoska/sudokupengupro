import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../models/app_settings.dart';

class AudioService {
  final AudioPlayer _sfxPlayer = AudioPlayer();
  final AudioPlayer _musicPlayer = AudioPlayer();

  bool _soundEnabled = true;
  bool _musicEnabled = false;
  double _soundVolume = 0.7;
  double _musicVolume = 0.4;
  MusicTrack _musicTrack = MusicTrack.chillLoop;

  bool get soundEnabled => _soundEnabled;
  bool get musicEnabled => _musicEnabled;
  double get soundVolume => _soundVolume;
  double get musicVolume => _musicVolume;
  MusicTrack get musicTrack => _musicTrack;

  Future<void> init() async {
    await _sfxPlayer.setPlayerMode(PlayerMode.lowLatency);
    await _sfxPlayer.setReleaseMode(ReleaseMode.release);
    await _musicPlayer.setPlayerMode(PlayerMode.mediaPlayer);
    await _musicPlayer.setReleaseMode(ReleaseMode.loop);
    await _musicPlayer.setVolume(_musicVolume);
    await _sfxPlayer.setVolume(_soundVolume);
  }

  Future<void> updateSettings({
    bool? soundEnabled,
    bool? musicEnabled,
    double? soundVolume,
    double? musicVolume,
    MusicTrack? musicTrack,
  }) async {
    if (soundEnabled != null) _soundEnabled = soundEnabled;
    if (musicEnabled != null) _musicEnabled = musicEnabled;
    final trackChanged = musicTrack != null && musicTrack != _musicTrack;
    if (musicTrack != null) _musicTrack = musicTrack;
    if (soundVolume != null) {
      _soundVolume = soundVolume;
      await _sfxPlayer.setVolume(soundVolume);
    }
    if (musicVolume != null) {
      _musicVolume = musicVolume;
      await _musicPlayer.setVolume(musicVolume);
    }

    if (musicEnabled == false) {
      await stopBackgroundMusic();
    } else if (_musicEnabled && (musicEnabled == true || trackChanged)) {
      await playBackgroundMusic();
    }
  }

  Future<void> playTap() async {
    if (!_soundEnabled) return;
    try {
      await _sfxPlayer.stop();
      await _sfxPlayer.play(AssetSource('audio/tap.mp3'));
    } catch (e) {
      debugPrint('AudioService: tap sound failed: $e');
    }
  }

  Future<void> playSuccess() async {
    if (!_soundEnabled) return;
    try {
      await _sfxPlayer.stop();
      await _sfxPlayer.play(AssetSource('audio/success.mp3'));
    } catch (e) {
      debugPrint('AudioService: success sound failed: $e');
    }
  }

  Future<void> playError() async {
    if (!_soundEnabled) return;
    try {
      await _sfxPlayer.stop();
      await _sfxPlayer.play(AssetSource('audio/error.mp3'));
    } catch (e) {
      debugPrint('AudioService: error sound failed: $e');
    }
  }

  Future<void> playWin() async {
    if (!_soundEnabled) return;
    try {
      await _sfxPlayer.stop();
      await _sfxPlayer.play(AssetSource('audio/win.mp3'));
    } catch (e) {
      debugPrint('AudioService: win sound failed: $e');
    }
  }

  Future<void> playBackgroundMusic() async {
    if (!_musicEnabled) return;
    try {
      await _musicPlayer.stop();
      await _musicPlayer.play(AssetSource(_musicTrack.assetPath));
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

  Future<void> dispose() async {
    await _sfxPlayer.dispose();
    await _musicPlayer.dispose();
  }
}
