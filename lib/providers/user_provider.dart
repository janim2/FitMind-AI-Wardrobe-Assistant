import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../repositories/local_user_repository.dart';
import 'service_providers.dart';

// ─── Device user ID (persisted UUID, generated once) ─────────────────────────

final deviceUserIdProvider = FutureProvider<String>((ref) {
  return ref.watch(localUserRepositoryProvider).getOrCreateUserId();
});

final currentUserIdProvider = Provider<String>((ref) {
  return ref.watch(deviceUserIdProvider).valueOrNull ?? 'local';
});

// ─── User profile ─────────────────────────────────────────────────────────────

final userDataProvider = FutureProvider<UserModel?>((ref) {
  return ref.watch(localUserRepositoryProvider).getUser();
});

final hasProfileProvider = Provider<bool>((ref) {
  final user = ref.watch(userDataProvider).valueOrNull;
  return user != null;
});

final hasCompletedSetupProvider = FutureProvider<bool>((ref) {
  return ref.watch(localUserRepositoryProvider).hasCompletedSetup();
});

// ─── User Profile Notifier ────────────────────────────────────────────────────

class UserProfileNotifier extends StateNotifier<AsyncValue<void>> {
  final LocalUserRepository _repo;
  final Ref _ref;

  UserProfileNotifier(this._repo, this._ref) : super(const AsyncValue.data(null));

  Future<void> createProfile({
    required String name,
    required String gender,
    required String preferredStyle,
    required String weatherRegion,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final userId = await _repo.getOrCreateUserId();
      final now = DateTime.now();
      final user = UserModel(
        id: userId,
        email: '',
        name: name,
        gender: gender,
        preferredStyle: preferredStyle,
        weatherRegion: weatherRegion,
        createdAt: now,
        updatedAt: now,
      );
      await _repo.saveUser(user);
      await _repo.markSetupComplete();
      _ref.invalidate(userDataProvider);
      _ref.invalidate(hasCompletedSetupProvider);
    });
  }

  Future<void> updateProfile(UserModel updated) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await _repo.saveUser(updated.copyWith(updatedAt: DateTime.now()));
      _ref.invalidate(userDataProvider);
    });
  }

  Future<String?> saveAvatar(File file) async {
    try {
      final userId = await _repo.getOrCreateUserId();
      return await _repo.saveAvatarLocally(file, userId);
    } catch (_) {
      return null;
    }
  }
}

final userProfileNotifierProvider =
    StateNotifierProvider<UserProfileNotifier, AsyncValue<void>>((ref) {
  return UserProfileNotifier(
    ref.watch(localUserRepositoryProvider),
    ref,
  );
});
