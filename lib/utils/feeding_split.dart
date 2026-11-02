import '../models/feeding.dart';

/// Totals for feeds whose kind was recorded. Breast millilitres and bottle
/// duration are ignored, so a missing field is never used to guess the kind.
class FeedingSplit {
  const FeedingSplit({
    required this.count,
    required this.breastCount,
    required this.breastDurationSeconds,
    required this.bottleCount,
    required this.bottleMl,
    this.soupCount = 0,
    this.soupMl = 0,
  });

  final int count;
  final int breastCount;
  final int breastDurationSeconds;
  final int bottleCount;
  final int bottleMl;
  final int soupCount;
  final int soupMl;

  int get breastMinutes =>
      breastDurationSeconds <= 0 ? 0 : breastDurationSeconds ~/ 60;

  bool get hasData => breastCount > 0 || bottleCount > 0 || soupCount > 0;
}

FeedingSplit splitFeedings(Iterable<Feeding> feedings) {
  var count = 0;
  var breastCount = 0;
  var breastDurationSeconds = 0;
  var bottleCount = 0;
  var bottleMl = 0;
  var soupCount = 0;
  var soupMl = 0;
  for (final feeding in feedings) {
    count++;
    switch (feeding.kind) {
      case FeedingKind.breast:
        breastCount++;
        final seconds = feeding.durationSeconds;
        if (seconds > 0) breastDurationSeconds += seconds;
      case FeedingKind.bottle:
        bottleCount++;
        bottleMl += feeding.formulaMl;
      case FeedingKind.soup:
        soupCount++;
        final ml = feeding.quantityMl;
        if (ml != null && ml > 0) soupMl += ml;
    }
  }
  return FeedingSplit(
    count: count,
    breastCount: breastCount,
    breastDurationSeconds: breastDurationSeconds,
    bottleCount: bottleCount,
    bottleMl: bottleMl,
    soupCount: soupCount,
    soupMl: soupMl,
  );
}

/// Title is the recorded kind. Subtitle is the recorded side or millilitres.
class FeedingHistoryLabel {
  const FeedingHistoryLabel({
    required this.kind,
    this.side,
    this.milliliters,
  });

  final FeedingKind kind;
  final BreastSide? side;
  final int? milliliters;
}

FeedingHistoryLabel feedingHistoryLabel(Feeding feeding) {
  switch (feeding.kind) {
    case FeedingKind.breast:
      final side = feeding.side;
      return FeedingHistoryLabel(
        kind: FeedingKind.breast,
        side: side == BreastSide.none ? null : side,
      );
    case FeedingKind.bottle:
      final ml = feeding.quantityMl;
      return FeedingHistoryLabel(
        kind: FeedingKind.bottle,
        milliliters: ml != null && ml > 0 ? ml : null,
      );
    case FeedingKind.soup:
      final ml = feeding.quantityMl;
      return FeedingHistoryLabel(
        kind: FeedingKind.soup,
        milliliters: ml != null && ml > 0 ? ml : null,
      );
  }
}
