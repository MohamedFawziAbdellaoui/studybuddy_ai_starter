import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';
import 'package:studybuddy/features/auth/domain/validators/auth_validators.dart';

/// Sends a password-reset email for the provided address.
class SendPasswordReset {
  const SendPasswordReset(this._repository);

  final AuthRepository _repository;

  Future<void> call({required String email}) {
    final emailError = AuthValidators.validateEmail(email);
    if (emailError != null) {
      throw ValidationFailure(emailError);
    }
    return _repository.sendPasswordReset(
      email: AuthValidators.normalizeEmail(email),
    );
  }
}
