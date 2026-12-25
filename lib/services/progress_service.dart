import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/math_models.dart';

class ProgressService extends ChangeNotifier {
  static const _kTotalStars = 'total_stars';
  static const _kSoundEnabled = 'sound_enabled';
  static const _kVoiceEnabled = 'voice_enabled';
  static const _kAutoRead = 'auto_read';
  static const _kBestStarsPrefix = 'best_stars_';
  static const _kCompletedPrefix = 'completed_';

  SharedPreferences? _prefs;

  int totalStars = 0;
  bool soundEnabled = true;
  bool voiceEnabled = true;
  bool autoRead = true;

  final Map<TopicType, int> bestStars = {};
  final Map<TopicType, int> completedCount = {};

  Future<void> load() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      totalStars = _prefs?.getInt(_kTotalStars) ?? 0;
      soundEnabled = _prefs?.getBool(_kSoundEnabled) ?? true;
      voiceEnabled = _prefs?.getBool(_kVoiceEnabled) ?? true;
      autoRead = _prefs?.getBool(_kAutoRead) ?? true;

      for (final topic in TopicType.values) {
        bestStars[topic] = _prefs?.getInt('$_kBestStarsPrefix${topic.name}') ?? 0;
        completedCount[topic] = _prefs?.getInt('$_kCompletedPrefix${topic.name}') ?? 0;
      }
    } catch (e) {
      debugPrint('Progress load fallback: $e');
    }
    notifyListeners();
  }

  Future<void> setSoundEnabled(bool value) async {
    soundEnabled = value;
    await _prefs?.setBool(_kSoundEnabled, value);
    notifyListeners();
  }

  Future<void> setVoiceEnabled(bool value) async {
    voiceEnabled = value;
    await _prefs?.setBool(_kVoiceEnabled, value);
    notifyListeners();
  }

  Future<void> setAutoRead(bool value) async {
    autoRead = value;
    await _prefs?.setBool(_kAutoRead, value);
    notifyListeners();
  }

  Future<void> recordResult(LessonResult result) async {
    totalStars += result.starsEarned;
    final prevBest = bestStars[result.topic] ?? 0;
    if (result.starsEarned > prevBest) {
      bestStars[result.topic] = result.starsEarned;
      await _prefs?.setInt('$_kBestStarsPrefix${result.topic.name}', result.starsEarned);
    }
    final nextCompleted = (completedCount[result.topic] ?? 0) + 1;
    completedCount[result.topic] = nextCompleted;

    await _prefs?.setInt(_kTotalStars, totalStars);
    await _prefs?.setInt('$_kCompletedPrefix${result.topic.name}', nextCompleted);
    notifyListeners();
  }

  int totalCompleted() =>
      completedCount.values.fold<int>(0, (sum, count) => sum + count);

  Future<void> resetAll() async {
    totalStars = 0;
    for (final topic in TopicType.values) {
      bestStars[topic] = 0;
      completedCount[topic] = 0;
      await _prefs?.remove('$_kBestStarsPrefix${topic.name}');
      await _prefs?.remove('$_kCompletedPrefix${topic.name}');
    }
    await _prefs?.setInt(_kTotalStars, 0);
    notifyListeners();
  }
}
