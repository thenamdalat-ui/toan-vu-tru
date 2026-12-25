import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

class SoundService {
  SoundService._();
  static final SoundService instance = SoundService._();

  final AudioPlayer _fxPlayer = AudioPlayer();
  final FlutterTts _tts = FlutterTts();

  bool soundEnabled = true;
  bool voiceEnabled = true;
  bool _initialized = false;
  bool _ttsAvailable = false;
  String? _activeVoiceLocale;

  bool get ttsAvailable => _ttsAvailable;
  String? get activeVoiceLocale => _activeVoiceLocale;

  Future<void> init({
    required bool soundEnabled,
    required bool voiceEnabled,
  }) async {
    this.soundEnabled = soundEnabled;
    this.voiceEnabled = voiceEnabled;
    if (_initialized) return;
    _initialized = true;

    try {
      await _fxPlayer.setReleaseMode(ReleaseMode.stop);
      await _fxPlayer.setVolume(0.85);
    } catch (e) {
      debugPrint('AudioPlayer init skipped: $e');
    }

    try {
      await _tts.setVolume(1.0);
      await _tts.setSpeechRate(0.46);
      await _tts.setPitch(1.08);
      final isVi = await _tts.isLanguageAvailable('vi-VN');
      if (isVi == true || isVi == 1) {
        await _tts.setLanguage('vi-VN');
        _ttsAvailable = true;
        _activeVoiceLocale = 'vi-VN';
      } else {
        final isViShort = await _tts.isLanguageAvailable('vi');
        if (isViShort == true || isViShort == 1) {
          await _tts.setLanguage('vi');
          _ttsAvailable = true;
          _activeVoiceLocale = 'vi';
        }
      }
      await _tts.awaitSpeakCompletion(false);
    } catch (e) {
      debugPrint('TTS init skipped: $e');
      _ttsAvailable = false;
    }
  }

  Future<void> _playAsset(String fileName) async {
    if (!soundEnabled) return;
    try {
      await _fxPlayer.stop();
      await _fxPlayer.play(AssetSource('sounds/$fileName'));
    } catch (e) {
      debugPrint('Sound play skipped ($fileName): $e');
    }
  }

  Future<void> playTap() => _playAsset('tap.wav');
  Future<void> playCount() => _playAsset('count.wav');
  Future<void> playCorrect() => _playAsset('correct.wav');
  Future<void> playWrong() => _playAsset('wrong.wav');
  Future<void> playWin() => _playAsset('win.wav');

  Future<void> speak(String text, {bool force = false}) async {
    if ((!voiceEnabled && !force) || !_ttsAvailable) return;
    final clean = text
        .replaceAll('+', ' cộng ')
        .replaceAll('-', ' trừ ')
        .replaceAll('=', ' bằng ')
        .replaceAll('>', ' lớn hơn ')
        .replaceAll('<', ' bé hơn ')
        .replaceAll('?', ' mấy ')
        .trim();
    if (clean.isEmpty) return;
    try {
      await _tts.stop();
      await _tts.speak(clean);
    } catch (e) {
      debugPrint('TTS speak skipped: $e');
    }
  }

  Future<void> stopSpeaking() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }

  Future<void> dispose() async {
    try {
      await _tts.stop();
      await _fxPlayer.dispose();
    } catch (_) {}
  }
}
