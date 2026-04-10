// Custom exceptions for the data layer. These are thrown by data sources and caught by repositories.

/// Thrown when the server returns a non-2xx response.
class ServerException implements Exception {
  final String message;
  final int? statusCode;
  const ServerException({required this.message, this.statusCode});

  @override
  String toString() => 'ServerException: $message (status: $statusCode)';
}

/// Thrown when the device has no internet connectivity.
class NetworkException implements Exception {
  final String message;
  const NetworkException({this.message = 'No internet connection'});

  @override
  String toString() => 'NetworkException: $message';
}

/// Thrown when local cache data is not found or expired.
class CacheException implements Exception {
  final String message;
  const CacheException({this.message = 'Cache not found or expired'});

  @override
  String toString() => 'CacheException: $message';
}

/// Thrown when authentication fails (invalid credentials, token expired, etc.).
class AuthException implements Exception {
  final String message;
  const AuthException({required this.message});

  @override
  String toString() => 'AuthException: $message';
}

/// Thrown for unexpected / unknown errors in the data layer.
class UnknownException implements Exception {
  final String message;
  const UnknownException({this.message = 'An unexpected error occurred'});

  @override
  String toString() => 'UnknownException: $message';
}
