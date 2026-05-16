import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/validators.dart';
import '../../../../providers/user_provider.dart';
import '../../../../routes/route_names.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../theme/app_colors.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  int _currentStep = 0;
  String _selectedGender = 'Prefer not to say';
  String _selectedStyle = 'Casual';
  String _selectedRegion = 'Temperate';
  File? _avatarFile;

  final _genders = ['Male', 'Female', 'Non-binary', 'Prefer not to say'];

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked != null) setState(() => _avatarFile = File(picked.path));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final notifier = ref.read(userProfileNotifierProvider.notifier);

    String? avatarPath;
    if (_avatarFile != null) {
      avatarPath = await notifier.saveAvatar(_avatarFile!);
    }

    await notifier.createProfile(
      name: _nameCtrl.text.trim(),
      gender: _selectedGender,
      preferredStyle: _selectedStyle,
      weatherRegion: _selectedRegion,
    );

    // Update avatar if we have one
    if (avatarPath != null) {
      final user = ref.read(userDataProvider).valueOrNull;
      if (user != null) {
        await notifier.updateProfile(user.copyWith(avatarUrl: avatarPath));
      }
    }

    if (!mounted) return;
    context.go(RouteNames.home);
  }

  void _nextStep() {
    if (_currentStep == 0 && !_formKey.currentState!.validate()) return;
    setState(() => _currentStep++);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profileState = ref.watch(userProfileNotifierProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildProgress(theme),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(28),
                child: Form(
                  key: _formKey,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    transitionBuilder: (child, anim) =>
                        FadeTransition(opacity: anim, child: child),
                    child: switch (_currentStep) {
                      0 => _buildStep0(theme),
                      1 => _buildStep1(theme),
                      _ => _buildStep2(theme),
                    },
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(28),
              child: Row(
                children: [
                  if (_currentStep > 0) ...[
                    Expanded(
                      child: AppButton(
                        label: 'Back',
                        outlined: true,
                        onPressed: () => setState(() => _currentStep--),
                      ),
                    ),
                    const Gap(16),
                  ],
                  Expanded(
                    flex: 2,
                    child: AppButton(
                      label: _currentStep == 2 ? 'Start My Journey' : 'Continue',
                      onPressed: _currentStep == 2 ? _submit : _nextStep,
                      isLoading: profileState.isLoading,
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

  Widget _buildProgress(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 20, 28, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  'assets/images/logo.png',
                  width: 28,
                  height: 28,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'FitMind',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: List.generate(3, (i) {
              final active = i <= _currentStep;
              return Expanded(
                child: Container(
                  margin: EdgeInsets.only(right: i < 2 ? 8 : 0),
                  height: 4,
                  decoration: BoxDecoration(
                    color: active ? AppColors.accent : theme.colorScheme.outline.withAlpha(60),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildStep0(ThemeData theme) {
    return Column(
      key: const ValueKey(0),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Gap(24),
        Text('Tell us about\nyourself', style: theme.textTheme.headlineLarge),
        const Gap(32),
        GestureDetector(
          onTap: _pickAvatar,
          child: Center(
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 56,
                  backgroundColor: AppColors.accent.withAlpha(30),
                  backgroundImage: _avatarFile != null ? FileImage(_avatarFile!) : null,
                  child: _avatarFile == null
                      ? Icon(Icons.person, size: 56, color: AppColors.accent.withAlpha(150))
                      : null,
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(Icons.camera_alt, size: 18, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
        const Gap(32),
        AppTextField(
          label: 'Your Name',
          hint: 'How should we call you?',
          controller: _nameCtrl,
          textInputAction: TextInputAction.done,
          validator: Validators.name,
        ),
        const Gap(24),
        Text('Gender', style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600)),
        const Gap(10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _genders.map((g) => ChoiceChip(
            label: Text(g),
            selected: _selectedGender == g,
            onSelected: (_) => setState(() => _selectedGender = g),
          )).toList(),
        ),
      ],
    );
  }

  Widget _buildStep1(ThemeData theme) {
    return Column(
      key: const ValueKey(1),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Gap(24),
        Text('Your Style\nPreference', style: theme.textTheme.headlineLarge),
        const Gap(12),
        Text(
          'FitMind tailors outfits to your taste.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurface.withAlpha(130),
          ),
        ),
        const Gap(32),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: AppConstants.stylePreferences.map((s) => ChoiceChip(
            label: Text(s),
            selected: _selectedStyle == s,
            onSelected: (_) => setState(() => _selectedStyle = s),
          )).toList(),
        ),
      ],
    );
  }

  Widget _buildStep2(ThemeData theme) {
    return Column(
      key: const ValueKey(2),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Gap(24),
        Text('Your Climate\nRegion', style: theme.textTheme.headlineLarge),
        const Gap(12),
        Text(
          'Outfits will adapt to your local weather.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurface.withAlpha(130),
          ),
        ),
        const Gap(32),
        ...AppConstants.weatherRegions.map((r) {
          final selected = _selectedRegion == r;
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              onTap: () => setState(() => _selectedRegion = r),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: selected ? AppColors.accent.withAlpha(20) : theme.cardTheme.color,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: selected ? AppColors.accent : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _regionIcon(r),
                      color: selected
                          ? AppColors.accent
                          : theme.colorScheme.onSurface.withAlpha(130),
                    ),
                    const Gap(16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r, style: theme.textTheme.titleSmall),
                          Text(
                            _regionDescription(r),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface.withAlpha(120),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (selected) Icon(Icons.check_circle, color: AppColors.accent, size: 22),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  IconData _regionIcon(String r) {
    return switch (r) {
      'Tropical' => Icons.beach_access,
      'Arid' => Icons.wb_sunny,
      'Continental' => Icons.ac_unit,
      'Polar' => Icons.severe_cold,
      _ => Icons.cloud,
    };
  }

  String _regionDescription(String r) {
    return switch (r) {
      'Tropical' => 'Hot and humid year-round',
      'Arid' => 'Hot and dry, minimal rain',
      'Continental' => 'Cold winters, warm summers',
      'Polar' => 'Cold most of the year',
      _ => 'Mild, four distinct seasons',
    };
  }
}
