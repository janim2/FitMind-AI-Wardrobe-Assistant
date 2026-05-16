import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../providers/clothing_provider.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../theme/app_colors.dart';
import 'clothing_camera_screen.dart';

class UploadClothingScreen extends ConsumerStatefulWidget {
  const UploadClothingScreen({super.key});

  @override
  ConsumerState<UploadClothingScreen> createState() =>
      _UploadClothingScreenState();
}

class _UploadClothingScreenState extends ConsumerState<UploadClothingScreen> {
  File? _imageFile;
  String _selectedCategory = 'T-Shirts';
  final _nameCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  // ── Image source ──────────────────────────────────────────────────────────

  /// Opens the bottom sheet that lets the user choose between camera
  /// (with silhouette overlay) or the system gallery picker.
  void _showPickerSheet() {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // ── Take a photo (guided camera) ──────────────────────────
              ListTile(
                leading: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.accent.withAlpha(20),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.camera_alt_outlined,
                      color: AppColors.accent),
                ),
                title: const Text('Take a photo'),
                subtitle: Text(
                  'Guide frame for $_selectedCategory',
                  style: TextStyle(
                    color: AppColors.accent.withAlpha(200),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                onTap: () async {
                  // Close the sheet first
                  if (mounted) Navigator.of(context).pop();

                  // Open guided camera → await the returned File
                  final file = await Navigator.of(context).push<File>(
                    MaterialPageRoute<File>(
                      fullscreenDialog: true,
                      builder: (_) => ClothingCameraScreen(
                        category: _selectedCategory,
                      ),
                    ),
                  );
                  if (file != null && mounted) {
                    setState(() => _imageFile = file);
                  }
                },
              ),

              // ── Choose from gallery ───────────────────────────────────
              ListTile(
                leading: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.photo_library_outlined,
                      color: Colors.grey.shade600),
                ),
                title: const Text('Choose from gallery'),
                onTap: () async {
                  if (mounted) Navigator.of(context).pop();
                  final picked = await ImagePicker().pickImage(
                    source: ImageSource.gallery,
                    imageQuality: 85,
                  );
                  if (picked != null && mounted) {
                    setState(() => _imageFile = File(picked.path));
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Upload ────────────────────────────────────────────────────────────────

  Future<void> _upload() async {
    if (_imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an image first')),
      );
      return;
    }

    final item = await ref.read(clothingUploadProvider.notifier).uploadItem(
          imageFile: _imageFile!,
          category: _selectedCategory,
          customName: _nameCtrl.text.trim().isEmpty
              ? null
              : _nameCtrl.text.trim(),
        );

    if (!mounted) return;

    if (item != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${item.name} added to wardrobe!'),
          backgroundColor: AppColors.success,
        ),
      );
      context.pop();
    } else {
      final error = ref.read(clothingUploadProvider).error;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Upload failed: $error')),
      );
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final uploadState = ref.watch(clothingUploadProvider);
    final isLoading = uploadState.isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Clothing'),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.close),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Step 1: Category ─────────────────────────────────────────
            Row(
              children: [
                _StepBadge(number: '1'),
                const Gap(10),
                Text('Choose a category', style: theme.textTheme.titleMedium),
              ],
            ),
            const Gap(4),
            Padding(
              padding: const EdgeInsets.only(left: 34),
              child: Text(
                'Lay clothes flat on a surface. The camera will show a guide frame to help you frame the shot.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withAlpha(130),
                ),
              ),
            ),
            const Gap(14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AppConstants.clothingCategories.map((cat) {
                final selected = _selectedCategory == cat;
                return ChoiceChip(
                  label: Text(cat),
                  selected: selected,
                  onSelected: (_) =>
                      setState(() => _selectedCategory = cat),
                  showCheckmark: false,
                );
              }).toList(),
            ),

            const Gap(28),

            // ── Step 2: Photo ─────────────────────────────────────────────
            Row(
              children: [
                _StepBadge(number: '2'),
                const Gap(10),
                Text('Add a photo', style: theme.textTheme.titleMedium),
              ],
            ),
            const Gap(14),
            GestureDetector(
              onTap: _showPickerSheet,
              child: Container(
                height: 260,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: _imageFile != null
                        ? Colors.transparent
                        : theme.colorScheme.outline.withAlpha(60),
                    width: 2,
                    strokeAlign: BorderSide.strokeAlignInside,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: _imageFile != null
                    ? Stack(
                        children: [
                          Image.file(
                            _imageFile!,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                          ),
                          Positioned(
                            bottom: 12,
                            right: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.black.withAlpha(160),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.edit, size: 14, color: Colors.white),
                                  Gap(6),
                                  Text('Change',
                                      style: TextStyle(
                                          color: Colors.white, fontSize: 13)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              color: AppColors.accent.withAlpha(20),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.add_photo_alternate_outlined,
                                size: 36, color: AppColors.accent),
                          ),
                          const Gap(16),
                          Text('Tap to add a photo',
                              style: theme.textTheme.titleMedium),
                          const Gap(6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.auto_fix_high,
                                  size: 14, color: AppColors.accent),
                              const Gap(4),
                              Text(
                                'Guide frame: $_selectedCategory',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppColors.accent,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
              ),
            ),

            const Gap(28),

            // ── Step 3: Name (optional) ───────────────────────────────────
            Row(
              children: [
                _StepBadge(number: '3', optional: true),
                const Gap(10),
                Text('Custom name', style: theme.textTheme.titleMedium),
                const Gap(6),
                Text('optional',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withAlpha(110),
                    )),
              ],
            ),
            const Gap(12),
            TextField(
              controller: _nameCtrl,
              decoration: InputDecoration(
                hintText: 'e.g., White Oxford Shirt',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                filled: true,
              ),
            ),

            const Gap(32),

            if (isLoading) ...[
              const LinearProgressIndicator(),
              const Gap(12),
              Text(
                'Analysing your clothing…',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withAlpha(150),
                ),
                textAlign: TextAlign.center,
              ),
            ],

            const Gap(8),
            AppButton(
              label: 'Add to Wardrobe',
              onPressed: isLoading ? null : _upload,
              isLoading: isLoading,
              icon: Icons.add,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Small helpers ─────────────────────────────────────────────────────────────

class _StepBadge extends StatelessWidget {
  final String number;
  final bool optional;

  const _StepBadge({required this.number, this.optional = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: optional
            ? Theme.of(context).colorScheme.outline.withAlpha(40)
            : AppColors.accent,
      ),
      child: Center(
        child: Text(
          number,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: optional
                ? Theme.of(context).colorScheme.onSurface.withAlpha(130)
                : Colors.white,
          ),
        ),
      ),
    );
  }
}
