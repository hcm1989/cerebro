import '../models/timeline_entry.dart';

enum HistoryPlace { home, creche, all }

enum DiaperStockBin { home, creche }

class PlaceCounts {
  const PlaceCounts({required this.home, required this.creche});

  final int home;
  final int creche;

  bool get hasCreche => creche > 0;
}

bool matchesHistoryPlace({
  required bool isCreche,
  required HistoryPlace place,
}) {
  return switch (place) {
    HistoryPlace.all => true,
    HistoryPlace.home => !isCreche,
    HistoryPlace.creche => isCreche,
  };
}

PlaceCounts countCarePlaces(Iterable<bool> crecheFlags) {
  var home = 0;
  var creche = 0;
  for (final isCreche in crecheFlags) {
    if (isCreche) {
      creche++;
    } else {
      home++;
    }
  }
  return PlaceCounts(home: home, creche: creche);
}

/// Care events that can be split between home and daycare.
bool countsInPlaceSplit(TimelineEntry entry) {
  return switch (entry) {
    FeedingTimelineEntry() ||
    SleepTimelineEntry() ||
    DiaperTimelineEntry() ||
    SolidFoodTimelineEntry() ||
    SymptomTimelineEntry() ||
    MedicationTimelineEntry() ||
    CrecheIntakeTimelineEntry() => true,
    _ => false,
  };
}

DiaperStockBin diaperStockBin({required bool creche}) {
  return creche ? DiaperStockBin.creche : DiaperStockBin.home;
}
