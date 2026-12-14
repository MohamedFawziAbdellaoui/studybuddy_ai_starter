import '../entities/app_user.dart';

/// Contrat de l'authentification : ce qu'on peut faire, pas comment.
///
/// Chaque méthode lance une `AuthFailure` (avec un message lisible) en cas
/// d'échec. L'implémentation Firebase est dans la couche data.
abstract interface class AuthRepository {
  /// Émet l'utilisateur courant à chaque changement (connexion, déconnexion,
  /// mise à jour du nom). `null` = personne n'est connecté.
  Stream<AppUser?> authStateChanges();

  AppUser? get currentUser;

  Future<AppUser> signIn({required String email, required String password});

  /// Crée le compte puis enregistre [fullName] comme `displayName`.
  Future<AppUser> register({
    required String fullName,
    required String email,
    required String password,
  });

  Future<void> signOut();
}
