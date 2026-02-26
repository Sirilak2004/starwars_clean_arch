import 'package:equatable/equatable.dart';

/// Base class for all failures in the application.
/// Failures are returned (not thrown) using Either<Failure, T>.
abstract class Failure extends Equatable {
  final String message;

  const Failure({required this.message});

  @override
  List<Object> get props => [message];
}

/// Failure from server/API errors.
class ServerFailure extends Failure {
  final int? statusCode;

  const ServerFailure({
    super.message = 'Server error occurred.',
    this.statusCode,
  });

  @override
  List<Object> get props => [message, statusCode ?? 0];
}

/// Failure from local storage errors.
class CacheFailure extends Failure {
  const CacheFailure({
    super.message = 'Cache error occurred.',
  });
}

/// Failure when there is no internet connection.
class NetworkFailure extends Failure {
  const NetworkFailure({
    super.message = 'No internet connection.',
  });
}
