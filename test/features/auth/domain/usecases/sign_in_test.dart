import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_buddy_ai_starter/core/error/failure.dart';
import 'package:study_buddy_ai_starter/features/auth/domain/entities/app_user.dart';
import 'package:study_buddy_ai_starter/features/auth/domain/repositories/auth_repository.dart';
import 'package:study_buddy_ai_starter/features/auth/domain/usecases/sign_in.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late SignIn signIn;

  const user = AppUser(
    id: 'uid',
    email: 'chaima@mail.com',
    displayName: 'Chaima',
  );

  setUp(() {
    repository = MockAuthRepository();
    signIn = SignIn(repository);
  });

  test('trims and lowercases the email, then returns the user', () async {
    when(() => repository.signIn(email: 'chaima@mail.com', password: 'secret1'))
        .thenAnswer((_) async => user);

    final result = await signIn(
      email: '  Chaima@Mail.com ',
      password: 'secret1',
    );

    expect(result, user);
    verify(
      () => repository.signIn(email: 'chaima@mail.com', password: 'secret1'),
    ).called(1);
  });

  test('rethrows the AuthFailure from the repository', () {
    when(
      () => repository.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenThrow(const AuthFailure('E-mail ou mot de passe incorrect.'));

    expect(
      () => signIn(email: 'chaima@mail.com', password: 'wrong'),
      throwsA(isA<AuthFailure>()),
    );
  });
}
