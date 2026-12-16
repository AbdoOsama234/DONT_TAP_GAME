import 'dart:convert';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants.dart';

@singleton
class AppPreferences {
  static const String _isDarkModeKey = 'isDarkMode';
  static const String _langKey = 'lang';
  static const String _isLanguageSelectedKey = 'isLanguageSelected';
  static const String _fontKey = 'font';

  // Game progression & economy keys
  static const String _bestScoreKey = 'best_score';
  static const String _coinsKey = 'total_coins';
  static const String _unlockedLevelKey = 'unlocked_level';
  static const String _completedLevelsKey = 'completed_levels';
  static const String _levelStarsKey = 'level_stars';
  static const String _levelBestScoresKey = 'level_best_scores';

  // Shop keys
  static const String _purchasedSkinsKey = 'purchased_skins';
  static const String _selectedSkinKey = 'selected_skin';
  static const String _purchasedThemesKey = 'purchased_themes';
  static const String _selectedThemeKey = 'selected_theme';
  static const String _purchasedEffectsKey = 'purchased_effects';
  static const String _selectedEffectKey = 'selected_effect';

  // Settings & monetization keys
  static const String _soundEnabledKey = 'sound_enabled';
  static const String _vibrationEnabledKey = 'vibration_enabled';
  static const String _removeAdsPurchasedKey = 'remove_ads_purchased';

  // Daily challenge keys
  static const String _dailyCompletedDateKey = 'daily_completed_date';
  static const String _dailyClaimedDateKey = 'daily_claimed_date';
  static const String _dailyStreakKey = 'daily_streak';

  final SharedPreferences _sharedPreferences;

  AppPreferences(this._sharedPreferences);

  Future<bool> _putData(String key, dynamic value) async {
    if (value is String) return await _sharedPreferences.setString(key, value);
    if (value is int) return await _sharedPreferences.setInt(key, value);
    if (value is bool) return await _sharedPreferences.setBool(key, value);
    if (value is List<String>) {
      return await _sharedPreferences.setStringList(key, value);
    }
    return false;
  }

  dynamic _getData(String key, dynamic def) {
    final value = _sharedPreferences.get(key);
    return value ?? def;
  }

  // Localization & Theme
  String get lang => _getData(_langKey, Constants.defaultLanguage);
  set lang(String value) => _putData(_langKey, value);

  String get font => _getData(
    _fontKey,
    lang == Constants.arLanguage ? Constants.arFont : Constants.enFont,
  );
  set font(String value) => _putData(_fontKey, value);

  bool get isDarkMode => _getData(_isDarkModeKey, true);
  set isDarkMode(bool value) => _putData(_isDarkModeKey, value);

  bool get isLanguageSelected => _getData(_isLanguageSelectedKey, false);
  set isLanguageSelected(bool value) => _putData(_isLanguageSelectedKey, value);

  // Best Score & Coins
  int get bestScore => _getData(_bestScoreKey, 0);
  Future<void> setBestScore(int value) async {
    if (value > bestScore) {
      await _putData(_bestScoreKey, value);
    }
  }

  int get coins => _getData(_coinsKey, 0);
  Future<void> setCoins(int value) async {
    await _putData(_coinsKey, value < 0 ? 0 : value);
  }

  Future<void> addCoins(int amount) async {
    if (amount <= 0) return;
    await setCoins(coins + amount);
  }

  Future<bool> spendCoins(int amount) async {
    if (amount <= 0 || coins < amount) return false;
    await setCoins(coins - amount);
    return true;
  }

  // Levels Progression
  int get unlockedLevel => _getData(_unlockedLevelKey, 1);
  Future<void> setUnlockedLevel(int level) async {
    if (level > unlockedLevel) {
      await _putData(_unlockedLevelKey, level);
    }
  }

  Set<int> get completedLevels {
    final list = _sharedPreferences.getStringList(_completedLevelsKey) ?? [];
    return list.map(int.tryParse).whereType<int>().toSet();
  }

  Future<void> markLevelCompleted(int level) async {
    final current = completedLevels..add(level);
    await _putData(
      _completedLevelsKey,
      current.map((e) => e.toString()).toList(),
    );
  }

