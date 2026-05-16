import 'clothing_item_model.dart';

class OutfitModel {
  final String id;
  final String userId;
  final List<String> clothingItemIds;
  final List<ClothingItemModel> clothingItems;
  final double score;
  final String occasion;
  final String season;
  final List<String> matchReasons;
  final bool isFavorite;
  final int wearCount;
  final DateTime? lastWornAt;
  final DateTime createdAt;

  const OutfitModel({
    required this.id,
    required this.userId,
    required this.clothingItemIds,
    required this.clothingItems,
    required this.score,
    required this.occasion,
    required this.season,
    required this.matchReasons,
    this.isFavorite = false,
    this.wearCount = 0,
    this.lastWornAt,
    required this.createdAt,
  });

  factory OutfitModel.fromJson(Map<String, dynamic> json, {List<ClothingItemModel>? items}) =>
      OutfitModel(
        id: json['id'] as String,
        userId: json['userId'] as String,
        clothingItemIds: List<String>.from(json['clothingItemIds'] as List? ?? []),
        clothingItems: items ?? [],
        score: (json['score'] as num?)?.toDouble() ?? 0.0,
        occasion: json['occasion'] as String? ?? 'Casual',
        season: json['season'] as String? ?? 'All',
        matchReasons: List<String>.from(json['matchReasons'] as List? ?? []),
        isFavorite: json['isFavorite'] as bool? ?? false,
        wearCount: json['wearCount'] as int? ?? 0,
        lastWornAt: _parseDate(json['lastWornAt']),
        createdAt: _parseDate(json['createdAt']) ?? DateTime.now(),
      );

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    try {
      return (value as dynamic).toDate() as DateTime;
    } catch (_) {
      return DateTime.tryParse(value.toString());
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'clothingItemIds': clothingItemIds,
        'score': score,
        'occasion': occasion,
        'season': season,
        'matchReasons': matchReasons,
        'isFavorite': isFavorite,
        'wearCount': wearCount,
        'lastWornAt': lastWornAt?.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
      };

  OutfitModel copyWith({
    String? id,
    String? userId,
    List<String>? clothingItemIds,
    List<ClothingItemModel>? clothingItems,
    double? score,
    String? occasion,
    String? season,
    List<String>? matchReasons,
    bool? isFavorite,
    int? wearCount,
    DateTime? lastWornAt,
    DateTime? createdAt,
  }) =>
      OutfitModel(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        clothingItemIds: clothingItemIds ?? this.clothingItemIds,
        clothingItems: clothingItems ?? this.clothingItems,
        score: score ?? this.score,
        occasion: occasion ?? this.occasion,
        season: season ?? this.season,
        matchReasons: matchReasons ?? this.matchReasons,
        isFavorite: isFavorite ?? this.isFavorite,
        wearCount: wearCount ?? this.wearCount,
        lastWornAt: lastWornAt ?? this.lastWornAt,
        createdAt: createdAt ?? this.createdAt,
      );

  String get scoreLabel {
    if (score >= 0.8) return 'Excellent';
    if (score >= 0.6) return 'Great';
    if (score >= 0.4) return 'Good';
    return 'Fair';
  }

  int get scorePercent => (score * 100).round();
}
