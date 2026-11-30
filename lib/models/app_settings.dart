import 'package:flutter/material.dart' show ThemeMode;

import '../theme/app_palette.dart';
import 'difficulty.dart';
import 'music_track.dart';

class AppSettings {
  final ThemeMode themeMode;
  final AppPalette palette;
  final bool reduceMotion;
  final bool soundEnabled;
  final bool musicEnabled;
  final bool hapticsEnabled;
  final double soundVolume;
  final double musicVolume;
  final MusicTrack musicTrack;
  final Difficulty defaultDifficulty;
  final int mistakeLimit;
  final bool highlightSameNumbers;
  final bool highlightPeers;
  final bool showTimer;
  final bool autoValidate;
  final bool autoRemoveNotes;
  final bool digitFirst;
  final bool hasCompletedOnboarding;

  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.palette = AppPalette.glacier,
    this.reduceMotion = false,
    this.soundEnabled = true,
    this.musicEnabled = false,
    this.hapticsEnabled = true,
    this.soundVolume = 0.7,
    this.musicVolume = 0.4,
    this.musicTrack = MusicTrack.chillLoop,
    this.defaultDifficulty = Difficulty.easy,
    this.mistakeLimit = 3,
    this.highlightSameNumbers = true,
    this.highlightPeers = true,
    this.showTimer = true,
    this.autoValidate = true,
    this.autoRemoveNotes = true,
    this.digitFirst = false,
    this.hasCompletedOnboarding = false,
  });

  AppSettings copyWith({
    ThemeMode? themeMode,
    AppPalette? palette,
    bool? reduceMotion,
    bool? soundEnabled,
    bool? musicEnabled,
    bool? hapticsEnabled,
    double? soundVolume,
    double? musicVolume,
    MusicTrack? musicTrack,
    Difficulty? defaultDifficulty,
    int? mistakeLimit,
    bool? highlightSameNumbers,
    bool? highlightPeers,
    bool? showTimer,
    bool? autoValidate,
    bool? autoRemoveNotes,
    bool? digitFirst,
    bool? hasCompletedOnboarding,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      palette: palette ?? this.palette,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      musicEnabled: musicEnabled ?? this.musicEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      soundVolume: soundVolume ?? this.soundVolume,
      musicVolume: musicVolume ?? this.musicVolume,
      musicTrack: musicTrack ?? this.musicTrack,
      defaultDifficulty: defaultDifficulty ?? this.defaultDifficulty,
      mistakeLimit: mistakeLimit ?? this.mistakeLimit,
      highlightSameNumbers: highlightSameNumbers ?? this.highlightSameNumbers,
      highlightPeers: highlightPeers ?? this.highlightPeers,
      showTimer: showTimer ?? this.showTimer,
      autoValidate: autoValidate ?? this.autoValidate,
      autoRemoveNotes: autoRemoveNotes ?? this.autoRemoveNotes,
      digitFirst: digitFirst ?? this.digitFirst,
      hasCompletedOnboarding:
          hasCompletedOnboarding ?? this.hasCompletedOnboarding,
    );
  }

  Map<String, dynamic> toJson() => {
        'themeMode': themeMode.name,
        'palette': palette.name,
        'reduceMotion': reduceMotion,
        'soundEnabled': soundEnabled,
        'musicEnabled': musicEnabled,
        'hapticsEnabled': hapticsEnabled,
        'soundVolume': soundVolume,
        'musicVolume': musicVolume,
        'musicTrack': musicTrack.name,
        'defaultDifficulty': defaultDifficulty.name,
        'mistakeLimit': mistakeLimit,
        'highlightSameNumbers': highlightSameNumbers,
        'highlightPeers': highlightPeers,
        'showTimer': showTimer,
        'autoValidate': autoValidate,
        'autoRemoveNotes': autoRemoveNotes,
        'digitFirst': digitFirst,
        'hasCompletedOnboarding': hasCompletedOnboarding,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        themeMode: _themeMode(json),
        palette: AppPalette.values.asNameMap()[json['palette']] ??
            AppPalette.glacier,
        reduceMotion: json['reduceMotion'] as bool? ?? false,
        soundEnabled: json['soundEnabled'] as bool? ?? true,
        musicEnabled: json['musicEnabled'] as bool? ?? false,
        hapticsEnabled: json['hapticsEnabled'] as bool? ?? true,
        soundVolume: (json['soundVolume'] as num?)?.toDouble() ?? 0.7,
        musicVolume: (json['musicVolume'] as num?)?.toDouble() ?? 0.4,
        musicTrack: MusicTrack.fromName(json['musicTrack']),
        defaultDifficulty: Difficulty.fromString(
            json['defaultDifficulty'] as String? ?? 'easy'),
        mistakeLimit: json['mistakeLimit'] as int? ?? 3,
        highlightSameNumbers: json['highlightSameNumbers'] as bool? ?? true,
        highlightPeers: json['highlightPeers'] as bool? ?? true,
        showTimer: json['showTimer'] as bool? ?? true,
        autoValidate: json['autoValidate'] as bool? ?? true,
        autoRemoveNotes: json['autoRemoveNotes'] as bool? ?? true,
        digitFirst: json['digitFirst'] as bool? ?? false,
        hasCompletedOnboarding: json['hasCompletedOnboarding'] as bool? ?? false,
      );

  static ThemeMode _themeMode(Map<String, dynamic> json) {
    final named = ThemeMode.values.asNameMap()[json['themeMode']];
    if (named != null) return named;
    // Version 1 stored a plain on/off switch; keep the player's choice.
    final dark = json['isDarkMode'] as bool?;
    if (dark == null) return ThemeMode.system;
    return dark ? ThemeMode.dark : ThemeMode.light;
  }
}
