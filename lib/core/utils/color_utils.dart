import 'dart:math';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;

class ColorUtils {
  /// Extracts the dominant colors from an image as hex strings.
  static List<String> extractDominantColors(img.Image image, {int count = 3}) {
    final colorMap = <int, int>{};
    final downsampled = img.copyResize(image, width: 100, height: 100);

    for (int y = 0; y < downsampled.height; y++) {
      for (int x = 0; x < downsampled.width; x++) {
        final pixel = downsampled.getPixel(x, y);
        final r = (pixel.r.toInt() >> 5) << 5;
        final g = (pixel.g.toInt() >> 5) << 5;
        final b = (pixel.b.toInt() >> 5) << 5;
        final quantized = (r << 16) | (g << 8) | b;
        colorMap[quantized] = (colorMap[quantized] ?? 0) + 1;
      }
    }

    final sorted = colorMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return sorted.take(count).map((e) => '#${e.key.toRadixString(16).padLeft(6, '0').toUpperCase()}').toList();
  }

  /// Converts a hex color string to a Flutter Color object.
  static Color hexToColor(String hex) {
    final cleaned = hex.replaceAll('#', '');
    final value = int.parse(cleaned, radix: 16);
    return Color(0xFF000000 | value);
  }

  /// Converts a Flutter Color to a hex string.
  static String colorToHex(Color color) {
    return '#${color.toARGB32().toRadixString(16).substring(2).toUpperCase()}';
  }

  /// Determines whether a color is light or dark.
  static bool isLightColor(Color color) {
    final luminance = color.computeLuminance();
    return luminance > 0.5;
  }

  /// Calculates the color harmony score between two hex colors (0.0 - 1.0).
  static double colorHarmonyScore(String hex1, String hex2) {
    final c1 = hexToColor(hex1);
    final c2 = hexToColor(hex2);

    final hsl1 = HSLColor.fromColor(c1);
    final hsl2 = HSLColor.fromColor(c2);

    final hueDiff = (hsl1.hue - hsl2.hue).abs();
    final satDiff = (hsl1.saturation - hsl2.saturation).abs();
    final lightDiff = (hsl1.lightness - hsl2.lightness).abs();

    // Score complementary colors (180° apart) and analogous (0-30°) highly
    double hueScore;
    if (hueDiff < 30 || (360 - hueDiff) < 30) {
      hueScore = 0.9; // analogous
    } else if ((hueDiff - 180).abs() < 30) {
      hueScore = 1.0; // complementary
    } else if ((hueDiff - 120).abs() < 30 || (hueDiff - 240).abs() < 30) {
      hueScore = 0.8; // triadic
    } else {
      hueScore = max(0.2, 1 - (hueDiff / 180));
    }

    final satScore = 1 - satDiff;
    final lightScore = 1 - lightDiff;

    return (hueScore * 0.6 + satScore * 0.2 + lightScore * 0.2).clamp(0.0, 1.0);
  }

  /// Returns true if the color is considered neutral (black, white, grey, beige, navy).
  static bool isNeutralColor(String hex) {
    final color = hexToColor(hex);
    final hsl = HSLColor.fromColor(color);
    return hsl.saturation < 0.15 || hsl.lightness < 0.1 || hsl.lightness > 0.9;
  }

  /// Estimates the season/temperature suitability of a color.
  static String colorSeason(String hex) {
    final color = hexToColor(hex);
    final hsl = HSLColor.fromColor(color);
    final hue = hsl.hue;

    if (hsl.lightness < 0.2) return 'All';
    if (hsl.lightness > 0.85 || hsl.saturation < 0.1) return 'All';

    if (hue >= 0 && hue < 60) return 'Hot';
    if (hue >= 60 && hue < 150) return 'Warm';
    if (hue >= 150 && hue < 270) return 'Cool';
    return 'Cold';
  }
}
