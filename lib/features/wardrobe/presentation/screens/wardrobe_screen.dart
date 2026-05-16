import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../models/clothing_item_model.dart';
import '../../../../providers/clothing_provider.dart';
import '../../../../shared/widgets/clothing_card.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/loading_shimmer.dart';

List<ClothingItemModel> _filterItems(
  List<ClothingItemModel> all,
  WardrobeFilterState filter,
) {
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
}

class WardrobeScreen extends ConsumerWidget {
  const WardrobeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clothingAsync = ref.watch(clothingListProvider);
    final filter = ref.watch(wardrobeFilterProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            title: const Text('Wardrobe'),
            floating: true,
            actions: [
              IconButton(
                onPressed: () => context.go('/wardrobe/upload'),
                icon: const Icon(Icons.add),
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(112),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Search your wardrobe...',
                        prefixIcon: const Icon(Icons.search, size: 20),
                        contentPadding: const EdgeInsets.symmetric(
                            vertical: 12, horizontal: 16),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                      ),
                      onChanged: (q) =>
                          ref.read(wardrobeFilterProvider.notifier).setSearch(q),
                    ),
                  ),
                  _CategoryFilter(selectedCategory: filter.selectedCategory),
                ],
              ),
            ),
          ),
          clothingAsync.when(
            loading: () => const SliverFillRemaining(child: ClothingGridShimmer()),
            error: (e, _) =>
                SliverFillRemaining(child: Center(child: Text('Error: $e'))),
            data: (allItems) {
              final filtered = _filterItems(allItems, filter);
              if (filtered.isEmpty) {
                return SliverFillRemaining(
                  child: EmptyState(
                    icon: Icons.checkroom_outlined,
                    title: filter.selectedCategory != null || filter.searchQuery != null
                        ? 'No items found'
                        : 'Your wardrobe is empty',
                    message: filter.selectedCategory != null || filter.searchQuery != null
                        ? 'Try a different filter or search term.'
                        : 'Start adding your clothes to get outfit suggestions.',
                    actionLabel: 'Add First Item',
                    onAction: () => context.go('/wardrobe/upload'),
                  ),
                );
              }
              return SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 0.72,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, i) {
                      final item = filtered[i];
                      return ClothingCard(
                        item: item,
                        onTap: () => context.go('/wardrobe/detail/${item.id}'),
                        onFavoriteTap: () =>
                            ref.read(clothingUploadProvider.notifier).toggleFavorite(item),
                      );
                    },
                    childCount: filtered.length,
                  ),
                ),
              );
            },
          ),
          const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/wardrobe/upload'),
        icon: const Icon(Icons.add),
        label: const Text('Add Item'),
      ),
    );
  }
}

class _CategoryFilter extends ConsumerWidget {
  final String? selectedCategory;
  const _CategoryFilter({this.selectedCategory});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ['All', ...AppConstants.clothingCategories];

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final cat = categories[i];
          final selected =
              (selectedCategory == null && cat == 'All') || selectedCategory == cat;
          return FilterChip(
            label: Text(cat),
            selected: selected,
            onSelected: (_) => ref
                .read(wardrobeFilterProvider.notifier)
                .setCategory(cat == 'All' ? null : cat),
            showCheckmark: false,
          );
        },
      ),
    );
  }
}