  Map<int, int> get levelStars {
    final raw = _sharedPreferences.getString(_levelStarsKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map(
        (key, value) => MapEntry(int.parse(key), (value as num).toInt()),
      );
    } catch (_) {
      return {};
    }
  }

  Future<void> setLevelStars(int level, int stars) async {
    final current = levelStars;
    final prev = current[level] ?? 0;
    if (stars > prev) {
      current[level] = stars;
      final encoded = jsonEncode(
        current.map((k, v) => MapEntry(k.toString(), v)),
      );
      await _putData(_levelStarsKey, encoded);
    }
  }

  Map<int, int> get levelBestScores {
    final raw = _sharedPreferences.getString(_levelBestScoresKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map(
        (key, value) => MapEntry(int.parse(key), (value as num).toInt()),
      );
    } catch (_) {
      return {};
    }
  }

  Future<void> setLevelBestScore(int level, int score) async {
    final current = levelBestScores;
    final prev = current[level] ?? 0;
    if (score > prev) {
      current[level] = score;
      final encoded = jsonEncode(
        current.map((k, v) => MapEntry(k.toString(), v)),
      );
      await _putData(_levelBestScoresKey, encoded);
    }
  }

  // Shop: Button Skins, Themes, Visual Effects
  List<String> get purchasedSkins {
    final list = _sharedPreferences.getStringList(_purchasedSkinsKey);
    if (list == null || list.isEmpty) return ['classic'];
    return list;
  }

  Future<void> addPurchasedSkin(String id) async {
    final list = List<String>.from(purchasedSkins);
    if (!list.contains(id)) {
      list.add(id);
      await _putData(_purchasedSkinsKey, list);
    }
  }

  String get selectedSkin => _getData(_selectedSkinKey, 'classic');
  Future<void> setSelectedSkin(String id) async {
    await _putData(_selectedSkinKey, id);
  }

  List<String> get purchasedThemes {
    final list = _sharedPreferences.getStringList(_purchasedThemesKey);
    if (list == null || list.isEmpty) return ['dark_purple'];
    return list;
  }

  Future<void> addPurchasedTheme(String id) async {
    final list = List<String>.from(purchasedThemes);
    if (!list.contains(id)) {
      list.add(id);
      await _putData(_purchasedThemesKey, list);
    }
  }

  String get selectedTheme => _getData(_selectedThemeKey, 'dark_purple');
  Future<void> setSelectedTheme(String id) async {
    await _putData(_selectedThemeKey, id);
  }

  List<String> get purchasedEffects {
    final list = _sharedPreferences.getStringList(_purchasedEffectsKey);
    if (list == null || list.isEmpty) return ['none'];
    return list;
  }

  Future<void> addPurchasedEffect(String id) async {
    final list = List<String>.from(purchasedEffects);
    if (!list.contains(id)) {
      list.add(id);
      await _putData(_purchasedEffectsKey, list);
    }
  }

  String get selectedEffect => _getData(_selectedEffectKey, 'none');
  Future<void> setSelectedEffect(String id) async {
    await _putData(_selectedEffectKey, id);
  }

  // Settings & Monetization
  bool get soundEnabled => _getData(_soundEnabledKey, true);
  Future<void> setSoundEnabled(bool enabled) async {
    await _putData(_soundEnabledKey, enabled);
  }

  bool get vibrationEnabled => _getData(_vibrationEnabledKey, true);
  Future<void> setVibrationEnabled(bool enabled) async {
    await _putData(_vibrationEnabledKey, enabled);
  }

  bool get removeAdsPurchased => _getData(_removeAdsPurchasedKey, false);
  Future<void> setRemoveAdsPurchased(bool purchased) async {
    await _putData(_removeAdsPurchasedKey, purchased);
  }

  // Daily Challenge
  String get dailyCompletedDate => _getData(_dailyCompletedDateKey, '');
  Future<void> setDailyCompletedDate(String dateKey) async {
    await _putData(_dailyCompletedDateKey, dateKey);
  }

  String get dailyClaimedDate => _getData(_dailyClaimedDateKey, '');
  Future<void> setDailyClaimedDate(String dateKey) async {
    await _putData(_dailyClaimedDateKey, dateKey);
  }

  int get dailyStreak => _getData(_dailyStreakKey, 0);
  Future<void> setDailyStreak(int streak) async {
    await _putData(_dailyStreakKey, streak);
  }
}
