import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_buddy_ai_starter/core/error/failure.dart';
import 'package:study_buddy_ai_starter/features/auth/domain/entities/app_user.dart';
import 'package:study_buddy_ai_starter/features/auth/domain/repositories/auth_repository.dart';
import 'package:study_buddy_ai_starter/features/auth/domain/usecases/register.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late Register register;

  const user = AppUser(
    id: 'uid',
    email: 'chaima@mail.com',
    displayName: 'Chaima',
  );

  setUp(() {
    repository = MockAuthRepository();
    register = Register(repository);
  });

  test('cleans name and email, then returns the created user', () async {
    when(
      () => repository.register(
        fullName: 'Chaima',
        email: 'chaima@mail.com',
        password: 'secret1',
      ),
    ).thenAnswer((_) async => user);

    final result = await register(
      fullName: '  Chaima ',
      email: 'CHAIMA@mail.com ',
      password: 'secret1',
    );

    expect(result, user);
  });

  test('rethrows the AuthFailure from the repository', () {
    when(
      () => repository.register(
        fullName: any(named: 'fullName'),
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenThrow(const AuthFailure('Cet e-mail est déjà utilisé.'));

    expect(
      () => register(
        fullName: 'Chaima',
        email: 'chaima@mail.com',
        password: 'secret1',
      ),
      throwsA(isA<AuthFailure>()),
    );
  });
}
