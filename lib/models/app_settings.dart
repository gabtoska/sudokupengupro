import 'difficulty.dart';

class AppSettings {
  final bool isDarkMode;
  final bool soundEnabled;
  final bool musicEnabled;
  final bool hapticsEnabled;
  final double soundVolume;
  final double musicVolume;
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
      defaultDifficulty: defaultDifficulty ?? this.defaultDifficulty,
      mistakeLimit: mistakeLimit ?? this.mistakeLimit,
      highlightSameNumbers: highlightSameNumbers ?? this.highlightSameNumbers,
      highlightPeers: highlightPeers ?? this.highlightPeers,
      showTimer: showTimer ?? this.showTimer,
      autoValidate: autoValidate ?? this.autoValidate,
      hasCompletedOnboarding: hasCompletedOnboarding ?? this.hasCompletedOnboarding,
    );
  }

  Map<String, dynamic> toJson() => {
        'isDarkMode': isDarkMode,
        'soundEnabled': soundEnabled,
        'musicEnabled': musicEnabled,
        'hapticsEnabled': hapticsEnabled,
        'soundVolume': soundVolume,
        'musicVolume': musicVolume,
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
        defaultDifficulty:
            Difficulty.fromString(json['defaultDifficulty'] as String? ?? 'easy'),
        mistakeLimit: json['mistakeLimit'] as int? ?? 3,
        highlightSameNumbers: json['highlightSameNumbers'] as bool? ?? true,
        highlightPeers: json['highlightPeers'] as bool? ?? true,
        showTimer: json['showTimer'] as bool? ?? true,
        autoValidate: json['autoValidate'] as bool? ?? true,
        hasCompletedOnboarding: json['hasCompletedOnboarding'] as bool? ?? false,
      );
}
