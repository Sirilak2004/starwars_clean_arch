import '../models/character_model.dart';

/// Abstract interface for remote data sources.
/// Both swapi.dev and swapi.info implementations will conform to this.
abstract class CharacterRemoteDataSource {
  /// Fetches paginated list of characters from API.
  /// Throws [ServerException] on failure.
  Future<List<CharacterModel>> getCharacters({int page = 1});

  /// Fetches a single character by [id].
  /// Throws [ServerException] on failure.
  Future<CharacterModel> getCharacterDetail(int id);

  /// Searches characters by [query].
  /// Throws [ServerException] on failure.
  Future<List<CharacterModel>> searchCharacters(String query);
}
