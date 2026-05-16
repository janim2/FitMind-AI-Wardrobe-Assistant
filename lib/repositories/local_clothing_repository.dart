import 'dart:io';
import 'package:uuid/uuid.dart';
import '../core/utils/image_utils.dart';
import '../models/clothing_item_model.dart';
import '../services/image_processing_service.dart';
import '../services/local_storage_service.dart';

class LocalClothingRepository {
  final LocalStorageService _storage;
  final ImageProcessingService _imageService;
  final _uuid = const Uuid();

  LocalClothingRepository(this._storage, this._imageService);

  Future<ClothingItemModel> addItem({
    required String userId,
    required File imageFile,
    required String category,
    String? customName,
  }) async {
    final compressed = await ImageUtils.compressAndSave(imageFile);
    final metadata = await _imageService.processClothingImage(compressed);

    final id = _uuid.v4();
    final localPath = await _storage.saveImageLocally(
      compressed,
      'clothing/$userId',
      '$id.jpg',
    );

    final name = customName ?? _imageService.generateClothingName(category, metadata.primaryColor);
    final now = DateTime.now();

    final item = ClothingItemModel(
      id: id,
      userId: userId,
      name: name,
      category: category,
      imageUrl: localPath,
      primaryColor: metadata.primaryColor,
      secondaryColor: metadata.secondaryColor,
      style: metadata.estimatedStyle,
      season: metadata.estimatedSeason,
      formality: metadata.estimatedFormality,
      tags: metadata.tags,
      createdAt: now,
      updatedAt: now,
    );

    await _storage.saveClothingItem(item);
    return item;
  }

  Future<void> updateItem(ClothingItemModel item) =>
      _storage.saveClothingItem(item.copyWith(updatedAt: DateTime.now()));

  Future<void> deleteItem(ClothingItemModel item) async {
    await _storage.deleteClothing(item.id);
    await _storage.deleteImageLocally(item.imageUrl);
  }

  Future<List<ClothingItemModel>> getAllItems() => _storage.getAllClothing();

  Future<void> toggleFavorite(ClothingItemModel item) async {
    await _storage.saveClothingItem(
      item.copyWith(isFavorite: !item.isFavorite, updatedAt: DateTime.now()),
    );
  }
}
