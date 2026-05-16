import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/outfit_history_entry.dart';
import '../models/outfit_model.dart';
import '../models/outfit_suggestion_model.dart';
import '../repositories/local_outfit_repository.dart';
import 'clothing_provider.dart';
import 'service_providers.dart';
import 'user_provider.dart';
import 'weather_provider.dart';

// ─── Recent item IDs (avoidance) ─────────────────────────────────────────────

final recentOutfitItemIdsProvider = FutureProvider<List<String>>((ref) {
  return ref.watch(localOutfitRepositoryProvider).getRecentOutfitItemIds();
});

// ─── Outfit suggestions ───────────────────────────────────────────────────────

final outfitSuggestionsProvider = Provider<OutfitSuggestionModel>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  final wardrobe = ref.watch(clothingItemsProvider);
  final weather = ref.watch(weatherDataProvider).valueOrNull;
  final recentIds = ref.watch(recentOutfitItemIdsProvider).valueOrNull ?? [];
  final repo = ref.watch(localOutfitRepositoryProvider);

  return repo.generateSuggestions(
    userId: userId,
    wardrobe: wardrobe,
    weather: weather,
    recentIds: recentIds,
  );
});

// ─── Outfit history ───────────────────────────────────────────────────────────

final outfitHistoryProvider = FutureProvider<List<OutfitHistoryEntry>>((ref) {
  return ref.watch(localOutfitRepositoryProvider).getHistory();
});

// ─── Favorite outfits ─────────────────────────────────────────────────────────

final favoriteOutfitsProvider = FutureProvider<List<OutfitModel>>((ref) {
  return ref.watch(localOutfitRepositoryProvider).getFavoriteOutfits();
});

// ─── Favorited suggestion IDs (in-memory, resets on app restart) ─────────────
// Tracks which generated-suggestion IDs the user has favorited this session,
// since generated outfits start with isFavorite: false until explicitly saved.

final favoritedSuggestionIdsProvider = StateProvider<Set<String>>((ref) => {});

// ─── Outfit actions ───────────────────────────────────────────────────────────

class OutfitActionsNotifier extends StateNotifier<AsyncValue<void>> {
  final LocalOutfitRepository _repo;
  final Ref _ref;

  OutfitActionsNotifier(this._repo, this._ref) : super(const AsyncValue.data(null));

  Future<void> recordWorn(OutfitModel outfit) async {
    final userId = _ref.read(currentUserIdProvider);
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await _repo.recordWorn(userId, outfit);
      _ref.invalidate(outfitHistoryProvider);
      _ref.invalidate(recentOutfitItemIdsProvider);
    });
  }

  /// Toggles favorite on a suggestion outfit. Generated outfits are never
  /// pre-saved in the DB, so we always upsert (saveOutfit with isFavorite flag)
  /// rather than relying on a pre-existing row. We also update an in-memory set
  /// so the heart icon reacts immediately without a full provider rebuild.
  Future<void> toggleFavorite(OutfitModel outfit) async {
    final favIds = _ref.read(favoritedSuggestionIdsProvider);
    final isCurrentlyFavorited = favIds.contains(outfit.id) || outfit.isFavorite;

    if (isCurrentlyFavorited) {
      await _repo.saveOutfit(outfit.copyWith(isFavorite: false));
      _ref.read(favoritedSuggestionIdsProvider.notifier)
          .update((s) => Set.from(s)..remove(outfit.id));
    } else {
      await _repo.saveOutfit(outfit.copyWith(isFavorite: true));
      _ref.read(favoritedSuggestionIdsProvider.notifier)
          .update((s) => {...s, outfit.id});
    }
    _ref.invalidate(favoriteOutfitsProvider);
  }

  Future<void> saveOutfit(OutfitModel outfit) async {
    await _repo.saveOutfit(outfit);
    _ref.invalidate(favoriteOutfitsProvider);
  }
}

final outfitActionsProvider =
    StateNotifierProvider<OutfitActionsNotifier, AsyncValue<void>>((ref) {
  return OutfitActionsNotifier(
    ref.watch(localOutfitRepositoryProvider),
    ref,
  );
});

// ─── Selected outfit index ────────────────────────────────────────────────────

final selectedOutfitIndexProvider = StateProvider<int>((ref) => 0);

final selectedOutfitProvider = Provider<OutfitModel?>((ref) {
  final suggestions = ref.watch(outfitSuggestionsProvider);
  final index = ref.watch(selectedOutfitIndexProvider);
  if (suggestions.isEmpty || index >= suggestions.suggestions.length) return null;
  return suggestions.suggestions[index];
});
