import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../providers/theme_provider.dart';
import '../../../../providers/user_provider.dart';
import '../../../../theme/app_colors.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(userDataProvider);
    final themeMode = ref.watch(themeProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (user) {
          if (user == null) {
            return const Center(child: Text('No profile found'));
          }
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Avatar
              Center(
                child: GestureDetector(
                  onTap: () => _changeAvatar(context, ref),
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 54,
                        backgroundColor: AppColors.accent.withAlpha(30),
                        backgroundImage: user.avatarUrl != null
                            ? FileImage(File(user.avatarUrl!))
                            : null,
                        child: user.avatarUrl == null
                            ? Text(
                                user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                                style: theme.textTheme.headlineLarge
                                    ?.copyWith(color: AppColors.accent),
                              )
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: AppColors.accent,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(Icons.camera_alt, size: 16, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Gap(16),
              Center(child: Text(user.name, style: theme.textTheme.headlineSmall)),
              const Gap(32),
              _SectionHeader(title: 'Your Style'),
              _ProfileTile(
                icon: Icons.person_outline,
                label: 'Name',
                value: user.name,
                onTap: () => _editTextField(context, ref, 'Name', user.name, (v) {
                  ref.read(userProfileNotifierProvider.notifier).updateProfile(
                        user.copyWith(name: v),
                      );
                }),
              ),
              _ProfileTile(
                icon: Icons.wc_outlined,
                label: 'Gender',
                value: user.gender,
                onTap: () => _editSelection(context, ref, 'Gender', user.gender,
                    ['Male', 'Female', 'Non-binary', 'Prefer not to say'], (v) {
                  ref.read(userProfileNotifierProvider.notifier).updateProfile(
                        user.copyWith(gender: v),
                      );
                }),
              ),
              _ProfileTile(
                icon: Icons.style_outlined,
                label: 'Preferred Style',
                value: user.preferredStyle,
                onTap: () => _editSelection(context, ref, 'Preferred Style',
                    user.preferredStyle, AppConstants.stylePreferences, (v) {
                  ref.read(userProfileNotifierProvider.notifier).updateProfile(
                        user.copyWith(preferredStyle: v),
                      );
                }),
              ),
              _ProfileTile(
                icon: Icons.cloud_outlined,
                label: 'Climate Region',
                value: user.weatherRegion,
                onTap: () => _editSelection(context, ref, 'Climate Region',
                    user.weatherRegion, AppConstants.weatherRegions, (v) {
                  ref.read(userProfileNotifierProvider.notifier).updateProfile(
                        user.copyWith(weatherRegion: v),
                      );
                }),
              ),
              const Gap(24),
              _SectionHeader(title: 'Appearance'),
              _SettingsTile(
                icon: Icons.dark_mode_outlined,
                label: 'Dark Mode',
                trailing: Switch(
                  value: themeMode == ThemeMode.dark,
                  onChanged: (v) => ref.read(themeProvider.notifier)
                      .setTheme(v ? ThemeMode.dark : ThemeMode.light),
                  activeThumbColor: AppColors.accent,
                ),
              ),
              const Gap(24),
              _SectionHeader(title: 'About'),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.asset(
                        'assets/images/logo.png',
                        width: 52,
                        height: 52,
                      ),
                    ),
                    const Gap(14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'FitMind',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.5,
                          ),
                        ),
                        Text(
                          AppConstants.appTagline,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface.withAlpha(130),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              _SettingsTile(
                icon: Icons.info_outline,
                label: 'Version',
                trailing: Text(
                  '1.0.0',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withAlpha(130),
                  ),
                ),
              ),
              _SettingsTile(
                icon: Icons.storage_outlined,
                label: 'Storage',
                trailing: Text(
                  'On-device',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withAlpha(130),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _changeAvatar(BuildContext context, WidgetRef ref) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked == null) return;
    final notifier = ref.read(userProfileNotifierProvider.notifier);
    final path = await notifier.saveAvatar(File(picked.path));
    if (path != null) {
      final user = ref.read(userDataProvider).valueOrNull;
      if (user != null) await notifier.updateProfile(user.copyWith(avatarUrl: path));
    }
  }

  Future<void> _editTextField(
    BuildContext context,
    WidgetRef ref,
    String label,
    String current,
    void Function(String) onSave,
  ) async {
    final ctrl = TextEditingController(text: current);
    final result = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Edit $label'),
        content: TextField(controller: ctrl),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, ctrl.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result != null && result.isNotEmpty) onSave(result);
    ctrl.dispose();
  }

  Future<void> _editSelection(
    BuildContext context,
    WidgetRef ref,
    String label,
    String current,
    List<String> options,
    void Function(String) onSave,
  ) async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => SimpleDialog(
        title: Text('Select $label'),
        children: options
            .map((o) => SimpleDialogOption(
                  onPressed: () => Navigator.pop(context, o),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(o),
                  ),
                ))
            .toList(),
      ),
    );
    if (result != null) onSave(result);
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withAlpha(130),
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  const _ProfileTile({required this.icon, required this.label, required this.value, this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        tileColor: theme.cardTheme.color,
        leading: Icon(icon, size: 22),
        title: Text(label,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurface.withAlpha(130))),
        subtitle: Text(value, style: theme.textTheme.titleSmall),
        trailing: Icon(Icons.arrow_forward_ios,
            size: 14, color: theme.colorScheme.onSurface.withAlpha(80)),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget trailing;

  const _SettingsTile({required this.icon, required this.label, required this.trailing});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        tileColor: theme.cardTheme.color,
        leading: Icon(icon, size: 22),
        title: Text(label, style: theme.textTheme.titleSmall),
        trailing: trailing,
      ),
    );
  }
}
