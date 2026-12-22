import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  static final FlutterTts _tts = FlutterTts();
  static bool _init = false;

  static Future<void> init() async {
    if (_init) return;
    await _tts.setLanguage('tr-TR');
    await _tts.setSpeechRate(0.45);
    await _tts.setPitch(1.1);
    _init = true;
  }

  static Future<void> speak(String text) async {
    await init();
    await _tts.stop();
    await _tts.speak(text);
  }

  static Future<void> speakQuestion(String text, List<String> options) async {
    await init();
    await _tts.stop();
    final opts = options.asMap().entries.map((e) => '${e.key + 1}. ${e.value}').join('. ');
    await _tts.speak('$text. Seçenekler: $opts');
  }

  static Future<void> stop() async => _tts.stop();
}