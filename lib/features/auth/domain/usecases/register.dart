import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';
import 'package:studybuddy/features/auth/domain/validators/auth_validators.dart';

/// Registers a new student account and creates their profile.
class Register {
  const Register(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call({
    required String displayName,
    required String email,
    required String password,
    required String confirmPassword,
  }) {
    final nameError = AuthValidators.validateDisplayName(displayName);
    if (nameError != null) {
      throw ValidationFailure(nameError);
    }
    final emailError = AuthValidators.validateEmail(email);
    if (emailError != null) {
      throw ValidationFailure(emailError);
    }
    final passwordError = AuthValidators.validatePassword(password);
    if (passwordError != null) {
      throw ValidationFailure(passwordError);
    }
    final confirmError = AuthValidators.validateConfirmPassword(
      password,
      confirmPassword,
    );
    if (confirmError != null) {
      throw ValidationFailure(confirmError);
    }

    return _repository.register(
      displayName: displayName.trim(),
      email: AuthValidators.normalizeEmail(email),
      password: password,
    );
  }
}
