import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import '../../../../providers/clothing_provider.dart';
import '../../../../providers/outfit_provider.dart';
import '../../../../shared/widgets/clothing_card.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/outfit_card.dart';

class FavoritesScreen extends ConsumerStatefulWidget {
  const FavoritesScreen({super.key});

  @override
  ConsumerState<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends ConsumerState<FavoritesScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final favClothing = ref.watch(favoriteClothingProvider);
    final favOutfitsAsync = ref.watch(favoriteOutfitsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [Tab(text: 'Outfits'), Tab(text: 'Clothing')],
          indicatorColor: theme.colorScheme.secondary,
          labelColor: theme.colorScheme.secondary,
          unselectedLabelColor: theme.colorScheme.onSurface.withAlpha(130),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Saved outfits
          favOutfitsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error: $e')),
            data: (outfits) => outfits.isEmpty
                ? const EmptyState(
                    icon: Icons.favorite_outline,
                    title: 'No saved outfits',
                    message: 'Tap the heart on any outfit suggestion to save it here.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(20),
                    itemCount: outfits.length,
                    separatorBuilder: (_, _) => const Gap(16),
                    itemBuilder: (_, i) => OutfitCard(
                      outfit: outfits[i],
                      onFavoriteTap: () =>
                          ref.read(outfitActionsProvider.notifier).toggleFavorite(outfits[i]),
                      onWornTap: () =>
                          ref.read(outfitActionsProvider.notifier).recordWorn(outfits[i]),
                    ),
                  ),
          ),
          // Saved clothing
          favClothing.isEmpty
              ? const EmptyState(
                  icon: Icons.checkroom_outlined,
                  title: 'No saved clothing',
                  message: 'Tap the heart on any clothing item to save it here.',
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 0.72,
                  ),
                  itemCount: favClothing.length,
                  itemBuilder: (_, i) => ClothingCard(
                    item: favClothing[i],
                    onFavoriteTap: () =>
                        ref.read(clothingUploadProvider.notifier).toggleFavorite(favClothing[i]),
                  ),
                ),
        ],
      ),
    );
  }
}
