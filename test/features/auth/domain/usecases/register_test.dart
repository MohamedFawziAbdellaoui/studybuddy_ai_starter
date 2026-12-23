import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';
import 'package:studybuddy/features/auth/domain/usecases/register.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late Register useCase;

  const user = AppUser(
    id: 'uid-1',
    email: 'student@univ.edu',
    displayName: 'Sara',
  );

  setUp(() {
    repository = MockAuthRepository();
    useCase = Register(repository);
  });

  test('trims name, normalizes email and returns created user', () async {
    when(
      () => repository.register(
        displayName: 'Sara',
        email: 'student@univ.edu',
        password: 'password123',
      ),
    ).thenAnswer((_) async => user);

    final result = await useCase(
      displayName: '  Sara  ',
      email: '  Student@Univ.EDU ',
      password: 'password123',
      confirmPassword: 'password123',
    );

    expect(result, user);
    verify(
      () => repository.register(
        displayName: 'Sara',
        email: 'student@univ.edu',
        password: 'password123',
      ),
    ).called(1);
  });

  test('throws ValidationFailure when passwords do not match', () async {
    await expectLater(
      () => useCase(
        displayName: 'Sara',
        email: 'student@univ.edu',
        password: 'password123',
        confirmPassword: 'password456',
      ),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(
      () => repository.register(
        displayName: any(named: 'displayName'),
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    );
  });

  test(
    'propagates AuthFailure when repository rejects duplicate email',
    () async {
      when(
        () => repository.register(
          displayName: 'Sara',
          email: 'student@univ.edu',
          password: 'password123',
        ),
      ).thenThrow(const AuthFailure('This email is already used'));

      await expectLater(
        () => useCase(
          displayName: 'Sara',
          email: 'student@univ.edu',
          password: 'password123',
          confirmPassword: 'password123',
        ),
        throwsA(isA<AuthFailure>()),
      );
    },
  );
}
