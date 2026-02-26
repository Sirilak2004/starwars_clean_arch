import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/character.dart';

/// Abstract repository interface — defined in the Domain layer.
/// The Data layer provides the concrete implementation.
abstract class CharacterRepository {
  /// Fetches a paginated list of characters.
  /// [page] starts from 1.
  Future<Either<Failure, List<Character>>> getCharacters({int page = 1});

  /// Fetches a single character by their [id].
  Future<Either<Failure, Character>> getCharacterDetail(int id);

  /// Searches characters by [query] string.
  Future<Either<Failure, List<Character>>> searchCharacters(String query);

  /// Gets locally saved favorite characters.
  Future<Either<Failure, List<Character>>> getFavorites();

  /// Toggles a character as favorite (add/remove).
  Future<Either<Failure, bool>> toggleFavorite(Character character);

  /// Checks if a character is in favorites.
  Future<Either<Failure, bool>> isFavorite(int id);
}
