/// Base exception thrown by data sources before mapping to a domain [Failure].
class AppException implements Exception {
  const AppException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => 'AppException(code: $code, message: $message)';
}

class CacheException extends AppException {
  const CacheException([super.message = 'Cache error']);
}

class NetworkException extends AppException {
  const NetworkException([super.message = 'Network error']);
}

class ServerException extends AppException {
  const ServerException([super.message = 'Server error', String? code])
      : super(code: code);
}

class RequestCancelledException extends AppException {
  const RequestCancelledException([super.message = 'Request cancelled']);
}
