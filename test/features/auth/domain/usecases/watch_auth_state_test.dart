import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';
import 'package:studybuddy/features/auth/domain/usecases/watch_auth_state.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late WatchAuthState useCase;

  const user = AppUser(
    id: 'uid-1',
    email: 'student@univ.edu',
    displayName: 'Sara',
  );

  setUp(() {
    repository = MockAuthRepository();
    useCase = WatchAuthState(repository);
  });

  test('emits auth state stream from repository', () async {
    when(() => repository.authStateChanges())
        .thenAnswer((_) => Stream.fromIterable([null, user]));

    await expectLater(useCase(), emitsInOrder([null, user]));
  });

  test('propagates stream errors from repository', () async {
    when(() => repository.authStateChanges())
        .thenAnswer((_) => Stream.error(const AuthFailure('Session error')));

    await expectLater(useCase(), emitsError(isA<AuthFailure>()));
  });
}
