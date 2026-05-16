import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/extensions/date_extensions.dart';
import '../../../../models/outfit_model.dart';
import '../../../../providers/outfit_provider.dart';
import '../../../../providers/user_provider.dart';
import '../../../../providers/weather_provider.dart';
import '../../../../routes/route_names.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/weather_chip.dart';
import '../../../../theme/app_colors.dart';

class OutfitRecommendationScreen extends ConsumerWidget {
  const OutfitRecommendationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(userDataProvider);
    final weatherAsync = ref.watch(weatherDataProvider);
    final suggestions = ref.watch(outfitSuggestionsProvider);
    final selectedIndex = ref.watch(selectedOutfitIndexProvider);
    final favoritedIds = ref.watch(favoritedSuggestionIdsProvider);
    final theme = Theme.of(context);
    final now = DateTime.now();

    final user = userAsync.valueOrNull;
    final safeIndex = (suggestions.suggestions.isNotEmpty &&
            selectedIndex < suggestions.suggestions.length)
        ? selectedIndex
        : 0;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 0,
            floating: true,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(now.dayName, style: theme.textTheme.headlineMedium),
                Text(
                  now.formattedDate,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withAlpha(130),
                  ),
                ),
              ],
            ),
            actions: [
              weatherAsync.when(
                data: (w) => Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: WeatherChip(weather: w),
                ),
                loading: () => const SizedBox.shrink(),
                error: (_, _) => const SizedBox.shrink(),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Text(
                user != null
                    ? 'Good ${_greeting()}, ${user.name.split(' ').first}'
                    : 'Your outfits for today',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurface.withAlpha(150),
                ),
              ),
            ),
          ),
          if (suggestions.isEmpty)
            SliverFillRemaining(
              child: EmptyState(
                icon: Icons.checkroom_outlined,
                title: 'No outfits yet',
                message:
                    'Add clothing items to your wardrobe to get personalized outfit suggestions.',
                actionLabel: 'Add Clothes',
                onAction: () => context.go(RouteNames.uploadClothing),
              ),
            )
          else ...[
            SliverToBoxAdapter(
              child: _TopOutfitCard(
                outfit: suggestions.suggestions[safeIndex],
                isFavorited: favoritedIds.contains(suggestions.suggestions[safeIndex].id) ||
                    suggestions.suggestions[safeIndex].isFavorite,
                onFavorite: () => ref
                    .read(outfitActionsProvider.notifier)
                    .toggleFavorite(suggestions.suggestions[safeIndex]),
                onWorn: () async {
                  await ref
                      .read(outfitActionsProvider.notifier)
                      .recordWorn(suggestions.suggestions[safeIndex]);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('Outfit logged to your history'),
                        duration: const Duration(seconds: 2),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    );
                  }
                },
                onRegenerate: () {
                  ref.read(selectedOutfitIndexProvider.notifier).state =
                      (safeIndex + 1) % suggestions.suggestions.length;
                },
              ),
            ),
            // Weather tip
            weatherAsync.when(
              data: (w) => SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.cardTheme.color,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.wb_sunny_outlined, size: 20),
                        const Gap(12),
                        Expanded(
                          child: Text(w.weatherSummary, style: theme.textTheme.bodyMedium),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              loading: () => const SliverToBoxAdapter(child: SizedBox.shrink()),
              error: (_, _) => const SliverToBoxAdapter(child: SizedBox.shrink()),
            ),
            // Match reasons
            SliverToBoxAdapter(
              child: _MatchReasons(outfit: suggestions.suggestions[safeIndex]),
            ),
            // Alternatives
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                child: Text('More options', style: theme.textTheme.titleMedium),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  if (i == safeIndex) return const SizedBox.shrink();
                  if (i >= suggestions.suggestions.length) return null;
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                    child: _AlternativeTile(
                      outfit: suggestions.suggestions[i],
                      onTap: () =>
                          ref.read(selectedOutfitIndexProvider.notifier).state = i,
                    ),
                  );
                },
                childCount: suggestions.suggestions.length,
              ),
            ),
            const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
          ],
        ],
      ),
    );
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'morning';
    if (h < 17) return 'afternoon';
    return 'evening';
  }
}

class _TopOutfitCard extends StatelessWidget {
  final OutfitModel outfit;
  final bool isFavorited;
  final VoidCallback onFavorite;
  final VoidCallback onWorn;
  final VoidCallback onRegenerate;

  const _TopOutfitCard({
    required this.outfit,
    required this.isFavorited,
    required this.onFavorite,
    required this.onWorn,
    required this.onRegenerate,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : AppColors.cardLight,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(20),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            // Score header
            Container(
              decoration: const BoxDecoration(
                gradient: AppColors.accentGradient,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Today's Pick",
                          style: theme.textTheme.labelMedium
                              ?.copyWith(color: Colors.white.withAlpha(200)),
                        ),
                        Text(
                          outfit.scoreLabel,
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(30),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${outfit.scorePercent}%',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Clothing strip
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                height: 160,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: outfit.clothingItems.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (_, i) {
                    final item = outfit.clothingItems[i];
                    final file = File(item.imageUrl);
                    return Column(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: AspectRatio(
                              aspectRatio: 0.8,
                              child: file.existsSync()
                                  ? Image.file(file, fit: BoxFit.cover)
                                  : Container(
                                      color: Colors.grey.shade200,
                                      child: const Icon(Icons.checkroom),
                                    ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item.category,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurface.withAlpha(130),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            // Actions
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Row(
                children: [
                  _ActionBtn(icon: Icons.refresh, label: 'Shuffle', onTap: onRegenerate),
                  const Gap(10),
                  _ActionBtn(
                    icon: isFavorited ? Icons.favorite : Icons.favorite_outline,
                    label: isFavorited ? 'Saved' : 'Save',
                    onTap: onFavorite,
                    color: isFavorited ? AppColors.error : null,
                  ),
                  const Gap(10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: onWorn,
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text('Wearing this'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.success,
                        minimumSize: const Size(0, 46),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  const _ActionBtn({required this.icon, required this.label, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 46),
        padding: const EdgeInsets.symmetric(horizontal: 14),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const Gap(6),
          Text(label, style: theme.textTheme.labelMedium?.copyWith(color: color)),
        ],
      ),
    );
  }
}

class _MatchReasons extends StatelessWidget {
  final OutfitModel outfit;
  const _MatchReasons({required this.outfit});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (outfit.matchReasons.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Why this works', style: theme.textTheme.titleMedium),
          const Gap(12),
          ...outfit.matchReasons.map(
            (r) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const Gap(12),
                  Expanded(child: Text(r, style: theme.textTheme.bodyMedium)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AlternativeTile extends StatelessWidget {
  final OutfitModel outfit;
  final VoidCallback onTap;

  const _AlternativeTile({required this.outfit, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : AppColors.cardLight,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 80,
              height: 64,
              child: Stack(
                children: outfit.clothingItems.take(2).toList().asMap().entries.map((e) {
                  final file = File(e.value.imageUrl);
                  return Positioned(
                    left: e.key * 20.0,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: file.existsSync()
                          ? Image.file(file, width: 56, height: 64, fit: BoxFit.cover)
                          : Container(
                              width: 56,
                              height: 64,
                              color: Colors.grey.shade200,
                            ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const Gap(16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(outfit.occasion, style: theme.textTheme.titleSmall),
                  Text(
                    '${outfit.clothingItems.length} pieces • ${outfit.scorePercent}% match',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withAlpha(130),
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios,
                size: 14, color: theme.colorScheme.onSurface.withAlpha(80)),
          ],
        ),
      ),
    );
  }
}
