import 'outfit_model.dart';

class OutfitHistoryEntry {
  final String id;
  final String userId;
  final String outfitId;
  final OutfitModel? outfit;
  final DateTime wornAt;
  final String? notes;
  final double? rating;

  const OutfitHistoryEntry({
    required this.id,
    required this.userId,
    required this.outfitId,
    this.outfit,
    required this.wornAt,
    this.notes,
    this.rating,
  });

  factory OutfitHistoryEntry.fromJson(Map<String, dynamic> json, {OutfitModel? outfit}) =>
      OutfitHistoryEntry(
        id: json['id'] as String,
        userId: json['userId'] as String,
        outfitId: json['outfitId'] as String,
        outfit: outfit,
        wornAt: _parseDate(json['wornAt']) ?? DateTime.now(),
        notes: json['notes'] as String?,
        rating: (json['rating'] as num?)?.toDouble(),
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
        'outfitId': outfitId,
        'wornAt': wornAt.toIso8601String(),
        'notes': notes,
        'rating': rating,
      };

  OutfitHistoryEntry copyWith({
    String? id,
    String? userId,
    String? outfitId,
    OutfitModel? outfit,
    DateTime? wornAt,
    String? notes,
    double? rating,
  }) =>
      OutfitHistoryEntry(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        outfitId: outfitId ?? this.outfitId,
        outfit: outfit ?? this.outfit,
        wornAt: wornAt ?? this.wornAt,
        notes: notes ?? this.notes,
        rating: rating ?? this.rating,
      );
}
