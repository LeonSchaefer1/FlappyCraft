import 'package:shared_preferences/shared_preferences.dart';

/// Manages score and highscore persistence
class ScoreManager {
  static const String _highscoreKey = 'flappycraft_highscore';
  
  int _score = 0;
  int _highscore = 0;
  
  /// Current score
  int get score => _score;
  
  /// All-time highscore
  int get highscore => _highscore;
  
  /// Whether current score is a new highscore
  bool get isNewHighscore => _score > _highscore;
  
  /// Load highscore from storage
  Future<void> loadHighscore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _highscore = prefs.getInt(_highscoreKey) ?? 0;
    } catch (e) {
      _highscore = 0;
    }
  }
  
  /// Save highscore to storage
  Future<void> saveHighscore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_highscoreKey, _highscore);
    } catch (e) {
      // Ignore save errors
    }
  }
  
  /// Reset score for new game
  void resetScore() {
    _score = 0;
  }
  
  /// Add one point
  void addScore() {
    _score++;
  }
  
  /// Check and update highscore if needed
  Future<void> checkHighscore() async {
    if (_score > _highscore) {
      _highscore = _score;
      await saveHighscore();
    }
  }
}
