sealed class Failure {
  const Failure(this.message);
  final String message;
}

class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

class CancelledFailure extends Failure {
  const CancelledFailure(super.message);
}

/// 400: the request did not pass the server validation.
class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {this.fieldErrors = const {}});

  /// Field path (for example `name`) mapped to its error message.
  final Map<String, String> fieldErrors;
}

/// 404: the record does not exist.
class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message);
}
