import 'dart:math';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:sudokupengupro/logic/sudoku_generator.dart';
import 'package:sudokupengupro/models/difficulty.dart';
import 'package:sudokupengupro/models/music_track.dart';
import 'package:sudokupengupro/models/sudoku_puzzle.dart';
import 'package:sudokupengupro/providers/settings_provider.dart';
import 'package:sudokupengupro/services/audio_service.dart';
import 'package:sudokupengupro/services/haptics_service.dart';
import 'package:sudokupengupro/services/storage_service.dart';

SudokuPuzzle samplePuzzle([Difficulty d = Difficulty.easy]) =>
    SudokuGenerator.generate(d, random: Random(7));

class SilentAudio extends AudioService {
  @override
  Future<void> playTap() async {}
  @override
  Future<void> playSuccess() async {}
  @override
  Future<void> playError() async {}
  @override
  Future<void> playWin() async {}
  @override
  Future<void> playBackgroundMusic() async {}
  @override
  Future<void> stopBackgroundMusic() async {}
  @override
  Future<void> dispose() async {}
  @override
  Future<void> ensureBackgroundMusic() async {}
  @override
  Future<void> updateSettings({
    bool? soundEnabled,
    bool? musicEnabled,
    double? soundVolume,
    double? musicVolume,
    MusicTrack? musicTrack,
  }) async {}
}

List<Override> testOverrides(StorageService storage) => [
      storageServiceProvider.overrideWithValue(storage),
      audioServiceProvider.overrideWithValue(SilentAudio()),
      hapticsServiceProvider
          .overrideWithValue(HapticsService()..setEnabled(false)),
    ];
