/// Traduit un code de `FirebaseAuthException` en message lisible en français.
///
/// Les codes « mauvais identifiants » sont regroupés : on ne dit jamais si
/// c'est l'e-mail ou le mot de passe qui est faux.
String authErrorMessage(String code) {
  return switch (code) {
    'email-already-in-use' => 'Cet e-mail est déjà utilisé.',
    'invalid-email' => "Format d'e-mail invalide.",
    'weak-password' => 'Mot de passe trop faible (6 caractères minimum).',
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' ||
    'INVALID_LOGIN_CREDENTIALS' => 'E-mail ou mot de passe incorrect.',
    'user-disabled' => 'Ce compte a été désactivé.',
    'too-many-requests' => 'Trop de tentatives. Patientez un moment.',
    'network-request-failed' => 'Pas de connexion. Réessayez.',
    'operation-not-allowed' => "La connexion par e-mail n'est pas activée.",
    _ => unknownAuthErrorMessage,
  };
}

const String unknownAuthErrorMessage = 'Une erreur est survenue. Réessayez.';
