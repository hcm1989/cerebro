import '../models/baby_profile.dart';

/// Nearest tabulated percentile label.
enum PercentilePoint {
  p3,
  p50,
  p97;

  String get label => switch (this) {
    PercentilePoint.p3 => 'P3',
    PercentilePoint.p50 => 'P50',
    PercentilePoint.p97 => 'P97',
  };
}

class PercentileBand {
  const PercentileBand({
    required this.ageMonths,
    required this.p3,
    required this.p50,
    required this.p97,
  });

  final int ageMonths;
  final double p3;
  final double p50;
  final double p97;
}

/// Simplified approximation inspired by WHO Child Growth Standards.
/// NOT medical advice; not the official tables.
class HeightPercentiles {
  static const sampleMonths = [0, 3, 6, 9, 12, 18, 24];

  static PercentilePoint? lookupWeight(
    BabySex sex,
    int ageMonths,
    double kg,
  ) {
    return _nearest(weightBand(sex, ageMonths), kg);
  }

  static PercentilePoint? lookupHeight(
    BabySex sex,
    int ageMonths,
    double cm,
  ) {
    return _nearest(heightBand(sex, ageMonths), cm);
  }

  static PercentileBand? weightBand(BabySex sex, int ageMonths) {
    return _bandFor(sex, ageMonths, _boyWeight, _girlWeight);
  }

  static PercentileBand? heightBand(BabySex sex, int ageMonths) {
    return _bandFor(sex, ageMonths, _boyHeight, _girlHeight);
  }

  static List<PercentileBand> weightTable(BabySex sex) {
    return [
      for (final month in sampleMonths)
        if (weightBand(sex, month) != null) weightBand(sex, month)!,
    ];
  }

  static List<PercentileBand> heightTable(BabySex sex) {
    return [
      for (final month in sampleMonths)
        if (heightBand(sex, month) != null) heightBand(sex, month)!,
    ];
  }
}

PercentilePoint? lookupWeight(BabySex sex, int ageMonths, double kg) {
  return HeightPercentiles.lookupWeight(sex, ageMonths, kg);
}

PercentilePoint? lookupHeight(BabySex sex, int ageMonths, double cm) {
  return HeightPercentiles.lookupHeight(sex, ageMonths, cm);
}

PercentilePoint? _nearest(PercentileBand? band, double value) {
  if (band == null) return null;
  if (value <= 0 || value.isNaN) return null;
  final d3 = (value - band.p3).abs();
  final d50 = (value - band.p50).abs();
  final d97 = (value - band.p97).abs();
  if (d50 <= d3 && d50 <= d97) return PercentilePoint.p50;
  if (d3 <= d97) return PercentilePoint.p3;
  return PercentilePoint.p97;
}

PercentileBand? _bandFor(
  BabySex sex,
  int ageMonths,
  Map<int, _Point> male,
  Map<int, _Point> female,
) {
  final point = switch (sex) {
    BabySex.male => _atMonth(male, ageMonths),
    BabySex.female => _atMonth(female, ageMonths),
    BabySex.unspecified => _average(
      _atMonth(male, ageMonths),
      _atMonth(female, ageMonths),
    ),
  };
  if (point == null) return null;
  return PercentileBand(
    ageMonths: ageMonths,
    p3: point.p3,
    p50: point.p50,
    p97: point.p97,
  );
}

_Point? _average(_Point? a, _Point? b) {
  if (a == null || b == null) return null;
  return _Point(
    (a.p3 + b.p3) / 2,
    (a.p50 + b.p50) / 2,
    (a.p97 + b.p97) / 2,
  );
}

_Point? _atMonth(Map<int, _Point> table, int ageMonths) {
  if (ageMonths < 0 || ageMonths > 24) return null;
  final exact = table[ageMonths];
  if (exact != null) return exact;
  int? lo;
  int? hi;
  for (final month in table.keys) {
    if (month < ageMonths && (lo == null || month > lo)) lo = month;
    if (month > ageMonths && (hi == null || month < hi)) hi = month;
  }
  if (lo == null || hi == null) return null;
  final t = (ageMonths - lo) / (hi - lo);
  final a = table[lo]!;
  final b = table[hi]!;
  return _Point(
    a.p3 + (b.p3 - a.p3) * t,
    a.p50 + (b.p50 - a.p50) * t,
    a.p97 + (b.p97 - a.p97) * t,
  );
}

