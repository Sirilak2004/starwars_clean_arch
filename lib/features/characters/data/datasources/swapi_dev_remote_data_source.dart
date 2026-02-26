import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../models/character_model.dart';
import 'character_remote_data_source.dart';

/// Remote data source implementation using swapi.dev
/// Base URL: https://swapi.dev/api/
class SwapiDevRemoteDataSource implements CharacterRemoteDataSource {
  final Dio dio;

  static const String baseUrl = 'https://swapi.dev/api';

  SwapiDevRemoteDataSource({required this.dio});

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
        final results = data['results'] as List<dynamic>;
        return results
            .map((json) => CharacterModel.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        throw ServerException(
          message: 'Failed to fetch characters from swapi.dev',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      throw ServerException(
        message: 'swapi.dev error: ${e.message}',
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
          message: 'Failed to fetch character $id from swapi.dev',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      throw ServerException(
        message: 'swapi.dev error: ${e.message}',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<List<CharacterModel>> searchCharacters(String query) async {
    try {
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
        final results = data['results'] as List<dynamic>;
        return results
            .map((json) => CharacterModel.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        throw ServerException(
          message: 'Failed to search characters on swapi.dev',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      throw ServerException(
        message: 'swapi.dev search error: ${e.message}',
        statusCode: e.response?.statusCode,
      );
    }
  }
}
