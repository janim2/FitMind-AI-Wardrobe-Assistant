import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/weather_data_model.dart';
import 'service_providers.dart';
import 'user_provider.dart';

final weatherDataProvider = FutureProvider<WeatherDataModel>((ref) async {
  final userData = ref.watch(userDataProvider).valueOrNull;
  final repo = ref.watch(weatherRepositoryProvider);
  final city = _cityFromRegion(userData?.weatherRegion ?? 'Temperate');
  return repo.getWeather(city);
});

String _cityFromRegion(String region) {
  switch (region) {
    case 'Tropical': return 'Singapore';
    case 'Arid': return 'Dubai';
    case 'Continental': return 'Moscow';
    case 'Polar': return 'Reykjavik';
    default: return 'London';
  }
}
