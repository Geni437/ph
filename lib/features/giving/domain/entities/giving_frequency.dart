/// How often a gift repeats. `oneTime` has no `GivingInterval`
/// counterpart on `RecurringGift` since a one-time gift is never a
/// recurring gift row at all — this enum exists purely to drive the
/// giving form/purchase flow's frequency choice before that split
/// happens.
enum GivingFrequency { oneTime, weekly, monthly }
