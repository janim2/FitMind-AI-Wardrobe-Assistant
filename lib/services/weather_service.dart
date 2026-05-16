import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/api_constants.dart';
import '../core/errors/exceptions.dart';
import '../models/weather_data_model.dart';

class WeatherService {
  final http.Client _client;

  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  Future<WeatherDataModel> getWeatherByCity(String city) async {
    if (ApiConstants.openWeatherApiKey == 'YOUR_OPENWEATHER_API_KEY') {
      return WeatherDataModel.mock();
    }
    try {
      final url = ApiConstants.weatherByCity(city);
      final response = await _client.get(Uri.parse(url));
      if (response.statusCode == 200) {
        return WeatherDataModel.fromJson(json.decode(response.body) as Map<String, dynamic>);
      }
      throw WeatherException('Weather fetch failed: ${response.statusCode}');
    } catch (e) {
      if (e is WeatherException) rethrow;
      throw WeatherException('Network error: $e');
    }
  }

  Future<WeatherDataModel> getWeatherByCoords(double lat, double lon) async {
    if (ApiConstants.openWeatherApiKey == 'YOUR_OPENWEATHER_API_KEY') {
      return WeatherDataModel.mock();
    }
    try {
      final url = ApiConstants.weatherEndpoint(lat, lon);
      final response = await _client.get(Uri.parse(url));
      if (response.statusCode == 200) {
        return WeatherDataModel.fromJson(json.decode(response.body) as Map<String, dynamic>);
      }
      throw WeatherException('Weather fetch failed: ${response.statusCode}');
    } catch (e) {
      if (e is WeatherException) rethrow;
      throw WeatherException('Network error: $e');
    }
  }
}
