/// Base exception class
abstract class AppException implements Exception {
  const AppException(this.message, [this.code]);
  final String message;
  final String? code;

  @override
  String toString() => message;
}

/// Network-related exceptions
class NetworkException extends AppException {
  const NetworkException(super.message, [super.code]);
}

class ServerException extends AppException {
  const ServerException(super.message, [super.code]);
}

class TimeoutException extends AppException {
  const TimeoutException(super.message, [super.code]);
}

/// Authentication exceptions
class AuthenticationException extends AppException {
  const AuthenticationException(super.message, [super.code]);
}

class UnauthorizedException extends AppException {
  const UnauthorizedException(super.message, [super.code]);
}

/// Data exceptions
class NotFoundException extends AppException {
  const NotFoundException(super.message, [super.code]);
}

class ValidationException extends AppException {
  const ValidationException(super.message, [super.code]);
}

class DuplicateException extends AppException {
  const DuplicateException(super.message, [super.code]);
}

/// Permission exceptions
class PermissionException extends AppException {
  const PermissionException(super.message, [super.code]);
}

/// Rate limiting exceptions
class RateLimitException extends AppException {
  const RateLimitException(super.message, [super.code]);
}

/// Code execution exceptions
class CodeExecutionException extends AppException {
  const CodeExecutionException(super.message, [super.code]);
}

/// Cache exceptions
class CacheException extends AppException {
  const CacheException(super.message, [super.code]);
}
