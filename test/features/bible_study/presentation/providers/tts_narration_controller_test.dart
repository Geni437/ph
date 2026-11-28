import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/features/bible_study/presentation/providers/tts_narration_controller.dart';
import 'package:kingdom_platform/features/bible_study/presentation/providers/tts_narration_state.dart';

import '../../fakes/fake_tts_engine.dart';

void main() {
  late FakeTtsEngine engine;
  late ProviderContainer container;

  setUp(() {
    engine = FakeTtsEngine();
    container = ProviderContainer(
      overrides: [ttsEngineProvider.overrideWithValue(engine)],
    );
    addTearDown(container.dispose);
  });

  test('start() speaks the first segment', () {
    container
        .read(ttsNarrationControllerProvider.notifier)
        .start(['Verse one.', 'Verse two.']);

    expect(engine.spokenTexts, ['Verse one.']);
    final state = container.read(ttsNarrationControllerProvider);
    expect(state.status, TtsPlaybackStatus.speaking);
    expect(state.currentSegmentIndex, 0);
  });

  test('completing a segment advances to and speaks the next one', () {
    container
        .read(ttsNarrationControllerProvider.notifier)
        .start(['Verse one.', 'Verse two.']);

    engine.completeSpeaking();

    expect(engine.spokenTexts, ['Verse one.', 'Verse two.']);
    expect(
      container.read(ttsNarrationControllerProvider).currentSegmentIndex,
      1,
    );
  });

  test('completing the last segment returns to idle', () {
    container
        .read(ttsNarrationControllerProvider.notifier)
        .start(['Only verse.']);

    engine.completeSpeaking();

    final state = container.read(ttsNarrationControllerProvider);
    expect(state.status, TtsPlaybackStatus.idle);
    expect(state.currentSegmentIndex, 0);
  });

  test('pause() stops the engine and marks state paused', () async {
    final notifier = container.read(ttsNarrationControllerProvider.notifier);
    notifier.start(['Verse one.']);

    await notifier.pause();

    expect(engine.stopCount, 1);
    expect(
      container.read(ttsNarrationControllerProvider).status,
      TtsPlaybackStatus.paused,
    );
  });

  test('resume() re-speaks the current segment', () async {
    final notifier = container.read(ttsNarrationControllerProvider.notifier);
    notifier.start(['Verse one.', 'Verse two.']);
    engine.completeSpeaking();
    await notifier.pause();

    notifier.resume();

    expect(engine.spokenTexts, ['Verse one.', 'Verse two.', 'Verse two.']);
    expect(
      container.read(ttsNarrationControllerProvider).status,
      TtsPlaybackStatus.speaking,
    );
  });

  test('stop() resets state entirely', () async {
    final notifier = container.read(ttsNarrationControllerProvider.notifier);
    notifier.start(['Verse one.']);

    await notifier.stop();

    expect(engine.stopCount, 1);
    expect(container.read(ttsNarrationControllerProvider), const TtsNarrationState());
  });

  test('setRate() updates state and forwards to the engine', () async {
    final notifier = container.read(ttsNarrationControllerProvider.notifier);

    await notifier.setRate(1.25);

    expect(engine.lastRate, 1.25);
    expect(container.read(ttsNarrationControllerProvider).rate, 1.25);
  });
}
