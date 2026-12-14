/// Règles de validation des formulaires d'authentification.
///
/// Chaque méthode a la signature attendue par `TextFormField.validator` :
/// elle renvoie `null` si la valeur est valide, sinon le message à afficher
/// sous le champ.
abstract final class AuthValidators {
  /// Firebase Authentication refuse les mots de passe de moins de 6 caractères.
  static const int minPasswordLength = 6;
  static const int minNameLength = 2;
  static const int maxNameLength = 40;

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? fullName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'Le nom est obligatoire';
    if (name.length < minNameLength || name.length > maxNameLength) {
      return 'Le nom doit contenir entre $minNameLength et $maxNameLength caractères';
    }
    return null;
  }

  static String? email(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return "L'e-mail est obligatoire";
    if (!_emailPattern.hasMatch(email)) return "Format d'e-mail invalide";
    return null;
  }

  /// Mot de passe à l'inscription : obligatoire et assez long.
  static String? newPassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'Le mot de passe est obligatoire';
    if (password.length < minPasswordLength) {
      return 'Le mot de passe doit contenir au moins $minPasswordLength caractères';
    }
    return null;
  }

  /// Mot de passe à la connexion : seulement obligatoire
  /// (on ne révèle pas la règle de longueur).
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Le mot de passe est obligatoire';
    }
    return null;
  }
}
