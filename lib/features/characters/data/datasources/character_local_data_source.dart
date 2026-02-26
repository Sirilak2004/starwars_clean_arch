import '../models/character_model.dart';

/// Abstract interface for local data sources (caching layer).
/// Both SharedPreferences and Hive implementations conform to this.
abstract class CharacterLocalDataSource {
  /// Gets the cached list of characters.
  /// Throws [CacheException] if no cached data is present.
  Future<List<CharacterModel>> getCachedCharacters();

  /// Gets a cached character detail by [id].
  /// Throws [CacheException] if not found.
  Future<CharacterModel?> getCachedCharacterDetail(int id);

  /// Caches a list of characters.
  Future<void> cacheCharacters(List<CharacterModel> characters);

  /// Caches a single character detail.
  Future<void> cacheCharacterDetail(CharacterModel character);

  /// Clears all cached character data.
  Future<void> clearCache();

  /// Checks if cached data is still valid (not expired).
  Future<bool> isCacheValid();

  /// Gets all favorite characters.
  Future<List<CharacterModel>> getFavorites();

  /// Adds or removes a character from favorites.
  /// Returns true if added, false if removed.
  Future<bool> toggleFavorite(CharacterModel character);

  /// Checks if a character is in favorites.
  Future<bool> isFavorite(int id);
}
