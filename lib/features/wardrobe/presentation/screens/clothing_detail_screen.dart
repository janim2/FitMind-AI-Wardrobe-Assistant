import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/utils/color_utils.dart';
import '../../../../models/clothing_item_model.dart';
import '../../../../providers/clothing_provider.dart';
import '../../../../routes/route_names.dart';
import '../../../../theme/app_colors.dart';

// ─── Clothing color palette ───────────────────────────────────────────────────

class _Swatch {
  final String hex;
  final String name;
  const _Swatch(this.hex, this.name);
}

const _palette = [
  // Neutrals
  _Swatch('#FFFFFF', 'White'),
  _Swatch('#F5F0E8', 'Cream'),
  _Swatch('#E5D5C0', 'Beige'),
  _Swatch('#C4B9A8', 'Sand'),
  _Swatch('#D3D3D3', 'Light Grey'),
  _Swatch('#9E9E9E', 'Grey'),
  _Swatch('#6E6E6E', 'Dark Grey'),
  _Swatch('#3D3D3D', 'Charcoal'),
  _Swatch('#1A1A1A', 'Black'),
  _Swatch('#C4956A', 'Tan'),
  _Swatch('#8B6355', 'Brown'),
  _Swatch('#4E342E', 'Dark Brown'),
  // Pinks & Reds
  _Swatch('#FFD1DC', 'Baby Pink'),
  _Swatch('#FFB6C1', 'Light Pink'),
  _Swatch('#FF69B4', 'Hot Pink'),
  _Swatch('#E91E8C', 'Fuchsia'),
  _Swatch('#E53935', 'Red'),
  _Swatch('#B71C1C', 'Dark Red'),
  _Swatch('#800020', 'Burgundy'),
  // Oranges
  _Swatch('#FFCBA4', 'Peach'),
  _Swatch('#FF8A65', 'Coral'),
  _Swatch('#FF7043', 'Terracotta'),
  _Swatch('#FF9800', 'Orange'),
  _Swatch('#8B4513', 'Rust'),
  // Yellows
  _Swatch('#FFF9C4', 'Pale Yellow'),
  _Swatch('#FFEB3B', 'Yellow'),
  _Swatch('#E3A000', 'Mustard'),
  _Swatch('#FFD700', 'Gold'),
  // Greens
  _Swatch('#B2DFDB', 'Mint'),
  _Swatch('#87A878', 'Sage'),
  _Swatch('#808000', 'Olive'),
  _Swatch('#8BC34A', 'Lime'),
  _Swatch('#4CAF50', 'Green'),
  _Swatch('#2E7D32', 'Forest'),
  _Swatch('#00695C', 'Emerald'),
  // Blues
  _Swatch('#BBDEFB', 'Baby Blue'),
  _Swatch('#90CAF9', 'Powder Blue'),
  _Swatch('#42A5F5', 'Sky Blue'),
  _Swatch('#2196F3', 'Blue'),
  _Swatch('#1565C0', 'Royal Blue'),
  _Swatch('#0D1B4B', 'Navy'),
  _Swatch('#3F51B5', 'Indigo'),
  // Purples & Teals
  _Swatch('#E1BEE7', 'Lavender'),
  _Swatch('#CE93D8', 'Lilac'),
  _Swatch('#9C27B0', 'Purple'),
  _Swatch('#6A1B9A', 'Violet'),
  _Swatch('#4A148C', 'Plum'),
  _Swatch('#009688', 'Teal'),
  _Swatch('#00BCD4', 'Turquoise'),
];

// ─── Screen ───────────────────────────────────────────────────────────────────

class ClothingDetailScreen extends ConsumerWidget {
  final String itemId;

  const ClothingDetailScreen({super.key, required this.itemId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clothingAsync = ref.watch(clothingListProvider);

    return clothingAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('Error loading item: $e')),
      ),
      data: (items) {
        ClothingItemModel? clothingItem;
        for (final item in items) {
          if (item.id == itemId) {
            clothingItem = item;
            break;
          }
        }

        if (clothingItem == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Item not found')),
          );
        }

        return _ClothingDetailView(item: clothingItem);
      },
    );
  }
}

// ─── Detail view ─────────────────────────────────────────────────────────────

class _ClothingDetailView extends ConsumerStatefulWidget {
  final ClothingItemModel item;

  const _ClothingDetailView({required this.item});

  @override
  ConsumerState<_ClothingDetailView> createState() => _ClothingDetailViewState();
}

class _ClothingDetailViewState extends ConsumerState<_ClothingDetailView> {
  bool _isDeleting = false;

  // Local mutable color state — updated immediately on selection, persisted async.
  late String _primaryColor;
  late String? _secondaryColor;

