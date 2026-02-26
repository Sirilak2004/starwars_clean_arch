import '../../../../core/error/exceptions.dart';
import '../models/character_model.dart';
import 'character_local_data_source.dart';

/// Strategy for choosing between local storage backends.
enum StorageStrategy {
  /// Use Hive as primary, SharedPreferences as fallback.
  hiveFirst,

  /// Use SharedPreferences as primary, Hive as fallback.
  sharedPrefsFirst,

  /// Use Hive for character data, SharedPreferences for favorites/settings.
  selective,
}

/// Combines Hive and SharedPreferences with configurable strategy.
///
/// This dual-storage approach provides resilience — if one storage
/// fails, the other can serve as a fallback.
class DualLocalDataSource implements CharacterLocalDataSource {
  final CharacterLocalDataSource hiveSource;
  final CharacterLocalDataSource sharedPrefsSource;
  final StorageStrategy strategy;

  DualLocalDataSource({
    required this.hiveSource,
    required this.sharedPrefsSource,
    this.strategy = StorageStrategy.selective,
  });

  /// Get the primary and fallback sources based on strategy.
  CharacterLocalDataSource get _primary {
    switch (strategy) {
      case StorageStrategy.hiveFirst:
      case StorageStrategy.selective:
        return hiveSource;
      case StorageStrategy.sharedPrefsFirst:
        return sharedPrefsSource;
    }
  }

  CharacterLocalDataSource get _fallback {
    switch (strategy) {
      case StorageStrategy.hiveFirst:
      case StorageStrategy.selective:
        return sharedPrefsSource;
      case StorageStrategy.sharedPrefsFirst:
        return hiveSource;
    }
  }

  @override
  Future<List<CharacterModel>> getCachedCharacters() async {
    try {
      return await _primary.getCachedCharacters();
    } catch (_) {
      return await _fallback.getCachedCharacters();
    }
  }

  @override
  Future<CharacterModel?> getCachedCharacterDetail(int id) async {
    try {
      final result = await _primary.getCachedCharacterDetail(id);
      if (result != null) return result;
      return await _fallback.getCachedCharacterDetail(id);
    } catch (_) {
      return await _fallback.getCachedCharacterDetail(id);
    }
  }

  @override
  Future<void> cacheCharacters(List<CharacterModel> characters) async {
    // Write to BOTH storage backends for redundancy.
    final futures = [
      _primary.cacheCharacters(characters),
      _fallback.cacheCharacters(characters),
    ];
    await Future.wait(futures.map((f) => f.catchError((_) {})));
  }

  @override
  Future<void> cacheCharacterDetail(CharacterModel character) async {
    final futures = [
      _primary.cacheCharacterDetail(character),
      _fallback.cacheCharacterDetail(character),
    ];
    await Future.wait(futures.map((f) => f.catchError((_) {})));
  }

  @override
  Future<void> clearCache() async {
    await Future.wait([
      _primary.clearCache().catchError((_) {}),
      _fallback.clearCache().catchError((_) {}),
    ]);
  }

  @override
  Future<bool> isCacheValid() async {
    try {
      return await _primary.isCacheValid();
    } catch (_) {
      return await _fallback.isCacheValid();
    }
  }

  // ===== Favorites — In "selective" mode, use SharedPreferences =====

  CharacterLocalDataSource get _favoritesSource {
    if (strategy == StorageStrategy.selective) {
      return sharedPrefsSource;
    }
    return _primary;
  }

  @override
  Future<List<CharacterModel>> getFavorites() async {
    try {
      return await _favoritesSource.getFavorites();
    } catch (_) {
      return await _fallback.getFavorites();
    }
  }

  @override
  Future<bool> toggleFavorite(CharacterModel character) async {
    return await _favoritesSource.toggleFavorite(character);
  }

  @override
  Future<bool> isFavorite(int id) async {
    try {
      return await _favoritesSource.isFavorite(id);
    } catch (_) {
      return false;
    }
  }
}
