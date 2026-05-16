import 'package:uuid/uuid.dart';
import '../models/clothing_item_model.dart';
import '../models/outfit_history_entry.dart';
import '../models/outfit_model.dart';
import '../models/outfit_suggestion_model.dart';
import '../models/weather_data_model.dart';
import '../services/local_storage_service.dart';
import '../services/outfit_engine_service.dart';

class LocalOutfitRepository {
  final LocalStorageService _storage;
  final OutfitEngineService _engine;
  final _uuid = const Uuid();

  LocalOutfitRepository(this._storage, this._engine);

  OutfitSuggestionModel generateSuggestions({
    required String userId,
    required List<ClothingItemModel> wardrobe,
    WeatherDataModel? weather,
    List<String> recentIds = const [],
    String occasion = 'Casual',
  }) =>
      _engine.generateSuggestions(
        userId: userId,
        wardrobe: wardrobe,
        weather: weather,
        recentOutfitItemIds: recentIds,
        occasion: occasion,
      );

  Future<void> saveOutfit(OutfitModel outfit) => _storage.saveOutfit(outfit);

  Future<List<OutfitModel>> getFavoriteOutfits() => _storage.getFavoriteOutfits();

  Future<void> toggleFavorite(OutfitModel outfit) =>
      _storage.toggleOutfitFavorite(outfit.id, !outfit.isFavorite);

  Future<void> recordWorn(String userId, OutfitModel outfit) async {
    final entry = OutfitHistoryEntry(
      id: _uuid.v4(),
      userId: userId,
      outfitId: outfit.id,
      outfit: outfit,
      wornAt: DateTime.now(),
    );
    await _storage.saveHistoryEntry(entry);
    await _storage.saveOutfit(
      outfit.copyWith(wearCount: outfit.wearCount + 1, lastWornAt: DateTime.now()),
    );
  }

  Future<List<OutfitHistoryEntry>> getHistory() => _storage.getHistory();

  Future<List<String>> getRecentOutfitItemIds() =>
      _storage.getRecentOutfitItemIds();
}
