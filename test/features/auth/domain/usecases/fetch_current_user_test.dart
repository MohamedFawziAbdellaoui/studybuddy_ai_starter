import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';
import 'package:studybuddy/features/auth/domain/usecases/fetch_current_user.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late FetchCurrentUser useCase;

  const user = AppUser(
    id: 'uid-1',
    email: 'student@univ.edu',
    displayName: 'Sara',
  );

  setUp(() {
    repository = MockAuthRepository();
    useCase = FetchCurrentUser(repository);
  });

  test('returns profile user from repository', () async {
    when(() => repository.fetchCurrentUser()).thenAnswer((_) async => user);

    expect(await useCase(), user);
  });

  test('propagates Failure when repository fetchCurrentUser throws', () async {
    when(() => repository.fetchCurrentUser())
        .thenThrow(const NetworkFailure('No connection. Try again.'));

    await expectLater(() => useCase(), throwsA(isA<NetworkFailure>()));
  });
}
