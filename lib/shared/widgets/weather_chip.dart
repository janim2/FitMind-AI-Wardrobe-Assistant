import 'package:flutter/material.dart';
import '../../models/weather_data_model.dart';
import '../../theme/app_colors.dart';

class WeatherChip extends StatelessWidget {
  final WeatherDataModel weather;

  const WeatherChip({super.key, required this.weather});

  IconData get _icon {
    final condition = weather.condition.toLowerCase();
    if (condition.contains('rain') || condition.contains('drizzle')) return Icons.grain;
    if (condition.contains('snow')) return Icons.ac_unit;
    if (condition.contains('cloud')) return Icons.cloud_outlined;
    if (condition.contains('thunder') || condition.contains('storm')) return Icons.flash_on;
    if (condition.contains('clear')) return Icons.wb_sunny_outlined;
    return Icons.cloud_outlined;
  }

  Color get _color {
    if (weather.isHot) return AppColors.warning;
    if (weather.isCold) return AppColors.info;
    if (weather.isRainy) return AppColors.textSecondaryLight;
    return AppColors.success;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: _color.withAlpha(20),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _color.withAlpha(60)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon, size: 16, color: _color),
          const SizedBox(width: 6),
          Text(
            '${weather.temperatureDisplay}  ${weather.cityName}',
            style: theme.textTheme.labelMedium?.copyWith(color: _color),
          ),
        ],
      ),
    );
  }
}
