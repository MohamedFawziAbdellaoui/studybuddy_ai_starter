import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';
import 'package:studybuddy/features/auth/domain/usecases/sign_in.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late SignIn useCase;

  const user = AppUser(
    id: 'uid-1',
    email: 'student@univ.edu',
    displayName: 'Sara',
  );

  setUp(() {
    repository = MockAuthRepository();
    useCase = SignIn(repository);
  });

  test('trims and lowercases email then returns user on success', () async {
    when(
      () =>
          repository.signIn(email: 'student@univ.edu', password: 'password123'),
    ).thenAnswer((_) async => user);

    final result = await useCase(
      email: '  Student@Univ.EDU  ',
      password: 'password123',
    );

    expect(result, user);
    verify(
      () =>
          repository.signIn(email: 'student@univ.edu', password: 'password123'),
    ).called(1);
  });

  test(
    'throws ValidationFailure without calling repository when email invalid',
    () async {
      await expectLater(
        () => useCase(email: 'bad-email', password: 'password123'),
        throwsA(isA<ValidationFailure>()),
      );
      verifyNever(
        () => repository.signIn(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      );
    },
  );

  test('propagates AuthFailure when repository fails', () async {
    when(
      () => repository.signIn(
        email: 'student@univ.edu',
        password: 'wrong-password',
      ),
    ).thenThrow(const AuthFailure('Wrong email or password'));

    await expectLater(
      () => useCase(email: 'student@univ.edu', password: 'wrong-password'),
      throwsA(isA<AuthFailure>()),
    );
  });
}
