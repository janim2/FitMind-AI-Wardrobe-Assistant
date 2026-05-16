import 'outfit_model.dart';

class OutfitSuggestionModel {
  final List<OutfitModel> suggestions;
  final OutfitModel? topPick;
  final String occasion;
  final String weatherContext;
  final DateTime generatedAt;

  const OutfitSuggestionModel({
    required this.suggestions,
    this.topPick,
    required this.occasion,
    required this.weatherContext,
    required this.generatedAt,
  });

  factory OutfitSuggestionModel.empty() => OutfitSuggestionModel(
        suggestions: [],
        occasion: 'Casual',
        weatherContext: 'Any weather',
        generatedAt: DateTime.now(),
      );

  bool get isEmpty => suggestions.isEmpty;
  bool get hasTopPick => topPick != null;
}
