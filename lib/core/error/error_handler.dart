import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../error/exceptions.dart';
import '../error/failures.dart';

/// Converts exceptions to failures
class ErrorHandler {
  ErrorHandler._();

  static Failure handleException(dynamic exception) {
    if (exception is AppException) {
      return _mapExceptionToFailure(exception);
    }

    if (exception is FirebaseAuthException) {
      return _handleFirebaseAuthException(exception);
    }

    if (exception is FirebaseException) {
      return _handleFirebaseException(exception);
    }

    return UnknownFailure(exception.toString());
  }

  static Failure _mapExceptionToFailure(AppException exception) {
    switch (exception.runtimeType) {
      case NetworkException:
        return NetworkFailure(exception.message);
      case ServerException:
        return ServerFailure(exception.message);
      case TimeoutException:
        return TimeoutFailure(exception.message);
      case AuthenticationException:
        return AuthenticationFailure(exception.message);
      case UnauthorizedException:
        return UnauthorizedFailure(exception.message);
      case NotFoundException:
        return NotFoundFailure(exception.message);
      case ValidationException:
        return ValidationFailure(exception.message);
      case DuplicateException:
        return DuplicateFailure(exception.message);
      case PermissionException:
        return PermissionFailure(exception.message);
      case RateLimitException:
        return RateLimitFailure(exception.message);
      case CodeExecutionException:
        return CodeExecutionFailure(exception.message);
      case CacheException:
        return CacheFailure(exception.message);
      default:
        return UnknownFailure(exception.message);
    }
  }

  static Failure _handleFirebaseAuthException(FirebaseAuthException exception) {
    switch (exception.code) {
      case 'user-not-found':
        return NotFoundFailure('User not found');
      case 'wrong-password':
        return AuthenticationFailure('Incorrect password');
      case 'email-already-in-use':
        return DuplicateFailure('Email already in use');
      case 'weak-password':
        return ValidationFailure('Password is too weak');
      case 'invalid-email':
        return ValidationFailure('Invalid email address');
      case 'user-disabled':
        return PermissionFailure('User account is disabled');
      case 'too-many-requests':
        return RateLimitFailure('Too many requests. Please try again later');
      case 'operation-not-allowed':
        return PermissionFailure('Operation not allowed');
      default:
        return AuthenticationFailure(exception.message ?? 'Authentication failed');
    }
  }

  static Failure _handleFirebaseException(FirebaseException exception) {
    switch (exception.code) {
      case 'permission-denied':
        return PermissionFailure('Permission denied');
      case 'not-found':
        return NotFoundFailure('Resource not found');
      case 'unavailable':
        return NetworkFailure('Service unavailable');
      case 'deadline-exceeded':
        return TimeoutFailure('Request timeout');
      case 'resource-exhausted':
        return RateLimitFailure('Resource exhausted. Please try again later');
      default:
        return ServerFailure(exception.message ?? 'Firebase error occurred');
    }
  }

  /// Get user-friendly error message
  static String getErrorMessage(Failure failure) {
    return failure.message;
  }
}
