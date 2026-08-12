enum PrayerRequestStatus {
  received,
  praying,
  answered;

  static PrayerRequestStatus fromRaw(String raw) => switch (raw) {
    'praying' => PrayerRequestStatus.praying,
    'answered' => PrayerRequestStatus.answered,
    _ => PrayerRequestStatus.received,
  };

  String get raw => switch (this) {
    PrayerRequestStatus.received => 'received',
    PrayerRequestStatus.praying => 'praying',
    PrayerRequestStatus.answered => 'answered',
  };
}
