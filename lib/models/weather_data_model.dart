class WeatherDataModel {
  final double temperature;
  final double feelsLike;
  final double humidity;
  final String condition;
  final String description;
  final String iconCode;
  final String cityName;
  final double windSpeed;
  final DateTime fetchedAt;

  const WeatherDataModel({
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.condition,
    required this.description,
    required this.iconCode,
    required this.cityName,
    required this.windSpeed,
    required this.fetchedAt,
  });

  factory WeatherDataModel.fromJson(Map<String, dynamic> json) => WeatherDataModel(
        temperature: (json['main']['temp'] as num).toDouble(),
        feelsLike: (json['main']['feels_like'] as num).toDouble(),
        humidity: (json['main']['humidity'] as num).toDouble(),
        condition: (json['weather'] as List).first['main'] as String,
        description: (json['weather'] as List).first['description'] as String,
        iconCode: (json['weather'] as List).first['icon'] as String,
        cityName: json['name'] as String? ?? 'Unknown',
        windSpeed: (json['wind']?['speed'] as num?)?.toDouble() ?? 0,
        fetchedAt: DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'temperature': temperature,
        'feelsLike': feelsLike,
        'humidity': humidity,
        'condition': condition,
        'description': description,
        'iconCode': iconCode,
        'cityName': cityName,
        'windSpeed': windSpeed,
        'fetchedAt': fetchedAt.toIso8601String(),
      };

  /// Determines the appropriate season label based on temperature.
  String get seasonLabel {
    if (temperature >= 28) return 'Hot';
    if (temperature >= 18) return 'Warm';
    if (temperature >= 8) return 'Cool';
    return 'Cold';
  }

  bool get isRainy =>
      condition.toLowerCase().contains('rain') ||
      condition.toLowerCase().contains('drizzle') ||
      condition.toLowerCase().contains('storm');

  bool get isCold => temperature < 10;
  bool get isHot => temperature > 28;
  bool get isWindy => windSpeed > 7;

  String get temperatureDisplay => '${temperature.round()}°C';

  String get weatherSummary {
    if (isRainy) return 'Rainy — layer up and wear waterproof shoes';
    if (isHot) return 'Hot — light, breathable fabrics recommended';
    if (isCold) return 'Cold — bundle up with layers';
    if (isWindy) return 'Windy — consider a jacket';
    return 'Pleasant weather for any style';
  }

  static WeatherDataModel mock() => WeatherDataModel(
        temperature: 22,
        feelsLike: 21,
        humidity: 60,
        condition: 'Clear',
        description: 'clear sky',
        iconCode: '01d',
        cityName: 'Your City',
        windSpeed: 3.5,
        fetchedAt: DateTime.now(),
      );
}
