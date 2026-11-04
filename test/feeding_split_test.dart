import 'package:cerebro/models/feeding.dart';
import 'package:cerebro/utils/feeding_split.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Feeding feed({
    required String id,
    required FeedingKind kind,
    BreastSide side = BreastSide.none,
    int durationSeconds = 0,
    int? quantityMl,
  }) {
    return Feeding(
      id: id,
      kind: kind,
      side: side,
      durationSeconds: durationSeconds,
      quantityMl: quantityMl,
      at: DateTime(2026, 3, 1, 8),
    );
  }

  test('counts recorded kind only and does not guess from ml or duration', () {
    final split = splitFeedings([
      feed(
        id: 'breast-with-ml',
        kind: FeedingKind.breast,
        side: BreastSide.left,
        durationSeconds: 600,
        quantityMl: 90,
      ),
      feed(
        id: 'breast-short',
        kind: FeedingKind.breast,
        side: BreastSide.both,
        durationSeconds: 90,
      ),
      feed(
        id: 'bottle-with-duration',
        kind: FeedingKind.bottle,
        durationSeconds: 999,
        quantityMl: 120,
      ),
      feed(
        id: 'bottle-blank-ml',
        kind: FeedingKind.bottle,
        durationSeconds: 300,
      ),
      feed(
        id: 'bottle-zero-ml',
        kind: FeedingKind.bottle,
        quantityMl: 0,
      ),
    ]);

    expect(split.count, 5);
    expect(split.breastCount, 2);
    expect(split.breastDurationSeconds, 690);
    expect(split.breastMinutes, 11);
    expect(split.bottleCount, 3);
    expect(split.bottleMl, 120);
  });

  test('ignores non-positive breast duration', () {
    final split = splitFeedings([
      feed(id: 'zero', kind: FeedingKind.breast, durationSeconds: 0),
      feed(id: 'neg', kind: FeedingKind.breast, durationSeconds: -30),
    ]);
    expect(split.breastCount, 2);
    expect(split.breastMinutes, 0);
    expect(split.bottleCount, 0);
  });

  test('history label uses kind, side, or recorded ml', () {
    final breast = feedingHistoryLabel(
      feed(
        id: 'b',
        kind: FeedingKind.breast,
        side: BreastSide.right,
        quantityMl: 150,
        durationSeconds: 600,
      ),
    );
    expect(breast.kind, FeedingKind.breast);
    expect(breast.side, BreastSide.right);
    expect(breast.milliliters, isNull);

    final unknownSide = feedingHistoryLabel(
      feed(id: 'n', kind: FeedingKind.breast, side: BreastSide.none),
    );
    expect(unknownSide.kind, FeedingKind.breast);
    expect(unknownSide.side, isNull);

    final bottle = feedingHistoryLabel(
      feed(
        id: 'bot',
        kind: FeedingKind.bottle,
        side: BreastSide.left,
        quantityMl: 120,
        durationSeconds: 400,
      ),
    );
    expect(bottle.kind, FeedingKind.bottle);
    expect(bottle.side, isNull);
    expect(bottle.milliliters, 120);

    final blankBottle = feedingHistoryLabel(
      feed(id: 'blank', kind: FeedingKind.bottle),
    );
    expect(blankBottle.kind, FeedingKind.bottle);
    expect(blankBottle.milliliters, isNull);

    final soup = feedingHistoryLabel(
      feed(
        id: 'soup',
        kind: FeedingKind.soup,
        quantityMl: 160,
        durationSeconds: 600,
      ),
    );
    expect(soup.kind, FeedingKind.soup);
    expect(soup.milliliters, 160);
    expect(soup.side, isNull);

    final soupSplit = splitFeedings([
      feed(id: 's', kind: FeedingKind.soup, quantityMl: 150),
      feed(id: 'b', kind: FeedingKind.bottle, quantityMl: 90),
    ]);
    expect(soupSplit.soupCount, 1);
    expect(soupSplit.soupMl, 150);
    expect(soupSplit.bottleMl, 90);
    expect(soupSplit.breastCount, 0);

    final fruit = feedingHistoryLabel(
      feed(id: 'fruit', kind: FeedingKind.fruit, quantityMl: 2),
    );
    expect(fruit.kind, FeedingKind.fruit);
    expect(fruit.pieces, 2);
    expect(fruit.milliliters, isNull);

    final fruitSplit = splitFeedings([
      feed(id: 'f', kind: FeedingKind.fruit, quantityMl: 2),
      feed(id: 'bottle-ml', kind: FeedingKind.bottle, quantityMl: 40),
    ]);
    expect(fruitSplit.fruitCount, 1);
    expect(fruitSplit.fruitPieces, 2);
    expect(fruitSplit.bottleMl, 40);
    expect(fruitSplit.soupCount, 0);
  });
}
