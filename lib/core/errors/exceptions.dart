/// Base Exception class
class AppException implements Exception {
  final String message;
  final String? code;

  const AppException({required this.message, this.code});

  @override
  String toString() => 'AppException: $message (code: $code)';
}

/// Server Exception
class ServerException extends AppException {
  const ServerException({required super.message, super.code});
}

/// Network Exception
class NetworkException extends AppException {
  const NetworkException({
    super.message = 'No internet connection',
    super.code,
  });
}

/// Authentication Exception
class AuthException extends AppException {
  const AuthException({required super.message, super.code});
}

/// Database Exception
class DatabaseException extends AppException {
  const DatabaseException({required super.message, super.code});
}

/// Storage Exception
class StorageException extends AppException {
  const StorageException({required super.message, super.code});
}

/// AI Exception
class AIException extends AppException {
  const AIException({required super.message, super.code});
}

/// Validation Exception
class ValidationException extends AppException {
  const ValidationException({required super.message, super.code});
}

/// Cache Exception
class CacheException extends AppException {
  const CacheException({required super.message, super.code});
}
