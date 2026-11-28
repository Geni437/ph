import 'package:flutter_tts/flutter_tts.dart';

import '../../domain/entities/tts_engine.dart';

/// Real [TtsEngine], wrapping the native-per-platform `flutter_tts`
/// plugin (iOS `AVSpeechSynthesizer` / Android `TextToSpeech`) — no
/// server cost, works fully offline.
class FlutterTtsEngine implements TtsEngine {
  FlutterTtsEngine() : _tts = FlutterTts();

  final FlutterTts _tts;

  @override
  Future<void> speak(String text) => _tts.speak(text);

  @override
  Future<void> stop() => _tts.stop();

  @override
  Future<void> setSpeechRate(double rate) => _tts.setSpeechRate(rate);

  @override
  void setOnComplete(void Function() onComplete) {
    _tts.setCompletionHandler(onComplete);
  }

  @override
  void setOnError(void Function(String message) onError) {
    _tts.setErrorHandler((dynamic message) => onError(message.toString()));
  }
}
