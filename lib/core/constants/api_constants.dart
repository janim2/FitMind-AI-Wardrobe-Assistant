class ApiConstants {
  static const String openWeatherBaseUrl = 'https://api.openweathermap.org/data/2.5';
  static const String openWeatherApiKey = 'YOUR_OPENWEATHER_API_KEY';

  static String weatherEndpoint(double lat, double lon) =>
      '$openWeatherBaseUrl/weather?lat=$lat&lon=$lon&appid=$openWeatherApiKey&units=metric';

  static String weatherByCity(String city) =>
      '$openWeatherBaseUrl/weather?q=$city&appid=$openWeatherApiKey&units=metric';
}
