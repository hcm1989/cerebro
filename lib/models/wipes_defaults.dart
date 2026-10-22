import 'diaper.dart';

class WipesDefaults {
  const WipesDefaults({
    this.wet = fallbackWet,
    this.dirty = fallbackDirty,
    this.both = fallbackBoth,
  });

  static const fallbackWet = 1;
  static const fallbackDirty = 3;
  static const fallbackBoth = 4;

  final int wet;
  final int dirty;
  final int both;

  int forKind(DiaperKind kind) {
    return switch (kind) {
      DiaperKind.wet => wet,
      DiaperKind.dirty => dirty,
      DiaperKind.both => both,
    };
  }

  WipesDefaults copyWith({int? wet, int? dirty, int? both}) {
    return WipesDefaults(
      wet: wet ?? this.wet,
      dirty: dirty ?? this.dirty,
      both: both ?? this.both,
    );
  }
}
