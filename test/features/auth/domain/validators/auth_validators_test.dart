import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/auth/domain/validators/auth_validators.dart';

void main() {
  group('AuthValidators.validateDisplayName', () {
    test('returns null when trimmed name is 2 to 40 chars', () {
      expect(AuthValidators.validateDisplayName('  Jo  '), isNull);
      expect(AuthValidators.validateDisplayName('A' * 40), isNull);
    });

    test('returns error when name is empty or shorter than 2 chars', () {
      expect(AuthValidators.validateDisplayName(''), isNotNull);
      expect(AuthValidators.validateDisplayName('   '), isNotNull);
      expect(AuthValidators.validateDisplayName('A'), isNotNull);
    });

    test('returns error when name exceeds 40 chars', () {
      expect(AuthValidators.validateDisplayName('A' * 41), isNotNull);
    });
  });

  group('AuthValidators.validateEmail', () {
    test('returns null for a valid email with surrounding spaces', () {
      expect(AuthValidators.validateEmail('  student@univ.edu  '), isNull);
    });

    test('returns error for empty or malformed email', () {
      expect(AuthValidators.validateEmail(''), isNotNull);
      expect(AuthValidators.validateEmail('not-an-email'), isNotNull);
      expect(AuthValidators.validateEmail('a@b'), isNotNull);
    });
  });

  group('AuthValidators.validatePassword', () {
    test('returns null when password has at least 8 chars', () {
      expect(AuthValidators.validatePassword('secret12'), isNull);
    });

    test('returns error when password is shorter than 8 chars', () {
      expect(AuthValidators.validatePassword('1234567'), isNotNull);
    });
  });

  group('AuthValidators.validateLoginPassword', () {
    test('returns null when non-empty', () {
      expect(AuthValidators.validateLoginPassword('x'), isNull);
    });

    test('returns error when empty', () {
      expect(AuthValidators.validateLoginPassword(''), isNotNull);
    });
  });

  group('AuthValidators.validateConfirmPassword', () {
    test('returns null when confirmation matches password', () {
      expect(
        AuthValidators.validateConfirmPassword('secret12', 'secret12'),
        isNull,
      );
    });

    test('returns error when confirmation does not match password', () {
      expect(
        AuthValidators.validateConfirmPassword('secret12', 'different'),
        isNotNull,
      );
    });
  });

  group('AuthValidators.normalizeEmail', () {
    test('trims and lowercases email', () {
      expect(
        AuthValidators.normalizeEmail('  Student@Univ.EDU  '),
        'student@univ.edu',
      );
    });
  });
}
