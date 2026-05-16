import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import '../../../../core/extensions/date_extensions.dart';
import '../../../../models/outfit_history_entry.dart';
import '../../../../providers/outfit_provider.dart';
import '../../../../shared/widgets/empty_state.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(outfitHistoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Outfit History')),
      body: historyAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (history) {
          if (history.isEmpty) {
            return const EmptyState(
              icon: Icons.history_outlined,
              title: 'No history yet',
              message: "Tap 'Wearing this' on an outfit to track your daily looks.",
            );
          }

          // Group by relative date label
          final grouped = <String, List<OutfitHistoryEntry>>{};
          for (final entry in history) {
            final key = entry.wornAt.relativeLabel;
            grouped.putIfAbsent(key, () => []).add(entry);
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: grouped.length,
            itemBuilder: (_, i) {
              final dateLabel = grouped.keys.elementAt(i);
              final entries = grouped[dateLabel]!;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(bottom: 12, top: i == 0 ? 0 : 20),
                    child: Text(
                      dateLabel,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurface.withAlpha(130),
                          ),
                    ),
                  ),
                  ...entries.map((e) => _HistoryTile(entry: e)),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final OutfitHistoryEntry entry;
  const _HistoryTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final outfit = entry.outfit;
    final firstImagePath = outfit?.clothingItems.isNotEmpty == true
        ? outfit!.clothingItems.first.imageUrl
        : null;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: firstImagePath != null && File(firstImagePath).existsSync()
                ? Image.file(
                    File(firstImagePath),
                    width: 72,
                    height: 72,
                    fit: BoxFit.cover,
                  )
                : Container(
                    width: 72,
                    height: 72,
                    color: Colors.grey.shade200,
                    child: const Icon(Icons.checkroom, color: Colors.grey),
                  ),
          ),
          const Gap(16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(outfit?.occasion ?? 'Outfit', style: theme.textTheme.titleSmall),
                const Gap(4),
                if (outfit != null)
                  Text(
                    '${outfit.clothingItems.length} pieces • ${outfit.scoreLabel}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withAlpha(130),
                    ),
                  ),
                const Gap(4),
                Text(
                  entry.wornAt.formattedTime,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withAlpha(100),
                  ),
                ),
              ],
            ),
          ),
          if (outfit != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withAlpha(15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${outfit.scorePercent}%',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
