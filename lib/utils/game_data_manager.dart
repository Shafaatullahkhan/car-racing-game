import 'package:shared_preferences/shared_preferences.dart';

class GameDataManager {
  static final GameDataManager instance = GameDataManager._();
  GameDataManager._();

  SharedPreferences? _prefs;

  static const String _highScoreKey = 'high_score';
  static const String _totalCoinsKey = 'total_coins';
  static const String _totalGamesKey = 'total_games';
  static const String _bestDistanceKey = 'best_distance';
  static const String _unlockedSkinsKey = 'unlocked_skins';
  static const String _selectedSkinKey = 'selected_skin';
  static const String _leaderboardKey = 'leaderboard';

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // ── High Score ──────────────────────────────────────────────────────────────
  Future<int> getHighScore() async {
    await init();
    return _prefs!.getInt(_highScoreKey) ?? 0;
  }

  Future<bool> saveScore(int score) async {
    await init();
    final best = _prefs!.getInt(_highScoreKey) ?? 0;
    final games = (_prefs!.getInt(_totalGamesKey) ?? 0) + 1;
    await _prefs!.setInt(_totalGamesKey, games);

    // Update leaderboard
    final raw = _prefs!.getStringList(_leaderboardKey) ?? [];
    raw.add(score.toString());
    raw.sort((a, b) => int.parse(b).compareTo(int.parse(a)));
    final top10 = raw.take(10).toList();
    await _prefs!.setStringList(_leaderboardKey, top10);

    if (score > best) {
      await _prefs!.setInt(_highScoreKey, score);
      return true;
    }
    return false;
  }

  // ── Distance ────────────────────────────────────────────────────────────────
  Future<int> getBestDistance() async {
    await init();
    return _prefs!.getInt(_bestDistanceKey) ?? 0;
  }

  Future<void> saveBestDistance(int meters) async {
    await init();
    final best = _prefs!.getInt(_bestDistanceKey) ?? 0;
    if (meters > best) await _prefs!.setInt(_bestDistanceKey, meters);
  }

  // ── Coins ───────────────────────────────────────────────────────────────────
  Future<int> getTotalCoins() async {
    await init();
    return _prefs!.getInt(_totalCoinsKey) ?? 0;
  }

  Future<int> addCoins(int amount) async {
    await init();
    final current = _prefs!.getInt(_totalCoinsKey) ?? 0;
    final newTotal = current + amount;
    await _prefs!.setInt(_totalCoinsKey, newTotal);
    return newTotal;
  }

  Future<bool> spendCoins(int amount) async {
    await init();
    final current = _prefs!.getInt(_totalCoinsKey) ?? 0;
    if (current < amount) return false;
    await _prefs!.setInt(_totalCoinsKey, current - amount);
    return true;
  }

  // ── Skins ───────────────────────────────────────────────────────────────────
  Future<List<String>> getUnlockedSkins() async {
    await init();
    return _prefs!.getStringList(_unlockedSkinsKey) ?? ['classic_red'];
  }

  Future<void> unlockSkin(String skinId) async {
    await init();
    final unlocked = await getUnlockedSkins();
    if (!unlocked.contains(skinId)) {
      unlocked.add(skinId);
      await _prefs!.setStringList(_unlockedSkinsKey, unlocked);
    }
  }

  Future<String> getSelectedSkin() async {
    await init();
    return _prefs!.getString(_selectedSkinKey) ?? 'classic_red';
  }

  Future<void> setSelectedSkin(String skinId) async {
    await init();
    await _prefs!.setString(_selectedSkinKey, skinId);
  }

  // ── Stats ───────────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> getAllStats() async {
    await init();
    return {
      'highScore': _prefs!.getInt(_highScoreKey) ?? 0,
      'totalCoins': _prefs!.getInt(_totalCoinsKey) ?? 0,
      'totalGames': _prefs!.getInt(_totalGamesKey) ?? 0,
      'bestDistance': _prefs!.getInt(_bestDistanceKey) ?? 0,
      'leaderboard': (_prefs!.getStringList(_leaderboardKey) ?? [])
          .map(int.parse)
          .toList(),
    };
  }

  Future<void> resetAll() async {
    await init();
    await _prefs!.clear();
  }
}
