import 'package:flutter_test/flutter_test.dart';
import 'package:study_buddy_ai_starter/features/auth/data/auth_error_messages.dart';

void main() {
  test('email-already-in-use is translated', () {
    expect(
      authErrorMessage('email-already-in-use'),
      'Cet e-mail est déjà utilisé.',
    );
  });

  test('every "bad credentials" code gives the same message', () {
    for (final code in [
      'invalid-credential',
      'wrong-password',
      'user-not-found',
      'INVALID_LOGIN_CREDENTIALS',
    ]) {
      expect(authErrorMessage(code), 'E-mail ou mot de passe incorrect.');
    }
  });

  test('network and rate-limit errors are translated', () {
    expect(
      authErrorMessage('network-request-failed'),
      'Pas de connexion. Réessayez.',
    );
    expect(
      authErrorMessage('too-many-requests'),
      'Trop de tentatives. Patientez un moment.',
    );
  });

  test('an unknown code never shows the raw code', () {
    final message = authErrorMessage('internal-error');

    expect(message, unknownAuthErrorMessage);
    expect(message, isNot(contains('internal-error')));
  });
}
