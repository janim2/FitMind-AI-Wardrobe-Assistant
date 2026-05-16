import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/image_processing_service.dart';
import '../services/local_storage_service.dart';
import '../services/outfit_engine_service.dart';
import '../services/weather_service.dart';
import '../repositories/local_clothing_repository.dart';
import '../repositories/local_outfit_repository.dart';
import '../repositories/local_user_repository.dart';
import '../repositories/weather_repository.dart';

// ─── Services ────────────────────────────────────────────────────────────────

final localStorageProvider = Provider<LocalStorageService>((ref) {
  return LocalStorageService();
});

final imageProcessingServiceProvider = Provider<ImageProcessingService>((ref) {
  return ImageProcessingService();
});

final outfitEngineServiceProvider = Provider<OutfitEngineService>((ref) {
  return OutfitEngineService();
});

final weatherServiceProvider = Provider<WeatherService>((ref) {
  return WeatherService();
});

// ─── Repositories ────────────────────────────────────────────────────────────

final localUserRepositoryProvider = Provider<LocalUserRepository>((ref) {
  return LocalUserRepository(ref.watch(localStorageProvider));
});

final localClothingRepositoryProvider = Provider<LocalClothingRepository>((ref) {
  return LocalClothingRepository(
    ref.watch(localStorageProvider),
    ref.watch(imageProcessingServiceProvider),
  );
});

final localOutfitRepositoryProvider = Provider<LocalOutfitRepository>((ref) {
  return LocalOutfitRepository(
    ref.watch(localStorageProvider),
    ref.watch(outfitEngineServiceProvider),
  );
});

final weatherRepositoryProvider = Provider<WeatherRepository>((ref) {
  return WeatherRepository(ref.watch(weatherServiceProvider));
});
