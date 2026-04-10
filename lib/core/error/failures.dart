import 'package:equatable/equatable.dart';

/// Domain-layer failures.
/// Repositories convert exceptions to failures using dartz `Either<Failure, T>`.

abstract class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

/// Failure from a server / API error.
class ServerFailure extends Failure {
  final int? statusCode;
  const ServerFailure({required String message, this.statusCode})
      : super(message);

  @override
  List<Object?> get props => [message, statusCode];
}

/// Failure due to no network connectivity.
class NetworkFailure extends Failure {
  const NetworkFailure({String message = 'No internet connection'})
      : super(message);
}

/// Failure when local cache is unavailable or expired.
class CacheFailure extends Failure {
  const CacheFailure({String message = 'Cache not found'}) : super(message);
}

/// Failure from authentication issues (invalid credentials, session expired).
class AuthFailure extends Failure {
  const AuthFailure({required String message}) : super(message);
}

/// Validation failure (e.g., invalid email format, weak password).
class ValidationFailure extends Failure {
  const ValidationFailure({required String message}) : super(message);
}

/// Generic / unexpected failure.
class UnknownFailure extends Failure {
  const UnknownFailure({String message = 'An unexpected error occurred'})
      : super(message);
}
