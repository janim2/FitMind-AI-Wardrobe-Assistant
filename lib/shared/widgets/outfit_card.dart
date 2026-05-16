import 'dart:io';
import 'package:flutter/material.dart';
import '../../models/outfit_model.dart';
import '../../theme/app_colors.dart';

class OutfitCard extends StatelessWidget {
  final OutfitModel outfit;
  final VoidCallback? onTap;
  final VoidCallback? onFavoriteTap;
  final VoidCallback? onWornTap;
  final bool showActions;

  const OutfitCard({
    super.key,
    required this.outfit,
    this.onTap,
    this.onFavoriteTap,
    this.onWornTap,
    this.showActions = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : AppColors.cardLight,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(15),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              child: _OutfitGrid(outfit: outfit),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  _ScoreBadge(score: outfit.score, label: outfit.scoreLabel),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(outfit.occasion, style: theme.textTheme.titleSmall),
                        if (outfit.matchReasons.isNotEmpty)
                          Text(
                            outfit.matchReasons.first,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface.withAlpha(130),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                  if (showActions) ...[
                    IconButton(
                      onPressed: onFavoriteTap,
                      icon: Icon(
                        outfit.isFavorite ? Icons.favorite : Icons.favorite_outline,
                        color: outfit.isFavorite ? AppColors.error : null,
                        size: 22,
                      ),
                    ),
                    IconButton(
                      onPressed: onWornTap,
                      icon: Icon(
                        Icons.check_circle_outline,
                        size: 22,
                        color: theme.colorScheme.onSurface.withAlpha(150),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OutfitGrid extends StatelessWidget {
  final OutfitModel outfit;
  const _OutfitGrid({required this.outfit});

  @override
  Widget build(BuildContext context) {
    final items = outfit.clothingItems.take(4).toList();

    if (items.isEmpty) {
      return Container(
        height: 160,
        color: Colors.grey.shade200,
        child: const Icon(Icons.checkroom, size: 48, color: Colors.grey),
      );
    }

    if (items.length == 1) return _img(items[0].imageUrl, height: 200);

    if (items.length == 2) {
      return Row(children: [
        Expanded(child: _img(items[0].imageUrl, height: 180)),
        const SizedBox(width: 2),
        Expanded(child: _img(items[1].imageUrl, height: 180)),
      ]);
    }

    return Column(children: [
      Row(children: [
        Expanded(child: _img(items[0].imageUrl, height: 130)),
        const SizedBox(width: 2),
        Expanded(child: _img(items[1].imageUrl, height: 130)),
      ]),
      const SizedBox(height: 2),
      Row(children: [
        Expanded(child: _img(items[2].imageUrl, height: 80)),
        if (items.length > 3) ...[
          const SizedBox(width: 2),
          Expanded(child: _img(items[3].imageUrl, height: 80)),
        ],
      ]),
    ]);
  }

  Widget _img(String path, {required double height}) {
    final isLocal = path.startsWith('/');
    final file = File(path);
    if (isLocal && file.existsSync()) {
      return Image.file(file, height: height, width: double.infinity, fit: BoxFit.cover);
    }
    return Container(
      height: height,
      color: Colors.grey.shade200,
      child: const Icon(Icons.checkroom, color: Colors.grey),
    );
  }
}

class _ScoreBadge extends StatelessWidget {
  final double score;
  final String label;
  const _ScoreBadge({required this.score, required this.label});

  Color get _color {
    if (score >= 0.8) return AppColors.excellentScore;
    if (score >= 0.6) return AppColors.goodScore;
    if (score >= 0.4) return AppColors.averageScore;
    return AppColors.poorScore;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: _color.withAlpha(30),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            '${(score * 100).round()}%',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: _color,
                  fontWeight: FontWeight.w700,
                ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: _color),
          ),
        ],
      ),
    );
  }
}
