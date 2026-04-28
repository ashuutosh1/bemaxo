class AppException implements Exception {
  final String message;
  final String? code;

  const AppException(this.message, {this.code});

  @override
  String toString() => 'AppException: $message (code: $code)';
}

class NetworkException extends AppException {
  const NetworkException([super.message = 'Network error occurred'])
      : super(code: 'NETWORK_ERROR');
}

class AuthException extends AppException {
  const AuthException([super.message = 'Authentication failed'])
      : super(code: 'AUTH_ERROR');
}

class StorageException extends AppException {
  const StorageException([super.message = 'Storage error occurred'])
      : super(code: 'STORAGE_ERROR');
}