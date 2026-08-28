/// Approximate age-band defaults for feeding interval, wake window, and
/// daily sleep. **Not medical advice** — typical published ranges, rounded
/// for a simple local estimate.
class AgeBand {
  const AgeBand({
    required this.id,
    required this.minDays,
    this.maxDays,
    required this.feedingInterval,
    required this.wakeInterval,
    required this.dailySleep,
  });

  final String id;

  /// Inclusive lower bound, chronological or corrected days.
  final int minDays;

  /// Exclusive upper bound; null means no upper limit.
  final int? maxDays;
  final Duration feedingInterval;
  final Duration wakeInterval;
  final Duration dailySleep;

  bool contains(int days) {
    if (days < minDays) return false;
    final max = maxDays;
    if (max == null) return true;
    return days < max;
  }
}

class AgeBands {
  AgeBands._();

  /// Days are chronological, or corrected when the baby is preterm.
  ///
  /// Feeding intervals: typical time between feeds.
  /// Wake intervals: typical time awake before the next sleep.
  /// Daily sleep: typical total sleep in 24h (naps + night).
  static const List<AgeBand> all = [
    AgeBand(
      id: '0-1m',
      minDays: 0,
      maxDays: 30,
      feedingInterval: Duration(hours: 2, minutes: 30),
      wakeInterval: Duration(hours: 1),
      dailySleep: Duration(hours: 16),
    ),
    AgeBand(
      id: '1-2m',
      minDays: 30,
      maxDays: 60,
      feedingInterval: Duration(hours: 3),
      wakeInterval: Duration(hours: 1, minutes: 15),
      dailySleep: Duration(hours: 15),
    ),
    AgeBand(
      id: '2-4m',
      minDays: 60,
      maxDays: 120,
      feedingInterval: Duration(hours: 3, minutes: 30),
      wakeInterval: Duration(hours: 1, minutes: 45),
      dailySleep: Duration(hours: 14),
    ),
    AgeBand(
      id: '4-6m',
      minDays: 120,
      maxDays: 180,
      feedingInterval: Duration(hours: 4),
      wakeInterval: Duration(hours: 2),
      dailySleep: Duration(hours: 13, minutes: 30),
    ),
    AgeBand(
      id: '6-9m',
      minDays: 180,
      maxDays: 270,
      feedingInterval: Duration(hours: 4),
      wakeInterval: Duration(hours: 2, minutes: 30),
      dailySleep: Duration(hours: 13),
    ),
    AgeBand(
      id: '9-12m',
      minDays: 270,
      maxDays: 365,
      feedingInterval: Duration(hours: 4, minutes: 30),
      wakeInterval: Duration(hours: 3),
      dailySleep: Duration(hours: 13),
    ),
    AgeBand(
      id: '12-18m',
      minDays: 365,
      maxDays: 548,
      feedingInterval: Duration(hours: 5),
      wakeInterval: Duration(hours: 4),
      dailySleep: Duration(hours: 12, minutes: 30),
    ),
    AgeBand(
      id: '18-24m',
      minDays: 548,
      maxDays: 730,
      feedingInterval: Duration(hours: 5),
      wakeInterval: Duration(hours: 4, minutes: 30),
      dailySleep: Duration(hours: 12),
    ),
    AgeBand(
      id: '24m+',
      minDays: 730,
      feedingInterval: Duration(hours: 5, minutes: 30),
      wakeInterval: Duration(hours: 5),
      dailySleep: Duration(hours: 11, minutes: 30),
    ),
  ];

  static AgeBand forDays(int days) {
    final clamped = days < 0 ? 0 : days;
    for (final band in all) {
      if (band.contains(clamped)) return band;
    }
    return all.last;
  }
}
