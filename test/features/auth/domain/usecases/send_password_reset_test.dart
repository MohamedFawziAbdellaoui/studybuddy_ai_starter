import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';
import 'package:studybuddy/features/auth/domain/usecases/send_password_reset.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late SendPasswordReset useCase;

  setUp(() {
    repository = MockAuthRepository();
    useCase = SendPasswordReset(repository);
  });

  test('normalizes email and calls repository.sendPasswordReset', () async {
    when(() => repository.sendPasswordReset(email: 'student@univ.edu'))
        .thenAnswer((_) async {});

    await useCase(email: '  Student@Univ.EDU ');

    verify(() => repository.sendPasswordReset(email: 'student@univ.edu'))
        .called(1);
  });

  test('throws ValidationFailure when email is invalid', () async {
    await expectLater(
      () => useCase(email: 'invalid'),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(() => repository.sendPasswordReset(email: any(named: 'email')));
  });

  test('propagates Failure when repository fails', () async {
    when(() => repository.sendPasswordReset(email: 'student@univ.edu'))
        .thenThrow(const NetworkFailure('No connection. Try again.'));

    await expectLater(
      () => useCase(email: 'student@univ.edu'),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
