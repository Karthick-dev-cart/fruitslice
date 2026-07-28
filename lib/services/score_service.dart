import 'package:shared_preferences/shared_preferences.dart';

class ScoreService {
  ScoreService._();
  static final ScoreService instance = ScoreService._();

  SharedPreferences? _prefs;
  static const _bestScoreKey = 'fruitslice_best_score';

  Future<void> _ensureLoaded() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  Future<int?> getBest() async {
    await _ensureLoaded();
    return _prefs!.getInt(_bestScoreKey);
  }

  Future<bool> saveIfHigher(int value) async {
    await _ensureLoaded();
    final current = _prefs!.getInt(_bestScoreKey);
    if (current == null || value > current) {
      await _prefs!.setInt(_bestScoreKey, value);
      return true;
    }
    return false;
  }
}