  @override
  void initState() {
    super.initState();
    _primaryColor = widget.item.primaryColor;
    _secondaryColor = widget.item.secondaryColor;
  }

  // ── Delete ──────────────────────────────────────────────────────────────────

  Future<void> _confirmAndDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove from wardrobe?'),
        content: Text('"${widget.item.name}" will be permanently deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isDeleting = true);

    try {
      await ref.read(clothingUploadProvider.notifier).deleteItem(widget.item);
      if (!mounted) return;
      context.go(RouteNames.wardrobe);
    } catch (e) {
      if (mounted) {
        setState(() => _isDeleting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not delete: $e'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  // ── Color editing ────────────────────────────────────────────────────────────

  Future<void> _pickColor({required bool isPrimary}) async {
    final current = isPrimary ? _primaryColor : _secondaryColor;

    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _ColorPickerSheet(
        title: isPrimary ? 'Primary Color' : 'Secondary Color',
        currentHex: current,
      ),
    );

    if (picked == null || !mounted) return;

    setState(() {
      if (isPrimary) {
        _primaryColor = picked;
      } else {
        _secondaryColor = picked;
      }
    });

    _saveColors();
  }

  Future<void> _removeSecondaryColor() async {
    setState(() => _secondaryColor = null);
    _saveColors();
  }

  Future<void> _addSecondaryColor() => _pickColor(isPrimary: false);

  Future<void> _saveColors() async {
    try {
      final updated = widget.item.copyWith(
        primaryColor: _primaryColor,
        secondaryColor: _secondaryColor,
      );
      await ref.read(clothingUploadProvider.notifier).updateItem(updated);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not save color: $e'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  // ── Build ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 360,
            pinned: true,
            leading: IconButton(
              onPressed: _isDeleting ? null : () => context.pop(),
              icon: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(220),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back_ios_new, size: 16, color: Colors.black87),
              ),
            ),
            actions: [
              IconButton(
                onPressed: _isDeleting
                    ? null
                    : () => ref
                        .read(clothingUploadProvider.notifier)
                        .toggleFavorite(widget.item),
                icon: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(220),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    widget.item.isFavorite ? Icons.favorite : Icons.favorite_outline,
                    size: 18,
                    color: widget.item.isFavorite ? AppColors.error : Colors.black87,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: _buildImage(widget.item.imageUrl),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(widget.item.name, style: theme.textTheme.headlineSmall),
                            const Gap(4),
                            Text(
                              widget.item.category,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: AppColors.accent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        'Worn ${widget.item.wearCount}×',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withAlpha(130),
                        ),
                      ),
                    ],
                  ),
                  const Gap(24),
                  const Divider(),
                  const Gap(20),

                  // Details
                  Text('Details', style: theme.textTheme.titleMedium),
                  const Gap(16),
                  _DetailRow(label: 'Style', value: widget.item.style),
                  _DetailRow(label: 'Season', value: widget.item.season),
                  _DetailRow(label: 'Formality', value: widget.item.formality),
                  const Gap(20),

                  // Colors
                  Row(
                    children: [
                      Text('Colors', style: theme.textTheme.titleMedium),
                      const Gap(6),
                      Text(
                        '(tap to change)',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withAlpha(100),
                        ),
                      ),
                    ],
                  ),
                  const Gap(12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      // Primary color — always present, can't be removed
                      _EditableColorChip(
                        hex: _primaryColor,
                        label: 'Primary',
                        onEdit: () => _pickColor(isPrimary: true),
                      ),
                      // Secondary color — optional
                      if (_secondaryColor != null)
                        _EditableColorChip(
                          hex: _secondaryColor!,
                          label: 'Secondary',
                          onEdit: () => _pickColor(isPrimary: false),
                          onRemove: _removeSecondaryColor,
                        )
                      else
                        _AddColorButton(onTap: _addSecondaryColor),
                    ],
                  ),

                  // Tags
                  if (widget.item.tags.isNotEmpty) ...[
                    const Gap(20),
                    Text('Tags', style: theme.textTheme.titleMedium),
                    const Gap(10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children:
                          widget.item.tags.map((tag) => Chip(label: Text(tag))).toList(),
                    ),
                  ],

                  const Gap(32),

                  // Delete
                  OutlinedButton.icon(
                    onPressed: _isDeleting ? null : _confirmAndDelete,
                    icon: _isDeleting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.error,
                            ),
                          )
                        : const Icon(Icons.delete_outline, color: AppColors.error),
                    label: Text(_isDeleting ? 'Removing…' : 'Remove from wardrobe'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error),
                      minimumSize: const Size(double.infinity, 50),
                    ),
                  ),
                  const Gap(24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImage(String imageUrl) {
    final file = File(imageUrl);
    if (file.existsSync()) {
      return Image.file(file, fit: BoxFit.cover, width: double.infinity);
    }
    return Container(
      color: Colors.grey.shade200,
      child: const Icon(Icons.checkroom, size: 80, color: Colors.grey),
    );
  }
}

