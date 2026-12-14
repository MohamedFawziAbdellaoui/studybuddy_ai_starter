import 'package:flutter_test/flutter_test.dart';
import 'package:study_buddy_ai_starter/features/auth/domain/validators/auth_validators.dart';

void main() {
  group('fullName', () {
    test('rejects an empty or blank name', () {
      expect(AuthValidators.fullName(null), 'Le nom est obligatoire');
      expect(AuthValidators.fullName('   '), 'Le nom est obligatoire');
    });

    test('rejects a name shorter than 2 or longer than 40 characters', () {
      expect(AuthValidators.fullName('A'), isNotNull);
      expect(AuthValidators.fullName('A' * 41), isNotNull);
    });

    test('accepts a valid name', () {
      expect(AuthValidators.fullName('Chaima Ben Ali'), isNull);
    });
  });

  group('email', () {
    test('rejects an empty email', () {
      expect(AuthValidators.email(''), "L'e-mail est obligatoire");
    });

    test('rejects a badly formatted email', () {
      expect(AuthValidators.email('chaima'), "Format d'e-mail invalide");
      expect(AuthValidators.email('chaima@mail'), "Format d'e-mail invalide");
      expect(
        AuthValidators.email('cha ima@mail.com'),
        "Format d'e-mail invalide",
      );
    });

    test('accepts a valid email, even with surrounding spaces', () {
      expect(AuthValidators.email(' chaima@mail.com '), isNull);
    });
  });

  group('newPassword (register)', () {
    test('rejects an empty password', () {
      expect(AuthValidators.newPassword(''), 'Le mot de passe est obligatoire');
    });

    test('rejects a password shorter than the Firebase minimum (6)', () {
      expect(AuthValidators.newPassword('12345'), isNotNull);
    });

    test('accepts a password of 6 characters', () {
      expect(AuthValidators.newPassword('123456'), isNull);
    });
  });

  group('password (login)', () {
    test('rejects an empty password', () {
      expect(AuthValidators.password(null), 'Le mot de passe est obligatoire');
    });

    test('does not check the length', () {
      expect(AuthValidators.password('123'), isNull);
    });
  });
}
