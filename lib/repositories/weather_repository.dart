import '../models/weather_data_model.dart';
import '../services/weather_service.dart';

class WeatherRepository {
  final WeatherService _service;

  WeatherRepository(this._service);

  Future<WeatherDataModel> getWeather(String city) {
    return _service.getWeatherByCity(city);
  }
}
