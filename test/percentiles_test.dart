import 'package:cerebro/models/baby_profile.dart';
import 'package:cerebro/utils/percentiles.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('6-month boy at P50-ish is not null', () {
    expect(lookupWeight(BabySex.male, 6, 7.9), isNotNull);
    expect(lookupHeight(BabySex.male, 6, 67.6), isNotNull);
  });

  test('6-month boy exact table values map to P50', () {
    expect(lookupWeight(BabySex.male, 6, 7.9), PercentilePoint.p50);
    expect(lookupHeight(BabySex.male, 6, 67.6), PercentilePoint.p50);
  });

  test('nearest label prefers P3 or P97 at the edges', () {
    expect(lookupWeight(BabySex.male, 6, 6.4), PercentilePoint.p3);
    expect(lookupWeight(BabySex.male, 6, 9.7), PercentilePoint.p97);
    expect(lookupHeight(BabySex.female, 6, 61.5), PercentilePoint.p3);
    expect(lookupHeight(BabySex.female, 6, 70.0), PercentilePoint.p97);
  });

  test('age outside 0-24 months returns null', () {
    expect(lookupWeight(BabySex.male, -1, 7.9), isNull);
    expect(lookupWeight(BabySex.male, 25, 12), isNull);
    expect(lookupHeight(BabySex.female, 36, 90), isNull);
  });

  test('non-positive measurements return null', () {
    expect(lookupWeight(BabySex.male, 6, 0), isNull);
    expect(lookupHeight(BabySex.male, 6, -1), isNull);
  });

  test('unspecified sex averages male and female P50', () {
    expect(lookupWeight(BabySex.unspecified, 6, 7.6), PercentilePoint.p50);
    expect(lookupHeight(BabySex.unspecified, 6, 66.65), PercentilePoint.p50);
  });

  test('HeightPercentiles table covers sample months', () {
    final weights = HeightPercentiles.weightTable(BabySex.male);
    final heights = HeightPercentiles.heightTable(BabySex.female);
    expect(
      weights.map((row) => row.ageMonths).toList(),
      HeightPercentiles.sampleMonths,
    );
    expect(
      heights.map((row) => row.ageMonths).toList(),
      HeightPercentiles.sampleMonths,
    );
    expect(weights.first.p3, lessThan(weights.first.p50));
    expect(weights.first.p50, lessThan(weights.first.p97));
  });
}
