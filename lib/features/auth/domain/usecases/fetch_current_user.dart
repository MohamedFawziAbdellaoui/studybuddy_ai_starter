import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';

/// Loads the currently signed-in user's profile from auth and Firestore.
class FetchCurrentUser {
  const FetchCurrentUser(this._repository);

  final AuthRepository _repository;

  Future<AppUser?> call() => _repository.fetchCurrentUser();
}
