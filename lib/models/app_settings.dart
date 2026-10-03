import 'difficulty.dart';

enum MusicTrack { chillLoop, calmLoop, overworld, magicPuzzle, exploration }

extension MusicTrackDetails on MusicTrack {
  String get title => switch (this) {
    MusicTrack.chillLoop => 'Chill Loop',
    MusicTrack.calmLoop => 'Calm Loop',
    MusicTrack.overworld => 'Overworld',
    MusicTrack.magicPuzzle => 'Magic Puzzle',
    MusicTrack.exploration => 'Exploration',
  };

  String get artist => switch (this) {
    MusicTrack.chillLoop => 'Alex McCulloch',
    MusicTrack.calmLoop => 'wipics',
    MusicTrack.overworld => 'Another Page Studio',
    MusicTrack.magicPuzzle => 'MintoDog',
    MusicTrack.exploration => 'Cleyton Kauffman',
  };

  String get description => switch (this) {
    MusicTrack.chillLoop => 'Soft lo-fi beats',
    MusicTrack.calmLoop => 'Relaxed ambient synth',
    MusicTrack.overworld => 'Light and minimal',
    MusicTrack.magicPuzzle => 'Playful puzzle orchestra',
    MusicTrack.exploration => 'Atmospheric piano and synth',
  };

  String get assetPath => switch (this) {
    MusicTrack.chillLoop => 'audio/chill_loopable.mp3',
    MusicTrack.calmLoop => 'audio/calm_loop.mp3',
    MusicTrack.overworld => 'audio/overworld.mp3',
    MusicTrack.magicPuzzle => 'audio/magic_puzzle.mp3',
    MusicTrack.exploration => 'audio/exploration.mp3',
  };

  static MusicTrack fromName(String? name) {
    for (final track in MusicTrack.values) {
      if (track.name == name) return track;
    }
    return MusicTrack.chillLoop;
  }
}

class AppSettings {
  final bool isDarkMode;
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
  final bool hasCompletedOnboarding;

  const AppSettings({
    this.isDarkMode = false,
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
    this.hasCompletedOnboarding = false,
  });

  AppSettings copyWith({
    bool? isDarkMode,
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
    bool? hasCompletedOnboarding,
  }) {
    return AppSettings(
      isDarkMode: isDarkMode ?? this.isDarkMode,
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
      hasCompletedOnboarding:
          hasCompletedOnboarding ?? this.hasCompletedOnboarding,
    );
  }

  Map<String, dynamic> toJson() => {
    'isDarkMode': isDarkMode,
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
    'hasCompletedOnboarding': hasCompletedOnboarding,
  };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
    isDarkMode: json['isDarkMode'] as bool? ?? false,
    soundEnabled: json['soundEnabled'] as bool? ?? true,
    musicEnabled: json['musicEnabled'] as bool? ?? false,
    hapticsEnabled: json['hapticsEnabled'] as bool? ?? true,
    soundVolume: (json['soundVolume'] as num?)?.toDouble() ?? 0.7,
    musicVolume: (json['musicVolume'] as num?)?.toDouble() ?? 0.4,
    musicTrack: MusicTrackDetails.fromName(json['musicTrack'] as String?),
    defaultDifficulty: Difficulty.fromString(
      json['defaultDifficulty'] as String? ?? 'easy',
    ),
    mistakeLimit: json['mistakeLimit'] as int? ?? 3,
    highlightSameNumbers: json['highlightSameNumbers'] as bool? ?? true,
    highlightPeers: json['highlightPeers'] as bool? ?? true,
    showTimer: json['showTimer'] as bool? ?? true,
    autoValidate: json['autoValidate'] as bool? ?? true,
    hasCompletedOnboarding: json['hasCompletedOnboarding'] as bool? ?? false,
  );
}
