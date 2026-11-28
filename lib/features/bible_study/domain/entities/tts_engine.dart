/// Thin seam over `flutter_tts` — lets `TtsNarrationController`'s
/// segment-advancement logic be unit-tested with a fake, without a real
/// platform TTS plugin.
abstract class TtsEngine {
  Future<void> speak(String text);
  Future<void> stop();
  Future<void> setSpeechRate(double rate);

  /// Fires once the current [speak] finishes on its own (not from [stop]).
  void setOnComplete(void Function() onComplete);

  void setOnError(void Function(String message) onError);
}
