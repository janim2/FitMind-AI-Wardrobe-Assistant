class UserModel {
  final String id;
  final String email;
  final String name;
  final String? avatarUrl;
  final String gender;
  final String preferredStyle;
  final String weatherRegion;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserModel({
    required this.id,
    required this.email,
    required this.name,
    this.avatarUrl,
    required this.gender,
    required this.preferredStyle,
    required this.weatherRegion,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as String,
        email: json['email'] as String,
        name: json['name'] as String,
        avatarUrl: json['avatarUrl'] as String?,
        gender: json['gender'] as String? ?? 'Prefer not to say',
        preferredStyle: json['preferredStyle'] as String? ?? 'Casual',
        weatherRegion: json['weatherRegion'] as String? ?? 'Temperate',
        createdAt: _parseDate(json['createdAt']),
        updatedAt: _parseDate(json['updatedAt']),
      );

  static DateTime _parseDate(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;
    // Firestore Timestamp
    try {
      return (value as dynamic).toDate() as DateTime;
    } catch (_) {
      return DateTime.tryParse(value.toString()) ?? DateTime.now();
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'name': name,
        'avatarUrl': avatarUrl,
        'gender': gender,
        'preferredStyle': preferredStyle,
        'weatherRegion': weatherRegion,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  UserModel copyWith({
    String? id,
    String? email,
    String? name,
    String? avatarUrl,
    String? gender,
    String? preferredStyle,
    String? weatherRegion,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      UserModel(
        id: id ?? this.id,
        email: email ?? this.email,
        name: name ?? this.name,
        avatarUrl: avatarUrl ?? this.avatarUrl,
        gender: gender ?? this.gender,
        preferredStyle: preferredStyle ?? this.preferredStyle,
        weatherRegion: weatherRegion ?? this.weatherRegion,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}
