import '../l10n/app_localizations.dart';
import '../models/solid_food.dart';

String solidGroupLabel(AppLocalizations l10n, SolidFoodGroup group) {
  return switch (group) {
    SolidFoodGroup.vegetable => l10n.solidGroupVegetables,
    SolidFoodGroup.fruit => l10n.solidGroupFruit,
    SolidFoodGroup.cereal => l10n.solidGroupCereal,
    SolidFoodGroup.protein => l10n.solidGroupProtein,
    SolidFoodGroup.yogurt => l10n.solidGroupYogurt,
    SolidFoodGroup.other => l10n.solidGroupOther,
  };
}

String solidTextureLabel(AppLocalizations l10n, SolidTexture texture) {
  return switch (texture) {
    SolidTexture.puree => l10n.solidTexturePuree,
    SolidTexture.thicker => l10n.solidTextureThicker,
    SolidTexture.pieces => l10n.solidTexturePieces,
  };
}

/// History subtitle: group and texture, as recorded.
String solidHistorySubtitle(AppLocalizations l10n, SolidFood food) {
  return '${solidGroupLabel(l10n, food.group)} · ${solidTextureLabel(l10n, food.texture)}';
}
