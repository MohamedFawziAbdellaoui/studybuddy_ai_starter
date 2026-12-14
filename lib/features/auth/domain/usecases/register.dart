import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

class Register {
  const Register(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call({
    required String fullName,
    required String email,
    required String password,
  }) {
    return _repository.register(
      fullName: fullName.trim(),
      email: email.trim().toLowerCase(),
      password: password,
    );
  }
}
