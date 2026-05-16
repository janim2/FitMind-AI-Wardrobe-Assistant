import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../constants/app_constants.dart';

class ImageUtils {
  /// Compresses an image file and returns the compressed bytes.
  static Future<Uint8List> compressImage(File file) async {
    final result = await FlutterImageCompress.compressWithFile(
      file.absolute.path,
      minWidth: AppConstants.maxImageWidth,
      minHeight: AppConstants.maxImageHeight,
      quality: AppConstants.imageQuality,
    );
    return result ?? await file.readAsBytes();
  }

  /// Compresses an image and saves it to a temp file, returns the temp file.
  static Future<File> compressAndSave(File file) async {
    final dir = await getTemporaryDirectory();
    final extension = p.extension(file.path);
    final destPath = '${dir.path}/compressed_${DateTime.now().millisecondsSinceEpoch}$extension';

    final result = await FlutterImageCompress.compressAndGetFile(
      file.absolute.path,
      destPath,
      minWidth: AppConstants.maxImageWidth,
      minHeight: AppConstants.maxImageHeight,
      quality: AppConstants.imageQuality,
    );

    return File(result?.path ?? file.path);
  }

  /// Loads an img.Image from a file for processing.
  static Future<img.Image?> loadImage(File file) async {
    final bytes = await file.readAsBytes();
    return img.decodeImage(bytes);
  }

  /// Decodes image bytes into an img.Image.
  static img.Image? decodeBytes(Uint8List bytes) {
    return img.decodeImage(bytes);
  }

  /// Generates a unique filename for storage upload.
  static String generateFilename(String userId, String category) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return '${userId}_${category}_$timestamp.jpg';
  }

  /// Returns a placeholder color based on clothing category.
  static Color placeholderColor(String category) {
    const colors = {
      'Tops': Color(0xFFE8D5C4),
      'T-Shirts': Color(0xFFD4E8C2),
      'Shirts': Color(0xFFC2D4E8),
      'Jackets': Color(0xFFE8C2C2),
      'Coats': Color(0xFFD4C2E8),
      'Trousers': Color(0xFFE8E4C2),
      'Shorts': Color(0xFFC2E8E4),
      'Shoes': Color(0xFFE8C2E4),
      'Accessories': Color(0xFFF0E6D3),
      'Dresses': Color(0xFFF5D5E8),
      'Activewear': Color(0xFFD5F5E8),
    };
    return colors[category] ?? const Color(0xFFE0E0E0);
  }
}
