/// Thrown when a remote data source (API) call fails.
class ServerException implements Exception {
  final String message;
  final int? statusCode;

  const ServerException({
    this.message = 'An error occurred while communicating with the server.',
    this.statusCode,
  });

  @override
  String toString() => 'ServerException(message: $message, statusCode: $statusCode)';
}

/// Thrown when a local data source (cache) operation fails.
class CacheException implements Exception {
  final String message;

  const CacheException({
    this.message = 'An error occurred while accessing local storage.',
  });

  @override
  String toString() => 'CacheException(message: $message)';
}

/// Thrown when there is no internet connection.
class NetworkException implements Exception {
  final String message;

  const NetworkException({
    this.message = 'No internet connection available.',
  });

  @override
  String toString() => 'NetworkException(message: $message)';
}
