enum DreamMood {
  peaceful,
  unsettling,
  confusing,
  joyful,
  other;

  static DreamMood fromRaw(String raw) => switch (raw) {
    'peaceful' => DreamMood.peaceful,
    'unsettling' => DreamMood.unsettling,
    'confusing' => DreamMood.confusing,
    'joyful' => DreamMood.joyful,
    _ => DreamMood.other,
  };

  String get raw => switch (this) {
    DreamMood.peaceful => 'peaceful',
    DreamMood.unsettling => 'unsettling',
    DreamMood.confusing => 'confusing',
    DreamMood.joyful => 'joyful',
    DreamMood.other => 'other',
  };

  String get label => switch (this) {
    DreamMood.peaceful => 'Peaceful',
    DreamMood.unsettling => 'Unsettling',
    DreamMood.confusing => 'Confusing',
    DreamMood.joyful => 'Joyful',
    DreamMood.other => 'Other',
  };
}