class _Point {
  const _Point(this.p3, this.p50, this.p97);

  final double p3;
  final double p50;
  final double p97;
}

// Boys, weight-for-age kg. Approximate WHO-inspired values, 0–24 months.
const _boyWeight = <int, _Point>{
  0: _Point(2.5, 3.3, 4.3),
  1: _Point(3.4, 4.5, 5.8),
  2: _Point(4.4, 5.6, 7.0),
  3: _Point(5.1, 6.4, 8.0),
  4: _Point(5.6, 7.0, 8.6),
  5: _Point(6.1, 7.5, 9.2),
  6: _Point(6.4, 7.9, 9.7),
  7: _Point(6.7, 8.3, 10.2),
  8: _Point(7.0, 8.6, 10.5),
  9: _Point(7.2, 8.9, 10.9),
  10: _Point(7.5, 9.2, 11.2),
  11: _Point(7.7, 9.4, 11.5),
  12: _Point(7.8, 9.6, 11.8),
  15: _Point(8.4, 10.3, 12.7),
  18: _Point(8.9, 10.9, 13.5),
  21: _Point(9.3, 11.5, 14.3),
  24: _Point(9.8, 12.2, 15.1),
};

const _girlWeight = <int, _Point>{
  0: _Point(2.4, 3.2, 4.2),
  1: _Point(3.2, 4.2, 5.4),
  2: _Point(4.0, 5.1, 6.5),
  3: _Point(4.6, 5.8, 7.4),
  4: _Point(5.1, 6.4, 8.1),
  5: _Point(5.5, 6.9, 8.7),
  6: _Point(5.8, 7.3, 9.2),
  7: _Point(6.1, 7.6, 9.6),
  8: _Point(6.3, 7.9, 10.0),
  9: _Point(6.6, 8.2, 10.4),
  10: _Point(6.8, 8.5, 10.7),
  11: _Point(7.0, 8.7, 11.0),
  12: _Point(7.1, 8.9, 11.3),
  15: _Point(7.7, 9.6, 12.2),
  18: _Point(8.2, 10.2, 13.0),
  21: _Point(8.7, 10.8, 13.8),
  24: _Point(9.2, 11.5, 14.6),
};

// Boys, length/height-for-age cm. Approximate WHO-inspired values.
const _boyHeight = <int, _Point>{
  0: _Point(46.3, 49.9, 53.4),
  1: _Point(51.1, 54.7, 58.4),
  2: _Point(54.7, 58.4, 62.2),
  3: _Point(57.6, 61.4, 65.3),
  4: _Point(60.0, 63.9, 67.8),
  5: _Point(61.9, 65.9, 69.9),
  6: _Point(63.6, 67.6, 71.6),
  7: _Point(65.1, 69.2, 73.2),
  8: _Point(66.5, 70.6, 74.8),
  9: _Point(67.7, 72.0, 76.2),
  10: _Point(69.0, 73.3, 77.6),
  11: _Point(70.2, 74.5, 78.9),
  12: _Point(71.3, 75.7, 80.2),
  15: _Point(74.4, 79.1, 83.8),
  18: _Point(77.2, 82.3, 87.3),
  21: _Point(79.7, 85.1, 90.4),
  24: _Point(82.1, 87.8, 93.6),
};

const _girlHeight = <int, _Point>{
  0: _Point(45.6, 49.1, 52.7),
  1: _Point(50.0, 53.7, 57.4),
  2: _Point(53.2, 57.1, 60.9),
  3: _Point(55.8, 59.8, 63.8),
  4: _Point(57.8, 62.1, 66.2),
  5: _Point(59.6, 64.0, 68.2),
  6: _Point(61.5, 65.7, 70.0),
  7: _Point(62.9, 67.3, 71.6),
  8: _Point(64.3, 68.7, 73.2),
  9: _Point(65.6, 70.1, 74.7),
  10: _Point(66.8, 71.5, 76.1),
  11: _Point(68.0, 72.8, 77.5),
  12: _Point(69.2, 74.0, 78.9),
  15: _Point(72.4, 77.5, 82.7),
  18: _Point(75.2, 80.7, 86.2),
  21: _Point(77.8, 83.7, 89.6),
  24: _Point(80.3, 86.4, 92.5),
};
