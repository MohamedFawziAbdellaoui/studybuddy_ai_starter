import 'package:studybuddy/features/auth/domain/entities/app_user.dart';

/// Contract for authentication and user profile persistence.
abstract interface class AuthRepository {
  /// Emits the current user whenever authentication or profile state changes.
  Stream<AppUser?> authStateChanges();

  /// Returns the currently signed-in user, or `null` if signed out.
  AppUser? get currentUser;

  /// Loads the currently signed-in user's profile from auth and Firestore.
  Future<AppUser?> fetchCurrentUser();

  /// Signs in an existing user with email and password.
  Future<AppUser> signIn({required String email, required String password});

  /// Creates a new account and persists the initial user profile.
  Future<AppUser> register({
    required String displayName,
    required String email,
    required String password,
  });

  /// Signs out the current user.
  Future<void> signOut();

  /// Sends a password-reset email if an account exists for [email].
  Future<void> sendPasswordReset({required String email});

  /// Updates the signed-in user's display name.
  Future<AppUser> updateDisplayName({required String displayName});
}
