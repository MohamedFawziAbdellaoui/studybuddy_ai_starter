import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';
import 'package:studybuddy/features/auth/domain/usecases/update_display_name.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late UpdateDisplayName useCase;

  const updatedUser = AppUser(
    id: 'uid-1',
    email: 'student@univ.edu',
    displayName: 'Sara Ben',
  );

  setUp(() {
    repository = MockAuthRepository();
    useCase = UpdateDisplayName(repository);
  });

  test('trims display name and returns updated user', () async {
    when(() => repository.updateDisplayName(displayName: 'Sara Ben'))
        .thenAnswer((_) async => updatedUser);

    final result = await useCase(displayName: '  Sara Ben  ');

    expect(result, updatedUser);
    verify(() => repository.updateDisplayName(displayName: 'Sara Ben'))
        .called(1);
  });

  test(
    'throws ValidationFailure when display name is shorter than 2 chars',
    () async {
      await expectLater(
        () => useCase(displayName: ' A '),
        throwsA(isA<ValidationFailure>()),
      );
      verifyNever(
        () => repository.updateDisplayName(
          displayName: any(named: 'displayName'),
        ),
      );
    },
  );

  test('propagates Failure when repository fails', () async {
    when(() => repository.updateDisplayName(displayName: 'Sara Ben'))
        .thenThrow(const NetworkFailure('No connection. Try again.'));

    await expectLater(
      () => useCase(displayName: 'Sara Ben'),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
