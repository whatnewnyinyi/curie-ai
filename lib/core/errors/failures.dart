import 'package:equatable/equatable.dart';

/// Base Failure class for error handling
abstract class Failure extends Equatable {
  final String message;
  final String? code;

  const Failure({required this.message, this.code});

  @override
  List<Object?> get props => [message, code];
}

/// Server-related failures
class ServerFailure extends Failure {
  const ServerFailure({required super.message, super.code});
}

/// Network-related failures
class NetworkFailure extends Failure {
  const NetworkFailure({
    super.message = 'No internet connection. Please check your network.',
    super.code,
  });
}

/// Authentication failures
class AuthFailure extends Failure {
  const AuthFailure({required super.message, super.code});

  factory AuthFailure.invalidEmail() => const AuthFailure(
        message: 'The email address is invalid.',
        code: 'invalid-email',
      );

  factory AuthFailure.userNotFound() => const AuthFailure(
        message: 'No user found with this email.',
        code: 'user-not-found',
      );

  factory AuthFailure.wrongPassword() => const AuthFailure(
        message: 'Incorrect password. Please try again.',
        code: 'wrong-password',
      );

  factory AuthFailure.emailAlreadyInUse() => const AuthFailure(
        message: 'This email is already registered.',
        code: 'email-already-in-use',
      );

  factory AuthFailure.weakPassword() => const AuthFailure(
        message: 'Password is too weak. Please use a stronger password.',
        code: 'weak-password',
      );

  factory AuthFailure.userDisabled() => const AuthFailure(
        message: 'This account has been disabled.',
        code: 'user-disabled',
      );

  factory AuthFailure.unknown([String? message]) => AuthFailure(
        message: message ?? 'An authentication error occurred.',
        code: 'unknown',
      );
}

/// Firebase/Database failures
class DatabaseFailure extends Failure {
  const DatabaseFailure({required super.message, super.code});
}

/// Storage failures
class StorageFailure extends Failure {
  const StorageFailure({required super.message, super.code});
}

/// AI/Gemini API failures
class AIFailure extends Failure {
  const AIFailure({required super.message, super.code});

  factory AIFailure.apiKeyMissing() => const AIFailure(
        message: 'AI API key is not configured.',
        code: 'api-key-missing',
      );

  factory AIFailure.analysisError([String? details]) => AIFailure(
        message: details ?? 'Failed to analyze the medical report.',
        code: 'analysis-error',
      );

  factory AIFailure.rateLimitExceeded() => const AIFailure(
        message: 'Too many requests. Please try again later.',
        code: 'rate-limit',
      );
}

/// Validation failures
class ValidationFailure extends Failure {
  const ValidationFailure({required super.message, super.code});
}

/// Cache failures
class CacheFailure extends Failure {
  const CacheFailure({required super.message, super.code});
}
