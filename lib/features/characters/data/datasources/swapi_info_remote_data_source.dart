import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../models/character_model.dart';
import 'character_remote_data_source.dart';

/// Remote data source implementation using swapi.info (alternative mirror).
/// Base URL: https://swapi.info/api/
///
/// Note: swapi.info has slightly different response format.
/// - No pagination wrapper (returns array directly for some endpoints)
/// - Endpoint: /people instead of /people/
class SwapiInfoRemoteDataSource implements CharacterRemoteDataSource {
  final Dio dio;

  static const String baseUrl = 'https://swapi.info/api';

  SwapiInfoRemoteDataSource({required this.dio});

  @override
  Future<List<CharacterModel>> getCharacters({int page = 1}) async {
    try {
      final response = await dio.get(
        '$baseUrl/people/',
        queryParameters: {'page': page},
        options: Options(
          sendTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data;

        // swapi.info may return results differently
        List<dynamic> results;
        if (data is List) {
          results = data;
        } else if (data is Map && data.containsKey('results')) {
          results = data['results'] as List<dynamic>;
        } else {
          results = [];
        }

        return results
            .map((json) => CharacterModel.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        throw ServerException(
          message: 'Failed to fetch characters from swapi.info',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      throw ServerException(
        message: 'swapi.info error: ${e.message}',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<CharacterModel> getCharacterDetail(int id) async {
    try {
      final response = await dio.get(
        '$baseUrl/people/$id/',
        options: Options(
          sendTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      );

      if (response.statusCode == 200) {
        return CharacterModel.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw ServerException(
          message: 'Failed to fetch character $id from swapi.info',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      throw ServerException(
        message: 'swapi.info error: ${e.message}',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<List<CharacterModel>> searchCharacters(String query) async {
    try {
      // swapi.info uses same search param
      final response = await dio.get(
        '$baseUrl/people/',
        queryParameters: {'search': query},
        options: Options(
          sendTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data;

        List<dynamic> results;
        if (data is List) {
          results = data;
        } else if (data is Map && data.containsKey('results')) {
          results = data['results'] as List<dynamic>;
        } else {
          results = [];
        }

        return results
            .map((json) => CharacterModel.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        throw ServerException(
          message: 'Failed to search characters on swapi.info',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      throw ServerException(
        message: 'swapi.info search error: ${e.message}',
        statusCode: e.response?.statusCode,
      );
    }
  }
}
