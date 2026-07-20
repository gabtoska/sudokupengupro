import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_settings.dart';
import '../models/game_stats.dart';
import '../models/sudoku_puzzle.dart';

class StorageService {
  static const _keySettings = 'app_settings';
  static const _keyCurrentGame = 'current_game';
  static const _keyGameStats = 'game_stats';
  static const _keyLastDailyDate = 'last_daily_date';
  static const _keyDailyCompleted = 'daily_completed';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Settings
  AppSettings loadSettings() {
    final json = _prefs.getString(_keySettings);
    if (json == null) return const AppSettings();
    return AppSettings.fromJson(jsonDecode(json) as Map<String, dynamic>);
  }

  Future<void> saveSettings(AppSettings settings) async {
    await _prefs.setString(_keySettings, jsonEncode(settings.toJson()));
  }

  // Current game
  SudokuPuzzle? loadCurrentGame() {
    final json = _prefs.getString(_keyCurrentGame);
    if (json == null) return null;
    try {
      return SudokuPuzzle.fromJsonString(json);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveCurrentGame(SudokuPuzzle puzzle) async {
    await _prefs.setString(_keyCurrentGame, puzzle.toJsonString());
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

  Future<void> addGameStats(GameStats stats) async {
    final all = loadAllStats();
    all.add(stats);
    await _prefs.setString(
      _keyGameStats,
      jsonEncode(all.map((s) => s.toJson()).toList()),
    );
  }

  Future<void> clearAllStats() async {
    await _prefs.remove(_keyGameStats);
  }

  // Daily challenge
  String? getLastDailyDate() => _prefs.getString(_keyLastDailyDate);

  Future<void> setLastDailyDate(String date) async {
    await _prefs.setString(_keyLastDailyDate, date);
  }

  bool isDailyCompleted(String dateKey) {
    return _prefs.getBool('$_keyDailyCompleted$dateKey') ?? false;
  }

  Future<void> setDailyCompleted(String dateKey, bool completed) async {
    await _prefs.setBool('$_keyDailyCompleted$dateKey', completed);
  }
}
