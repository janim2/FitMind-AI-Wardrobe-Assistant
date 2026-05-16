import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/clothing_item_model.dart';
import '../repositories/local_clothing_repository.dart';
import 'service_providers.dart';
import 'user_provider.dart';

// ─── Wardrobe list ────────────────────────────────────────────────────────────

final clothingListProvider = FutureProvider<List<ClothingItemModel>>((ref) {
  // Re-fetch whenever invalidated
  return ref.watch(localClothingRepositoryProvider).getAllItems();
});

final clothingItemsProvider = Provider<List<ClothingItemModel>>((ref) {
  return ref.watch(clothingListProvider).valueOrNull ?? [];
});

final favoriteClothingProvider = Provider<List<ClothingItemModel>>((ref) {
  return ref.watch(clothingItemsProvider).where((i) => i.isFavorite).toList();
});

// ─── Filter state ─────────────────────────────────────────────────────────────

class WardrobeFilterState {
  final String? selectedCategory;
  final String? searchQuery;

  const WardrobeFilterState({this.selectedCategory, this.searchQuery});

  WardrobeFilterState copyWith({String? selectedCategory, String? searchQuery}) =>
      WardrobeFilterState(
        selectedCategory: selectedCategory ?? this.selectedCategory,
        searchQuery: searchQuery ?? this.searchQuery,
      );
}

class WardrobeFilterNotifier extends StateNotifier<WardrobeFilterState> {
  WardrobeFilterNotifier() : super(const WardrobeFilterState());

  void setCategory(String? category) => state = state.copyWith(selectedCategory: category);
  void setSearch(String? query) => state = state.copyWith(searchQuery: query);
  void reset() => state = const WardrobeFilterState();
}

final wardrobeFilterProvider =
    StateNotifierProvider<WardrobeFilterNotifier, WardrobeFilterState>((ref) {
  return WardrobeFilterNotifier();
});

final filteredClothingProvider = Provider<List<ClothingItemModel>>((ref) {
  final all = ref.watch(clothingItemsProvider);
  final filter = ref.watch(wardrobeFilterProvider);

  return all.where((item) {
    final catOk = filter.selectedCategory == null ||
        filter.selectedCategory!.isEmpty ||
        item.category == filter.selectedCategory;

    final searchOk = filter.searchQuery == null ||
        filter.searchQuery!.isEmpty ||
        item.name.toLowerCase().contains(filter.searchQuery!.toLowerCase()) ||
        item.tags.any((t) => t.toLowerCase().contains(filter.searchQuery!.toLowerCase()));

    return catOk && searchOk;
  }).toList();
});

// ─── Upload / mutate notifier ─────────────────────────────────────────────────

class ClothingUploadNotifier extends StateNotifier<AsyncValue<ClothingItemModel?>> {
  final LocalClothingRepository _repo;
  final Ref _ref;

  ClothingUploadNotifier(this._repo, this._ref) : super(const AsyncValue.data(null));

  Future<ClothingItemModel?> uploadItem({
    required File imageFile,
    required String category,
    String? customName,
  }) async {
    final userId = _ref.read(currentUserIdProvider);

    state = const AsyncValue.loading();
    final result = await AsyncValue.guard(() => _repo.addItem(
          userId: userId,
          imageFile: imageFile,
          category: category,
          customName: customName,
        ));
    state = result;

    if (result.hasValue) {
      _ref.invalidate(clothingListProvider);
    }
    return result.valueOrNull;
  }

  Future<void> deleteItem(ClothingItemModel item) async {
    await _repo.deleteItem(item);
    _ref.invalidate(clothingListProvider);
    // Wait for the wardrobe list to reload so the UI reflects the deletion.
    await _ref.read(clothingListProvider.future);
  }

  Future<void> toggleFavorite(ClothingItemModel item) async {
    await _repo.toggleFavorite(item);
    _ref.invalidate(clothingListProvider);
  }

  Future<void> updateItem(ClothingItemModel item) async {
    await _repo.updateItem(item);
    _ref.invalidate(clothingListProvider);
  }

  void reset() => state = const AsyncValue.data(null);
}

final clothingUploadProvider =
    StateNotifierProvider<ClothingUploadNotifier, AsyncValue<ClothingItemModel?>>((ref) {
  return ClothingUploadNotifier(
    ref.watch(localClothingRepositoryProvider),
    ref,
  );
});
