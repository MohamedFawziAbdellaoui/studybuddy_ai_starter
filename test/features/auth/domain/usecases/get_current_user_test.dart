import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';
import 'package:studybuddy/features/auth/domain/usecases/get_current_user.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late GetCurrentUser useCase;

  const user = AppUser(
    id: 'uid-1',
    email: 'student@univ.edu',
    displayName: 'Sara',
  );

  setUp(() {
    repository = MockAuthRepository();
    useCase = GetCurrentUser(repository);
  });

  test('returns current user from repository', () {
    when(() => repository.currentUser).thenReturn(user);

    expect(useCase(), user);
  });

  test('propagates Failure when repository currentUser throws', () {
    when(() => repository.currentUser)
        .thenThrow(const AuthFailure('Session error'));

    expect(() => useCase(), throwsA(isA<AuthFailure>()));
  });
}
