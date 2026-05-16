class ClothingItemModel {
  final String id;
  final String userId;
  final String name;
  final String category;
  final String imageUrl;
  final String primaryColor;
  final String? secondaryColor;
  final String style;
  final String season;
  final String formality;
  final List<String> tags;
  final bool isFavorite;
  final int wearCount;
  final DateTime? lastWornAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ClothingItemModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.category,
    required this.imageUrl,
    required this.primaryColor,
    this.secondaryColor,
    required this.style,
    required this.season,
    required this.formality,
    required this.tags,
    this.isFavorite = false,
    this.wearCount = 0,
    this.lastWornAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ClothingItemModel.fromJson(Map<String, dynamic> json) => ClothingItemModel(
        id: json['id'] as String,
        userId: json['userId'] as String,
        name: json['name'] as String,
        category: json['category'] as String,
        imageUrl: json['imageUrl'] as String,
        primaryColor: json['primaryColor'] as String? ?? '#808080',
        secondaryColor: json['secondaryColor'] as String?,
        style: json['style'] as String? ?? 'Casual',
        season: json['season'] as String? ?? 'All',
        formality: json['formality'] as String? ?? 'Casual',
        tags: List<String>.from(json['tags'] as List? ?? []),
        isFavorite: json['isFavorite'] as bool? ?? false,
        wearCount: json['wearCount'] as int? ?? 0,
        lastWornAt: _parseDate(json['lastWornAt']),
        createdAt: _parseDate(json['createdAt']) ?? DateTime.now(),
        updatedAt: _parseDate(json['updatedAt']) ?? DateTime.now(),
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
        'name': name,
        'category': category,
        'imageUrl': imageUrl,
        'primaryColor': primaryColor,
        'secondaryColor': secondaryColor,
        'style': style,
        'season': season,
        'formality': formality,
        'tags': tags,
        'isFavorite': isFavorite,
        'wearCount': wearCount,
        'lastWornAt': lastWornAt?.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  // Sentinel used to distinguish "not provided" from "explicitly set to null"
  // for nullable fields in copyWith.
  static const _remove = Object();

  ClothingItemModel copyWith({
    String? id,
    String? userId,
    String? name,
    String? category,
    String? imageUrl,
    String? primaryColor,
    // Pass _remove to explicitly clear the secondary color.
    Object? secondaryColor = _remove,
    String? style,
    String? season,
    String? formality,
    List<String>? tags,
    bool? isFavorite,
    int? wearCount,
    Object? lastWornAt = _remove,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      ClothingItemModel(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        name: name ?? this.name,
        category: category ?? this.category,
        imageUrl: imageUrl ?? this.imageUrl,
        primaryColor: primaryColor ?? this.primaryColor,
        secondaryColor: identical(secondaryColor, _remove)
            ? this.secondaryColor
            : secondaryColor as String?,
        style: style ?? this.style,
        season: season ?? this.season,
        formality: formality ?? this.formality,
        tags: tags ?? this.tags,
        isFavorite: isFavorite ?? this.isFavorite,
        wearCount: wearCount ?? this.wearCount,
        lastWornAt: identical(lastWornAt, _remove)
            ? this.lastWornAt
            : lastWornAt as DateTime?,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  String get layerType {
    switch (category) {
      case 'T-Shirts':
      case 'Shirts':
      case 'Tops':
        return 'top';
      case 'Trousers':
      case 'Shorts':
      case 'Dresses':
        return 'bottom';
      case 'Jackets':
      case 'Coats':
        return 'outer';
      case 'Shoes':
        return 'shoes';
      default:
        return 'accessory';
    }
  }
}
