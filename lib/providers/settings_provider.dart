import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/app_settings.dart';
import '../models/difficulty.dart';
import '../services/audio_service.dart';
import '../services/haptics_service.dart';
import '../services/storage_service.dart';

final storageServiceProvider = Provider<StorageService>((ref) {
  throw UnimplementedError(
    'StorageService must be overridden in ProviderScope',
  );
});

final audioServiceProvider = Provider<AudioService>((ref) {
  final service = AudioService();
  ref.onDispose(() => service.dispose());
  return service;
});

final hapticsServiceProvider = Provider<HapticsService>((ref) {
  return HapticsService();
});

class SettingsNotifier extends Notifier<AppSettings> {
  late final StorageService _storage;
  late final AudioService _audio;
  late final HapticsService _haptics;

  @override
  AppSettings build() {
    _storage = ref.read(storageServiceProvider);
    _audio = ref.read(audioServiceProvider);
    _haptics = ref.read(hapticsServiceProvider);
    return _storage.loadSettings();
  }

  Future<void> _persist() async {
    await _storage.saveSettings(state);
  }

  Future<void> toggleDarkMode() async {
    state = state.copyWith(isDarkMode: !state.isDarkMode);
    await _persist();
  }

  Future<void> toggleSound() async {
    state = state.copyWith(soundEnabled: !state.soundEnabled);
    await _audio.updateSettings(soundEnabled: state.soundEnabled);
    await _persist();
  }

  Future<void> toggleMusic() async {
    state = state.copyWith(musicEnabled: !state.musicEnabled);
    await _audio.updateSettings(musicEnabled: state.musicEnabled);
    await _persist();
  }

  Future<void> toggleHaptics() async {
    state = state.copyWith(hapticsEnabled: !state.hapticsEnabled);
    _haptics.setEnabled(state.hapticsEnabled);
    await _persist();
  }

  Future<void> setSoundVolume(double volume) async {
    state = state.copyWith(soundVolume: volume);
    await _audio.updateSettings(soundVolume: volume);
    await _persist();
  }

  Future<void> setMusicVolume(double volume) async {
    state = state.copyWith(musicVolume: volume);
    await _audio.updateSettings(musicVolume: volume);
    await _persist();
  }

  Future<void> setMusicTrack(MusicTrack track) async {
    state = state.copyWith(musicTrack: track);
    await _audio.updateSettings(musicTrack: track);
    await _persist();
  }

  Future<void> setDefaultDifficulty(Difficulty difficulty) async {
    state = state.copyWith(defaultDifficulty: difficulty);
    await _persist();
  }

  Future<void> setMistakeLimit(int limit) async {
    state = state.copyWith(mistakeLimit: limit);
    await _persist();
  }

  Future<void> toggleHighlightSameNumbers() async {
    state = state.copyWith(highlightSameNumbers: !state.highlightSameNumbers);
    await _persist();
  }

  Future<void> toggleHighlightPeers() async {
    state = state.copyWith(highlightPeers: !state.highlightPeers);
    await _persist();
  }

  Future<void> toggleShowTimer() async {
    state = state.copyWith(showTimer: !state.showTimer);
    await _persist();
  }

  Future<void> toggleAutoValidate() async {
    state = state.copyWith(autoValidate: !state.autoValidate);
    await _persist();
  }

  Future<void> completeOnboarding() async {
    state = state.copyWith(hasCompletedOnboarding: true);
    await _persist();
  }

  Future<void> applyAudioSettings() async {
    await _audio.updateSettings(
      soundEnabled: state.soundEnabled,
      musicEnabled: state.musicEnabled,
      soundVolume: state.soundVolume,
      musicVolume: state.musicVolume,
      musicTrack: state.musicTrack,
    );
    _haptics.setEnabled(state.hapticsEnabled);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);
