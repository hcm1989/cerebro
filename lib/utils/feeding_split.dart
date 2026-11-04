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
    this.fruitCount = 0,
    this.fruitPieces = 0,
  });

  final int count;
  final int breastCount;
  final int breastDurationSeconds;
  final int bottleCount;
  final int bottleMl;
  final int soupCount;
  final int soupMl;
  final int fruitCount;
  final int fruitPieces;

  int get breastMinutes =>
      breastDurationSeconds <= 0 ? 0 : breastDurationSeconds ~/ 60;

  bool get hasData =>
      breastCount > 0 || bottleCount > 0 || soupCount > 0 || fruitCount > 0;
}

FeedingSplit splitFeedings(Iterable<Feeding> feedings) {
  var count = 0;
  var breastCount = 0;
  var breastDurationSeconds = 0;
  var bottleCount = 0;
  var bottleMl = 0;
  var soupCount = 0;
  var soupMl = 0;
  var fruitCount = 0;
  var fruitPieces = 0;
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
      case FeedingKind.fruit:
        fruitCount++;
        final pieces = feeding.quantityMl;
        if (pieces != null && pieces > 0) fruitPieces += pieces;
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
    fruitCount: fruitCount,
    fruitPieces: fruitPieces,
  );
}

/// Title is the recorded kind. Subtitle is the recorded side or millilitres.
class FeedingHistoryLabel {
  const FeedingHistoryLabel({
    required this.kind,
    this.side,
    this.milliliters,
    this.pieces,
    this.note,
  });

  final FeedingKind kind;
  final BreastSide? side;
  final int? milliliters;
  final int? pieces;
  final String? note;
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
    case FeedingKind.fruit:
      final pieces = feeding.quantityMl;
      final note = feeding.notes.trim();
      return FeedingHistoryLabel(
        kind: FeedingKind.fruit,
        pieces: pieces != null && pieces > 0 ? pieces : null,
        note: note.isEmpty ? null : note,
      );
  }
}
