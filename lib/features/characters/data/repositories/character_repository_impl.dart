import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/character.dart';
import '../../domain/repositories/character_repository.dart';
import '../datasources/character_local_data_source.dart';
import '../datasources/character_remote_data_source.dart';
import '../models/character_model.dart';

/// Concrete implementation of [CharacterRepository].
///
/// Orchestrates data flow between remote and local data sources:
/// - Online: Fetch from API → cache locally → return data
/// - Offline: Return cached data if available
///
/// This is where the Repository Pattern shines — the domain layer
/// doesn't know anything about APIs, caching, or network state.
class CharacterRepositoryImpl implements CharacterRepository {
  final CharacterRemoteDataSource remoteDataSource;
  final CharacterLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  CharacterRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<Character>>> getCharacters({int page = 1}) async {
    if (await networkInfo.isConnected) {
      try {
        // Online: try cache first if valid
        if (page == 1 && await localDataSource.isCacheValid()) {
          try {
            final cachedCharacters = await localDataSource.getCachedCharacters();
            if (cachedCharacters.isNotEmpty) {
              return Right(cachedCharacters);
            }
          } catch (_) {
            // Cache miss, proceed to fetch from API
          }
        }

        // Fetch from remote
        final remoteCharacters = await remoteDataSource.getCharacters(page: page);

        // Cache the results (only first page for simplicity)
        if (page == 1) {
          await localDataSource.cacheCharacters(remoteCharacters);
        }

        return Right(remoteCharacters);
      } on ServerException catch (e) {
        // API failed, try cache as fallback
        return _getCachedOrFail(e);
      }
    } else {
      // Offline: return cached data
      return _getCachedOrFail(
        const ServerException(message: 'No internet connection'),
      );
    }
  }

  @override
  Future<Either<Failure, Character>> getCharacterDetail(int id) async {
    if (await networkInfo.isConnected) {
      try {
        // Check local cache first
        final cached = await localDataSource.getCachedCharacterDetail(id);
        if (cached != null) {
          return Right(cached);
        }

        // Fetch from remote
        final remoteCharacter = await remoteDataSource.getCharacterDetail(id);

        // Cache the detail
        await localDataSource.cacheCharacterDetail(remoteCharacter);

        return Right(remoteCharacter);
      } on ServerException catch (e) {
        // Try cache on API failure
        final cached = await localDataSource.getCachedCharacterDetail(id);
        if (cached != null) {
          return Right(cached);
        }
        return Left(ServerFailure(
          message: e.message,
          statusCode: e.statusCode,
        ));
      }
    } else {
      // Offline: check cache
      final cached = await localDataSource.getCachedCharacterDetail(id);
      if (cached != null) {
        return Right(cached);
      }
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, List<Character>>> searchCharacters(String query) async {
    if (await networkInfo.isConnected) {
      try {
        final results = await remoteDataSource.searchCharacters(query);
        return Right(results);
      } on ServerException catch (e) {
        return Left(ServerFailure(
          message: e.message,
          statusCode: e.statusCode,
        ));
      }
    } else {
      // Offline: search from cached characters
      try {
        final cached = await localDataSource.getCachedCharacters();
        final filtered = cached
            .where((c) => c.name.toLowerCase().contains(query.toLowerCase()))
            .toList();
        return Right(filtered);
      } on CacheException {
        return const Left(NetworkFailure(
          message: 'No internet and no cached data available.',
        ));
      }
    }
  }

  @override
  Future<Either<Failure, List<Character>>> getFavorites() async {
    try {
      final favorites = await localDataSource.getFavorites();
      return Right(favorites);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, bool>> toggleFavorite(Character character) async {
    try {
      final model = CharacterModel.fromEntity(character);
      final result = await localDataSource.toggleFavorite(model);
      return Right(result);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, bool>> isFavorite(int id) async {
    try {
      final result = await localDataSource.isFavorite(id);
      return Right(result);
    } catch (_) {
      return const Right(false);
    }
  }

  /// Helper: try to get cached characters, or return failure.
  Future<Either<Failure, List<Character>>> _getCachedOrFail(
    ServerException originalError,
  ) async {
    try {
      final cachedCharacters = await localDataSource.getCachedCharacters();
      return Right(cachedCharacters);
    } on CacheException {
      return Left(ServerFailure(
        message: originalError.message,
        statusCode: originalError.statusCode,
      ));
    }
  }
}
