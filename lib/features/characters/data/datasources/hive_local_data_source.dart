import 'package:hive/hive.dart';

import '../../../../core/error/exceptions.dart';
import '../models/character_model.dart';
import 'character_local_data_source.dart';

/// Local data source implementation using Hive NoSQL database.
///
/// Stores data as Maps in Hive boxes. Better for structured data
/// and larger datasets. Works on web, mobile, and desktop.
class HiveLocalDataSource implements CharacterLocalDataSource {
  static const String characterBoxName = 'characters';
  static const String detailBoxName = 'character_details';
  static const String favoritesBoxName = 'favorites';
  static const String metaBoxName = 'cache_meta';
  static const String cacheTimestampKey = 'cache_timestamp';
  static const Duration cacheValidDuration = Duration(hours: 1);

  /// Initialize Hive boxes. Call once at app startup.
  static Future<void> initBoxes() async {
    await Hive.openBox<Map>(characterBoxName);
    await Hive.openBox<Map>(detailBoxName);
    await Hive.openBox<Map>(favoritesBoxName);
    await Hive.openBox(metaBoxName);
  }

  Box<Map> get _characterBox => Hive.box<Map>(characterBoxName);
  Box<Map> get _detailBox => Hive.box<Map>(detailBoxName);
  Box<Map> get _favoritesBox => Hive.box<Map>(favoritesBoxName);
  Box get _metaBox => Hive.box(metaBoxName);

  @override
  Future<List<CharacterModel>> getCachedCharacters() async {
    try {
      if (_characterBox.isEmpty) {
        throw const CacheException(message: 'No cached characters in Hive.');
      }

      return _characterBox.values
          .map((map) => CharacterModel.fromCacheJson(Map<String, dynamic>.from(map)))
          .toList();
    } catch (e) {
      if (e is CacheException) rethrow;
      throw CacheException(message: 'Hive read error: $e');
    }
  }

  @override
  Future<CharacterModel?> getCachedCharacterDetail(int id) async {
    try {
      final map = _detailBox.get(id.toString());
      if (map == null) return null;
      return CharacterModel.fromCacheJson(Map<String, dynamic>.from(map));
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> cacheCharacters(List<CharacterModel> characters) async {
    await _characterBox.clear();
    for (final character in characters) {
      await _characterBox.put(
        character.id.toString(),
        character.toJson(),
      );
    }
    await _metaBox.put(cacheTimestampKey, DateTime.now().toIso8601String());
  }

  @override
  Future<void> cacheCharacterDetail(CharacterModel character) async {
    await _detailBox.put(
      character.id.toString(),
      character.toJson(),
    );
  }

  @override
  Future<void> clearCache() async {
    await _characterBox.clear();
    await _detailBox.clear();
    await _metaBox.delete(cacheTimestampKey);
  }

  @override
  Future<bool> isCacheValid() async {
    final timestampStr = _metaBox.get(cacheTimestampKey) as String?;
    if (timestampStr == null) return false;

    try {
      final timestamp = DateTime.parse(timestampStr);
      return DateTime.now().difference(timestamp) < cacheValidDuration;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<List<CharacterModel>> getFavorites() async {
    try {
      return _favoritesBox.values
          .map((map) => CharacterModel.fromCacheJson(Map<String, dynamic>.from(map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<bool> toggleFavorite(CharacterModel character) async {
    final key = character.id.toString();
    final exists = _favoritesBox.containsKey(key);

    if (exists) {
      await _favoritesBox.delete(key);
      return false; // removed
    } else {
      await _favoritesBox.put(key, character.toJson());
      return true; // added
    }
  }

  @override
  Future<bool> isFavorite(int id) async {
    return _favoritesBox.containsKey(id.toString());
  }
}
