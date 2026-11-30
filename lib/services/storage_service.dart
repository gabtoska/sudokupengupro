import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_settings.dart';
import '../models/game_stats.dart';
import '../models/saved_game.dart';

class StorageService {
  static const _keySettings = 'app_settings';
  static const _keyCurrentGame = 'current_game';
  static const _keyGameStats = 'game_stats';
  static const _keyLosses = 'game_losses';
  static const _keyDailyCompleted = 'daily_completed';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Settings
  AppSettings loadSettings() {
    final json = _prefs.getString(_keySettings);
    if (json == null) return const AppSettings();
    try {
      return AppSettings.fromJson(jsonDecode(json) as Map<String, dynamic>);
    } catch (_) {
      return const AppSettings();
    }
  }

  Future<void> saveSettings(AppSettings settings) async {
    await _prefs.setString(_keySettings, jsonEncode(settings.toJson()));
  }

  // Current game
  SavedGame? loadCurrentGame() {
    final json = _prefs.getString(_keyCurrentGame);
    if (json == null) return null;
    try {
      return SavedGame.fromJson(jsonDecode(json) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveCurrentGame(SavedGame game) async {
    await _prefs.setString(_keyCurrentGame, jsonEncode(game.toJson()));
  }

  Future<void> clearCurrentGame() async {
    await _prefs.remove(_keyCurrentGame);
  }

  // Game stats
  List<GameStats> loadAllStats() {
    final json = _prefs.getString(_keyGameStats);
    if (json == null) return [];
    try {
      final list = jsonDecode(json) as List;
      return list
          .map((e) => GameStats.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveAllStats(List<GameStats> stats) async {
    await _prefs.setString(
      _keyGameStats,
      jsonEncode(stats.map((s) => s.toJson()).toList()),
    );
  }

  int get losses => _prefs.getInt(_keyLosses) ?? 0;

  Future<void> setLosses(int value) => _prefs.setInt(_keyLosses, value);

  Future<void> clearAllStats() async {
    await _prefs.remove(_keyGameStats);
    await _prefs.remove(_keyLosses);
  }

  // Daily challenge
  bool isDailyCompleted(String dateKey) {
    return _prefs.getBool('$_keyDailyCompleted$dateKey') ?? false;
  }

  Future<void> setDailyCompleted(String dateKey, bool completed) async {
    await _prefs.setBool('$_keyDailyCompleted$dateKey', completed);
  }
}
