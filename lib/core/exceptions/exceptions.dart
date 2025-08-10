class CoreException implements Exception {
  String? message;
  dynamic stackTrace;
  CoreException([this.message, this.stackTrace]);

  @override
  String toString() => 'Core exception: $message';
}

class UnSupportedLanguageException extends CoreException {}

class NoInternetException implements Exception {}

class UnAuthorizeException implements Exception {
  UnAuthorizeException([this.message]);

  String? message;
}

class TokenStorageException extends CoreException {
  TokenStorageException([String? message, dynamic stackTrace])
      : super(message, stackTrace);
}

class ServiceException implements Exception {
  ServiceException([this.message, this.error, this.statusCode]);

  String? message;
  Object? error;
  int? statusCode;

  factory ServiceException.resultNull() {
    return ServiceException(
      null,
      'resultNull',
      9999,
    );
  }

  factory ServiceException.unknow([String? message]) {
    return ServiceException(
      message,
      'unknow',
      9999,
    );
  }

  factory ServiceException.internalServerError() {
    return ServiceException(
      null,
      'internalServerError',
      500,
    );
  }

  factory ServiceException.serverMaintenanceError() {
    return ServiceException(
      null,
      'serverMaintenance',
      503,
    );
  }

  @override
  String toString() => message ?? super.toString();
}
