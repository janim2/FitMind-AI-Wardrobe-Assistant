import 'dart:math';
import 'package:uuid/uuid.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/color_utils.dart';
import '../models/clothing_item_model.dart';
import '../models/outfit_model.dart';
import '../models/outfit_suggestion_model.dart';
import '../models/weather_data_model.dart';

/// The core outfit matching and recommendation engine.
/// Designed to be replaced or augmented by an ML model in future iterations.
class OutfitEngineService {
  final _uuid = const Uuid();

  /// Generates outfit suggestions based on available wardrobe items and context.
  OutfitSuggestionModel generateSuggestions({
    required String userId,
    required List<ClothingItemModel> wardrobe,
    WeatherDataModel? weather,
    List<String> recentOutfitItemIds = const [],
    String occasion = 'Casual',
    int count = AppConstants.maxOutfitSuggestions,
  }) {
    if (wardrobe.isEmpty) return OutfitSuggestionModel.empty();

    final seasonFilter = weather?.seasonLabel ?? 'All';
    final filtered = _filterBySeasonAndOccasion(wardrobe, seasonFilter, occasion);

    if (filtered.isEmpty) return OutfitSuggestionModel.empty();

    final outfits = _buildOutfitCombinations(
      userId: userId,
      items: filtered,
      occasion: occasion,
      recentIds: recentOutfitItemIds,
      count: count * 3, // generate extra, then pick top
    );

    final scored = outfits
      ..sort((a, b) => b.score.compareTo(a.score));

    final top = scored.take(count).toList();

    return OutfitSuggestionModel(
      suggestions: top,
      topPick: top.isNotEmpty ? top.first : null,
      occasion: occasion,
      weatherContext: weather?.weatherSummary ?? 'Any weather',
      generatedAt: DateTime.now(),
    );
  }

  List<ClothingItemModel> _filterBySeasonAndOccasion(
    List<ClothingItemModel> items,
    String season,
    String occasion,
  ) {
    return items.where((item) {
      final seasonMatch = item.season == 'All' || item.season == season;
      final occasionMatch = occasion == 'Casual' || item.formality == occasion || item.formality == 'Casual';
      return seasonMatch && occasionMatch;
    }).toList();
  }

  List<OutfitModel> _buildOutfitCombinations({
    required String userId,
    required List<ClothingItemModel> items,
    required String occasion,
    required List<String> recentIds,
    required int count,
  }) {
    final tops = items.where((i) => i.layerType == 'top').toList();
    final bottoms = items.where((i) => i.layerType == 'bottom').toList();
    final outers = items.where((i) => i.layerType == 'outer').toList();
    final shoes = items.where((i) => i.layerType == 'shoes').toList();
    final accessories = items.where((i) => i.layerType == 'accessory').toList();

    if (tops.isEmpty || bottoms.isEmpty) return [];

    final outfits = <OutfitModel>[];
    final rng = Random();

    for (int i = 0; i < count; i++) {
      final top = tops[rng.nextInt(tops.length)];
      final bottom = bottoms[rng.nextInt(bottoms.length)];

      ClothingItemModel? outer;
      if (outers.isNotEmpty && rng.nextBool()) {
        outer = outers[rng.nextInt(outers.length)];
      }

      ClothingItemModel? shoe;
      if (shoes.isNotEmpty) {
        shoe = shoes[rng.nextInt(shoes.length)];
      }

      ClothingItemModel? accessory;
      if (accessories.isNotEmpty && rng.nextBool()) {
        accessory = accessories[rng.nextInt(accessories.length)];
      }

      final selectedItems = [
        top,
        bottom,
        ?outer,
        ?shoe,
        ?accessory,
      ];

      final (score, reasons) = _scoreOutfit(selectedItems, recentIds);

      if (score >= AppConstants.minimumOutfitScore) {
        outfits.add(OutfitModel(
          id: _uuid.v4(),
          userId: userId,
          clothingItemIds: selectedItems.map((e) => e.id).toList(),
          clothingItems: selectedItems,
          score: score,
          occasion: occasion,
          season: top.season,
          matchReasons: reasons,
          createdAt: DateTime.now(),
        ));
      }
    }

    return outfits;
  }

  (double score, List<String> reasons) _scoreOutfit(
    List<ClothingItemModel> items,
    List<String> recentIds,
  ) {
    double score = 0.0;
    final reasons = <String>[];

    // 1. Color harmony between top and bottom
    final tops = items.where((i) => i.layerType == 'top').toList();
    final bottoms = items.where((i) => i.layerType == 'bottom').toList();

    if (tops.isNotEmpty && bottoms.isNotEmpty) {
      final colorScore = ColorUtils.colorHarmonyScore(
        tops.first.primaryColor,
        bottoms.first.primaryColor,
      );
      score += colorScore * 0.45;
      if (colorScore >= 0.8) {
        reasons.add('Colors complement each other beautifully');
      } else if (colorScore >= 0.6) {
        reasons.add('Good color combination');
      }
      else if (ColorUtils.isNeutralColor(bottoms.first.primaryColor)) {
        score += 0.15;
        reasons.add('Neutral bottom pairs with anything');
      }
    }

    // 2. Neutrals bonus
    final neutralCount = items.where((i) => ColorUtils.isNeutralColor(i.primaryColor)).length;
    if (neutralCount >= 1) {
      score += 0.1;
      reasons.add('Well-balanced neutral tones');
    }

    // 3. Style consistency
    final styles = items.map((i) => i.style).toSet();
    if (styles.length == 1) {
      score += 0.2;
      reasons.add('Consistent ${styles.first.toLowerCase()} style throughout');
    } else if (styles.length == 2) {
      score += 0.1;
      reasons.add('Effortless style mix');
    }

    // 4. Recent avoidance penalty
    final recentOverlap = items.where((i) => recentIds.contains(i.id)).length;
    score -= recentOverlap * 0.1;
    if (recentOverlap == 0) {
      score += 0.1;
      reasons.add('Fresh outfit — no recent repeats');
    }

    // 5. Outer layer bonus
    final hasOuter = items.any((i) => i.layerType == 'outer');
    if (hasOuter) {
      score += 0.05;
      reasons.add('Layered look adds depth');
    }

    // 6. Complete outfit bonus (top + bottom + shoes)
    final hasShoes = items.any((i) => i.layerType == 'shoes');
    if (hasShoes) {
      score += 0.1;
      reasons.add('Complete head-to-toe outfit');
    }

    return (score.clamp(0.0, 1.0), reasons);
  }

  /// Returns a score explanation string for display purposes.
  String explainScore(double score) {
    if (score >= 0.85) return 'This is a nearly perfect outfit combination.';
    if (score >= 0.70) return 'Great pairing with strong style cohesion.';
    if (score >= 0.55) return 'Solid outfit with good color balance.';
    if (score >= 0.40) return 'A wearable combination with room to style up.';
    return 'An experimental combination — bold choice!';
  }
}
