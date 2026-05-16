import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart' hide DatabaseException;
import '../core/errors/exceptions.dart';
import '../models/clothing_item_model.dart';
import '../models/outfit_model.dart';
import '../models/outfit_history_entry.dart';
import '../models/user_model.dart';

class LocalStorageService {
  static LocalStorageService? _instance;
  static Database? _db;

  LocalStorageService._();

  factory LocalStorageService() {
    _instance ??= LocalStorageService._();
    return _instance!;
  }

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dir = await getDatabasesPath();
    final path = p.join(dir, 'fitmind.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        data TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE clothing (
        id TEXT PRIMARY KEY,
        data TEXT NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE outfits (
        id TEXT PRIMARY KEY,
        data TEXT NOT NULL,
        is_favorite INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE history (
        id TEXT PRIMARY KEY,
        data TEXT NOT NULL,
        worn_at INTEGER NOT NULL
      )
    ''');
  }

  // ─── Image Storage ────────────────────────────────────────────────────────

  Future<String> saveImageLocally(File file, String subfolder, String filename) async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final dir = Directory(p.join(appDir.path, subfolder));
      if (!dir.existsSync()) dir.createSync(recursive: true);
      final dest = File(p.join(dir.path, filename));
      await file.copy(dest.path);
      return dest.path;
    } catch (e) {
      throw StorageException('Failed to save image locally: $e');
    }
  }

  Future<void> deleteImageLocally(String filePath) async {
    try {
      final file = File(filePath);
      if (file.existsSync()) await file.delete();
    } catch (_) {}
  }

  // ─── User ─────────────────────────────────────────────────────────────────

  Future<void> saveUser(UserModel user) async {
    try {
      final db = await database;
      await db.insert(
        'users',
        {'id': user.id, 'data': jsonEncode(user.toJson())},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      throw DatabaseException('Failed to save user: $e');
    }
  }

  Future<UserModel?> getUser(String userId) async {
    try {
      final db = await database;
      final rows = await db.query('users', where: 'id = ?', whereArgs: [userId]);
      if (rows.isEmpty) return null;
      final json = jsonDecode(rows.first['data'] as String) as Map<String, dynamic>;
      return UserModel.fromJson(json);
    } catch (e) {
      throw DatabaseException('Failed to get user: $e');
    }
  }

  // ─── Clothing ─────────────────────────────────────────────────────────────

  Future<void> saveClothingItem(ClothingItemModel item) async {
    try {
      final db = await database;
      await db.insert(
        'clothing',
        {
          'id': item.id,
          'data': jsonEncode(item.toJson()),
          'created_at': item.createdAt.millisecondsSinceEpoch,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      throw DatabaseException('Failed to save clothing: $e');
    }
  }

  Future<List<ClothingItemModel>> getAllClothing() async {
    try {
      final db = await database;
      final rows = await db.query('clothing', orderBy: 'created_at DESC');
      return rows.map((r) {
        final json = jsonDecode(r['data'] as String) as Map<String, dynamic>;
        return ClothingItemModel.fromJson(json);
      }).toList();
    } catch (e) {
      throw DatabaseException('Failed to get clothing: $e');
    }
  }

  Future<void> deleteClothing(String id) async {
    try {
      final db = await database;
      final deleted = await db.delete('clothing', where: 'id = ?', whereArgs: [id]);
      if (deleted == 0) {
        throw DatabaseException('Clothing item not found: $id');
      }
    } catch (e) {
      if (e is DatabaseException) rethrow;
      throw DatabaseException('Failed to delete clothing: $e');
    }
  }

  // ─── Outfits ──────────────────────────────────────────────────────────────

  Future<void> saveOutfit(OutfitModel outfit) async {
    try {
      final db = await database;
      await db.insert(
        'outfits',
        {
          'id': outfit.id,
          'data': jsonEncode(outfit.toJson()),
          'is_favorite': outfit.isFavorite ? 1 : 0,
          'created_at': outfit.createdAt.millisecondsSinceEpoch,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      throw DatabaseException('Failed to save outfit: $e');
    }
  }

  Future<List<OutfitModel>> getFavoriteOutfits() async {
    try {
      final db = await database;
      final rows = await db.query(
        'outfits',
        where: 'is_favorite = 1',
        orderBy: 'created_at DESC',
      );
      return rows.map((r) {
        final json = jsonDecode(r['data'] as String) as Map<String, dynamic>;
        return OutfitModel.fromJson(json);
      }).toList();
    } catch (e) {
      throw DatabaseException('Failed to get favorite outfits: $e');
    }
  }

  Future<void> toggleOutfitFavorite(String id, bool isFavorite) async {
    try {
      final db = await database;
      // First fetch current data to update the json blob too
      final rows = await db.query('outfits', where: 'id = ?', whereArgs: [id]);
      if (rows.isEmpty) return;
      final json = jsonDecode(rows.first['data'] as String) as Map<String, dynamic>;
      json['isFavorite'] = isFavorite;
      await db.update(
        'outfits',
        {'data': jsonEncode(json), 'is_favorite': isFavorite ? 1 : 0},
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      throw DatabaseException('Failed to toggle favorite: $e');
    }
  }

  // ─── History ──────────────────────────────────────────────────────────────

  Future<void> saveHistoryEntry(OutfitHistoryEntry entry) async {
    try {
      final db = await database;
      await db.insert(
        'history',
        {
          'id': entry.id,
          'data': jsonEncode(entry.toJson()),
          'worn_at': entry.wornAt.millisecondsSinceEpoch,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      throw DatabaseException('Failed to save history: $e');
    }
  }

  Future<List<OutfitHistoryEntry>> getHistory({int limit = 50}) async {
    try {
      final db = await database;
      final rows = await db.query(
        'history',
        orderBy: 'worn_at DESC',
        limit: limit,
      );
      return rows.map((r) {
        final json = jsonDecode(r['data'] as String) as Map<String, dynamic>;
        return OutfitHistoryEntry.fromJson(json);
      }).toList();
    } catch (e) {
      throw DatabaseException('Failed to get history: $e');
    }
  }

  // ─── Recent outfit item IDs (last 7 days) ─────────────────────────────────

  Future<List<String>> getRecentOutfitItemIds() async {
    try {
      final cutoff = DateTime.now().subtract(const Duration(days: 7));
      final db = await database;
      final rows = await db.query(
        'history',
        where: 'worn_at > ?',
        whereArgs: [cutoff.millisecondsSinceEpoch],
      );
      final ids = <String>[];
      for (final r in rows) {
        final json = jsonDecode(r['data'] as String) as Map<String, dynamic>;
        final itemIds = List<String>.from(json['clothingItemIds'] as List? ?? []);
        ids.addAll(itemIds);
      }
      return ids;
    } catch (e) {
      return [];
    }
  }
}
