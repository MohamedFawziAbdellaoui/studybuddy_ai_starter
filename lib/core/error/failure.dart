/// Base failure type returned across repository and domain boundaries.
sealed class Failure implements Exception {
  const Failure(this.message);

  /// User-safe error message suitable for display in UI.
  final String message;
}

/// Authentication-related failure.
class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

/// Network connectivity failure.
class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

/// Missing resource failure.
class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message);
}

/// Input validation failure.
class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

/// AI generation or parsing failure.
class AiFailure extends Failure {
  const AiFailure(super.message);
}
