import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/error/exceptions.dart';
import '../models/character_model.dart';
import 'character_local_data_source.dart';

/// Local data source implementation using SharedPreferences.
///
/// Stores data as JSON strings. Good for simple caching and
/// small datasets. Works on all platforms (web, mobile, desktop).
class SharedPrefsLocalDataSource implements CharacterLocalDataSource {
  final SharedPreferences sharedPreferences;

  static const String _cachedCharactersKey = 'CACHED_CHARACTERS';
  static const String _cachedDetailPrefix = 'CACHED_DETAIL_';
  static const String _cacheTimestampKey = 'CACHE_TIMESTAMP';
  static const String _favoritesKey = 'FAVORITE_CHARACTERS';
  static const Duration _cacheValidDuration = Duration(hours: 1);

  SharedPrefsLocalDataSource({required this.sharedPreferences});

  @override
  Future<List<CharacterModel>> getCachedCharacters() async {
    final jsonString = sharedPreferences.getString(_cachedCharactersKey);
    if (jsonString == null || jsonString.isEmpty) {
      throw const CacheException(message: 'No cached characters found.');
    }

    try {
      final List<dynamic> jsonList = json.decode(jsonString);
      return jsonList
          .map((e) => CharacterModel.fromCacheJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw CacheException(message: 'Failed to parse cached characters: $e');
    }
  }

  @override
  Future<CharacterModel?> getCachedCharacterDetail(int id) async {
    final jsonString = sharedPreferences.getString('$_cachedDetailPrefix$id');
    if (jsonString == null || jsonString.isEmpty) {
      return null;
    }

    try {
      final jsonMap = json.decode(jsonString) as Map<String, dynamic>;
      return CharacterModel.fromCacheJson(jsonMap);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> cacheCharacters(List<CharacterModel> characters) async {
    final jsonList = characters.map((c) => c.toJson()).toList();
    final jsonString = json.encode(jsonList);
    await sharedPreferences.setString(_cachedCharactersKey, jsonString);
    await sharedPreferences.setString(
      _cacheTimestampKey,
      DateTime.now().toIso8601String(),
    );
  }

  @override
  Future<void> cacheCharacterDetail(CharacterModel character) async {
    final jsonString = json.encode(character.toJson());
    await sharedPreferences.setString(
      '$_cachedDetailPrefix${character.id}',
      jsonString,
    );
  }

  @override
  Future<void> clearCache() async {
    await sharedPreferences.remove(_cachedCharactersKey);
    await sharedPreferences.remove(_cacheTimestampKey);
    // Note: individual detail caches are not cleared here for simplicity.
    // In production, iterate over keys with prefix to clear them.
  }

  @override
  Future<bool> isCacheValid() async {
    final timestampStr = sharedPreferences.getString(_cacheTimestampKey);
    if (timestampStr == null) return false;

    try {
      final timestamp = DateTime.parse(timestampStr);
      final now = DateTime.now();
      return now.difference(timestamp) < _cacheValidDuration;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<List<CharacterModel>> getFavorites() async {
    final jsonString = sharedPreferences.getString(_favoritesKey);
    if (jsonString == null || jsonString.isEmpty) return [];

    try {
      final List<dynamic> jsonList = json.decode(jsonString);
      return jsonList
          .map((e) => CharacterModel.fromCacheJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<bool> toggleFavorite(CharacterModel character) async {
    final favorites = await getFavorites();
    final exists = favorites.any((c) => c.id == character.id);

    if (exists) {
      favorites.removeWhere((c) => c.id == character.id);
    } else {
      favorites.add(character);
    }

    final jsonList = favorites.map((c) => c.toJson()).toList();
    await sharedPreferences.setString(_favoritesKey, json.encode(jsonList));
    return !exists; // true = added, false = removed
  }

  @override
  Future<bool> isFavorite(int id) async {
    final favorites = await getFavorites();
    return favorites.any((c) => c.id == id);
  }
}