// ─── Editable color chip ──────────────────────────────────────────────────────

class _EditableColorChip extends StatelessWidget {
  final String hex;
  final String label;
  final VoidCallback onEdit;
  final VoidCallback? onRemove;

  const _EditableColorChip({
    required this.hex,
    required this.label,
    required this.onEdit,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final color = ColorUtils.hexToColor(hex);
    final isLight = ColorUtils.isLightColor(color);

    return GestureDetector(
      onTap: onEdit,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: color.withAlpha(20),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withAlpha(isLight ? 120 : 80)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Color dot
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isLight ? Colors.black26 : Colors.white24,
                  width: 1.5,
                ),
              ),
            ),
            const Gap(8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withAlpha(120),
                      ),
                ),
                Text(hex, style: Theme.of(context).textTheme.labelMedium),
              ],
            ),
            const Gap(6),
            // Edit icon
            Icon(
              Icons.edit_outlined,
              size: 14,
              color: Theme.of(context).colorScheme.onSurface.withAlpha(100),
            ),
            // Remove button (secondary color only)
            if (onRemove != null) ...[
              const Gap(4),
              GestureDetector(
                onTap: onRemove,
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: Icon(
                    Icons.close,
                    size: 14,
                    color: Theme.of(context).colorScheme.onSurface.withAlpha(130),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─── Add color button ─────────────────────────────────────────────────────────

class _AddColorButton extends StatelessWidget {
  final VoidCallback onTap;

  const _AddColorButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: Theme.of(context).colorScheme.outline.withAlpha(80),
            style: BorderStyle.solid,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.add,
              size: 16,
              color: Theme.of(context).colorScheme.onSurface.withAlpha(130),
            ),
            const Gap(6),
            Text(
              'Add secondary',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withAlpha(130),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Color picker bottom sheet ────────────────────────────────────────────────

class _ColorPickerSheet extends StatefulWidget {
  final String title;
  final String? currentHex;

  const _ColorPickerSheet({required this.title, this.currentHex});

  @override
  State<_ColorPickerSheet> createState() => _ColorPickerSheetState();
}

class _ColorPickerSheetState extends State<_ColorPickerSheet> {
  late String? _selectedHex;

  @override
  void initState() {
    super.initState();
    _selectedHex = widget.currentHex?.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final displayHex = _selectedHex ?? widget.currentHex;

    // Find the name of the currently selected swatch
    final selectedName = _palette
        .where((s) => s.hex.toUpperCase() == displayHex?.toUpperCase())
        .map((s) => s.name)
        .firstOrNull;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          const SizedBox(height: 12),
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: theme.colorScheme.outline.withAlpha(60),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),

          // Title + current selection preview
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Text(widget.title, style: theme.textTheme.titleMedium),
                const Spacer(),
                if (displayHex != null) ...[
                  Text(
                    selectedName ?? displayHex,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withAlpha(130),
                    ),
                  ),
                  const Gap(8),
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: ColorUtils.hexToColor(displayHex),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: theme.colorScheme.outline.withAlpha(80),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 16),

          // Color grid
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1,
                ),
                itemCount: _palette.length,
                itemBuilder: (context, i) {
                  final swatch = _palette[i];
                  final color = ColorUtils.hexToColor(swatch.hex);
                  final isLight = ColorUtils.isLightColor(color);
                  final isSelected =
                      _selectedHex?.toUpperCase() == swatch.hex.toUpperCase();

                  return Tooltip(
                    message: swatch.name,
                    preferBelow: false,
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedHex = swatch.hex.toUpperCase()),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 120),
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected
                                ? (isLight ? Colors.black54 : Colors.white70)
                                : (isLight
                                    ? Colors.black12
                                    : Colors.transparent),
                            width: isSelected ? 2.5 : 1,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: color.withAlpha(100),
                                    blurRadius: 6,
                                    spreadRadius: 1,
                                  )
                                ]
                              : null,
                        ),
                        child: isSelected
                            ? Icon(
                                Icons.check,
                                size: 18,
                                color: isLight ? Colors.black87 : Colors.white,
                              )
                            : null,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Action buttons
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ),
                const Gap(12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: _selectedHex == null
                        ? null
                        : () => Navigator.pop(context, _selectedHex),
                    child: const Text('Apply'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Supporting widgets ───────────────────────────────────────────────────────

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withAlpha(130),
              ),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
