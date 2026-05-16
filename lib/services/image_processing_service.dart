import 'dart:io';
import 'dart:math';
import '../core/errors/exceptions.dart';
import '../core/utils/color_utils.dart';
import '../core/utils/image_utils.dart';

class ClothingMetadata {
  final String primaryColor;
  final String? secondaryColor;
  final List<String> dominantColors;
  final String estimatedStyle;
  final String estimatedSeason;
  final String estimatedFormality;
  final List<String> tags;

  const ClothingMetadata({
    required this.primaryColor,
    this.secondaryColor,
    required this.dominantColors,
    required this.estimatedStyle,
    required this.estimatedSeason,
    required this.estimatedFormality,
    required this.tags,
  });
}

class ImageProcessingService {
  /// Processes a clothing image and extracts metadata.
  Future<ClothingMetadata> processClothingImage(File imageFile) async {
    try {
      final image = await ImageUtils.loadImage(imageFile);
      if (image == null) throw ImageProcessingException('Could not decode image');

      final dominantColors = ColorUtils.extractDominantColors(image, count: 3);
      final primaryColor = dominantColors.isNotEmpty ? dominantColors.first : '#808080';
      final secondaryColor = dominantColors.length > 1 ? dominantColors[1] : null;

      final style = _estimateStyle(primaryColor, dominantColors);
      final season = _estimateSeason(primaryColor, dominantColors);
      final formality = _estimateFormality(primaryColor);
      final tags = _generateTags(primaryColor, dominantColors, style, season);

      return ClothingMetadata(
        primaryColor: primaryColor,
        secondaryColor: secondaryColor,
        dominantColors: dominantColors,
        estimatedStyle: style,
        estimatedSeason: season,
        estimatedFormality: formality,
        tags: tags,
      );
    } catch (e) {
      if (e is ImageProcessingException) rethrow;
      throw ImageProcessingException('Image processing failed: $e');
    }
  }

  String _estimateStyle(String primaryColor, List<String> colors) {
    final isNeutral = ColorUtils.isNeutralColor(primaryColor);
    final colorCount = colors.where((c) => !ColorUtils.isNeutralColor(c)).length;

    if (isNeutral && colorCount == 0) return 'Minimalist';
    if (colorCount > 2) return 'Casual';
    if (isNeutral) return 'Smart Casual';
    return 'Casual';
  }

  String _estimateSeason(String primaryColor, List<String> colors) {
    final seasons = colors.map(ColorUtils.colorSeason).toList();
    // Return the most common season
    final freq = <String, int>{};
    for (final s in seasons) {
      freq[s] = (freq[s] ?? 0) + 1;
    }
    return freq.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }

  String _estimateFormality(String primaryColor) {
    final isNeutral = ColorUtils.isNeutralColor(primaryColor);
    if (isNeutral) return 'Smart Casual';
    return 'Casual';
  }

  List<String> _generateTags(
    String primaryColor,
    List<String> colors,
    String style,
    String season,
  ) {
    final tags = <String>{};
    tags.add(style.toLowerCase());
    tags.add(season.toLowerCase());

    if (ColorUtils.isNeutralColor(primaryColor)) tags.add('neutral');
    if (ColorUtils.isLightColor(ColorUtils.hexToColor(primaryColor))) {
      tags.add('light');
    } else {
      tags.add('dark');
    }

    final rng = Random();
    final extraTags = ['everyday', 'versatile', 'classic', 'modern', 'timeless'];
    tags.add(extraTags[rng.nextInt(extraTags.length)]);

    return tags.toList();
  }

  /// Generates a suggested name for the clothing item based on category and color.
  String generateClothingName(String category, String primaryColor) {
    final colorName = _colorName(primaryColor);
    return '$colorName $category';
  }

  String _colorName(String hex) {
    final color = ColorUtils.hexToColor(hex);
    final r = (color.r * 255).round();
    final g = (color.g * 255).round();
    final b = (color.b * 255).round();

    if (r > 200 && g < 100 && b < 100) return 'Red';
    if (r < 100 && g > 150 && b < 100) return 'Green';
    if (r < 100 && g < 100 && b > 200) return 'Blue';
    if (r > 200 && g > 200 && b < 100) return 'Yellow';
    if (r > 200 && g < 100 && b > 200) return 'Purple';
    if (r > 200 && g > 100 && b < 100) return 'Orange';
    if (r > 200 && g > 200 && b > 200) return 'White';
    if (r < 60 && g < 60 && b < 60) return 'Black';
    if ((r - g).abs() < 30 && (g - b).abs() < 30) return 'Grey';
    if (r > 150 && g > 120 && b < 100) return 'Brown';
    if (r > 180 && g > 140 && b > 120) return 'Beige';
    return 'Classic';
  }
}
