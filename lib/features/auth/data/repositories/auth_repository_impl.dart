import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../auth_error_messages.dart';
import '../models/app_user_model.dart';

/// Seul endroit de l'app qui parle à Firebase Authentication.
///
/// Aucune écriture dans Firestore : le nom complet est enregistré
/// uniquement dans le profil Firebase Auth (`displayName`).
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._auth);

  final FirebaseAuth _auth;

  @override
  Stream<AppUser?> authStateChanges() {
    // userChanges (et pas authStateChanges) émet aussi quand le displayName
    // change : l'accueil affiche donc le nom juste après l'inscription.
    return _auth.userChanges().map(_toEntity);
  }

  @override
  AppUser? get currentUser => _toEntity(_auth.currentUser);

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return _requireUser(credential.user);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(authErrorMessage(e.code));
    } on Exception {
      throw const AuthFailure(unknownAuthErrorMessage);
    }
  }

  @override
  Future<AppUser> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final User user;
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      user = _requireFirebaseUser(credential.user);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(authErrorMessage(e.code));
    } on Exception {
      throw const AuthFailure(unknownAuthErrorMessage);
    }

    try {
      await user.updateDisplayName(fullName);
      await user.reload();
    } on Exception {
      // Pas de session « à moitié créée » sans nom : on déconnecte.
      await _auth.signOut();
      throw const AuthFailure(
        "Le compte a été créé mais le nom n'a pas pu être enregistré. "
        'Connectez-vous pour réessayer.',
      );
    }

    return AppUser(
      id: user.uid,
      email: user.email ?? email,
      displayName: fullName,
    );
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on Exception {
      throw const AuthFailure(unknownAuthErrorMessage);
    }
  }

  AppUser? _toEntity(User? user) =>
      user == null ? null : AppUserModel.fromFirebaseUser(user).toEntity();

  AppUser _requireUser(User? user) =>
      AppUserModel.fromFirebaseUser(_requireFirebaseUser(user)).toEntity();

  User _requireFirebaseUser(User? user) {
    if (user == null) throw const AuthFailure(unknownAuthErrorMessage);
    return user;
  }
}
