import 'package:kingdom_platform/features/bible_study/domain/entities/tts_engine.dart';

/// Hand-written test double — lets a test drive segment-completion
/// manually via [completeSpeaking] instead of a real platform TTS
/// plugin.
class FakeTtsEngine implements TtsEngine {
  final List<String> spokenTexts = [];
  double? lastRate;
  int stopCount = 0;
  void Function()? _onComplete;
  void Function(String message)? _onError;

  @override
  Future<void> speak(String text) async {
    spokenTexts.add(text);
  }

  @override
  Future<void> stop() async {
    stopCount++;
  }

  @override
  Future<void> setSpeechRate(double rate) async {
    lastRate = rate;
  }

  @override
  void setOnComplete(void Function() onComplete) {
    _onComplete = onComplete;
  }

  @override
  void setOnError(void Function(String message) onError) {
    _onError = onError;
  }

  void completeSpeaking() => _onComplete?.call();

  void raiseError(String message) => _onError?.call(message);
}
