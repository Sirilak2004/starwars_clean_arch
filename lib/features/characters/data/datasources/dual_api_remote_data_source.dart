import '../../../../core/error/exceptions.dart';
import '../models/character_model.dart';
import 'character_remote_data_source.dart';

/// Strategy for choosing between two API sources.
enum ApiStrategy {
  /// Try primary (swapi.dev) first; if it fails, fallback to secondary (swapi.info).
  fallback,

  /// Race both APIs concurrently; return whichever responds first.
  race,

  /// Always use swapi.dev only.
  primaryOnly,

  /// Always use swapi.info only.
  secondaryOnly,
}

/// Combines two remote data sources with configurable strategy.
///
/// This demonstrates the Repository Pattern's power — the consumer
/// doesn't know (or care) which API is being used.
class DualApiRemoteDataSource implements CharacterRemoteDataSource {
  final CharacterRemoteDataSource swapiDev;
  final CharacterRemoteDataSource swapiInfo;
  final ApiStrategy strategy;

  DualApiRemoteDataSource({
    required this.swapiDev,
    required this.swapiInfo,
    this.strategy = ApiStrategy.fallback,
  });

  @override
  Future<List<CharacterModel>> getCharacters({int page = 1}) async {
    switch (strategy) {
      case ApiStrategy.fallback:
        return _fallback(
          () => swapiDev.getCharacters(page: page),
          () => swapiInfo.getCharacters(page: page),
        );
      case ApiStrategy.race:
        return _race(
          () => swapiDev.getCharacters(page: page),
          () => swapiInfo.getCharacters(page: page),
        );
      case ApiStrategy.primaryOnly:
        return swapiDev.getCharacters(page: page);
      case ApiStrategy.secondaryOnly:
        return swapiInfo.getCharacters(page: page);
    }
  }

  @override
  Future<CharacterModel> getCharacterDetail(int id) async {
    switch (strategy) {
      case ApiStrategy.fallback:
        return _fallback(
          () => swapiDev.getCharacterDetail(id),
          () => swapiInfo.getCharacterDetail(id),
        );
      case ApiStrategy.race:
        return _race(
          () => swapiDev.getCharacterDetail(id),
          () => swapiInfo.getCharacterDetail(id),
        );
      case ApiStrategy.primaryOnly:
        return swapiDev.getCharacterDetail(id);
      case ApiStrategy.secondaryOnly:
        return swapiInfo.getCharacterDetail(id);
    }
  }

  @override
  Future<List<CharacterModel>> searchCharacters(String query) async {
    switch (strategy) {
      case ApiStrategy.fallback:
        return _fallback(
          () => swapiDev.searchCharacters(query),
          () => swapiInfo.searchCharacters(query),
        );
      case ApiStrategy.race:
        return _race(
          () => swapiDev.searchCharacters(query),
          () => swapiInfo.searchCharacters(query),
        );
      case ApiStrategy.primaryOnly:
        return swapiDev.searchCharacters(query);
      case ApiStrategy.secondaryOnly:
        return swapiInfo.searchCharacters(query);
    }
  }

  /// Fallback strategy: try primary first, then secondary on failure.
  Future<T> _fallback<T>(
    Future<T> Function() primary,
    Future<T> Function() secondary,
  ) async {
    try {
      return await primary();
    } on ServerException {
      // Primary failed, try secondary
      return await secondary();
    } catch (_) {
      // Any other error, try secondary
      return await secondary();
    }
  }

  /// Race strategy: fire both concurrently, return the fastest.
  Future<T> _race<T>(
    Future<T> Function() primary,
    Future<T> Function() secondary,
  ) async {
    try {
      final result = await Future.any([
        primary(),
        secondary(),
      ]);
      return result;
    } catch (e) {
      // If both fail from Future.any, try fallback
      return _fallback(primary, secondary);
    }
  }
}
