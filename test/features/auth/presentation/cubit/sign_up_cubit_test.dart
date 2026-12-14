import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/auth/domain/entities/app_user.dart';
import 'package:flutter_application_1/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_application_1/features/auth/domain/usecases/sign_up.dart';
import 'package:flutter_application_1/features/auth/presentation/cubit/sign_up_cubit.dart';
import 'package:flutter_application_1/features/auth/presentation/cubit/sign_up_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late SignUpCubit cubit;

  const user = AppUser(
    id: 'u2',
    email: 'new@example.com',
    displayName: 'New User',
  );

  setUp(() {
    repository = MockAuthRepository();
    cubit = SignUpCubit(SignUp(repository));
  });

  tearDown(() async {
    await cubit.close();
  });

  test('initial state is SignUpStatus.initial', () {
    expect(cubit.state.status, SignUpStatus.initial);
    expect(cubit.state.errorMessage, isNull);
  });

  blocTest<SignUpCubit, SignUpState>(
    'emits [loading, success] when sign up succeeds',
    build: () {
      when(
        () => repository.signUp(
          fullName: 'New User',
          email: 'new@example.com',
          password: 'secret123',
        ),
      ).thenAnswer((_) async => user);
      return cubit;
    },
    act: (c) => c.submit(
      fullName: 'New User',
      email: 'new@example.com',
      password: 'secret123',
    ),
    expect: () => const [
      SignUpState(status: SignUpStatus.loading, errorMessage: null),
      SignUpState(status: SignUpStatus.success, errorMessage: null),
    ],
  );

  blocTest<SignUpCubit, SignUpState>(
    'emits [loading, failure] when email already used',
    build: () {
      when(
        () => repository.signUp(
          fullName: 'New User',
          email: 'used@example.com',
          password: 'secret123',
        ),
      ).thenThrow(
        const AuthFailure('Cette adresse e-mail est déjà utilisée.'),
      );
      return cubit;
    },
    act: (c) => c.submit(
      fullName: 'New User',
      email: 'used@example.com',
      password: 'secret123',
    ),
    expect: () => const [
      SignUpState(status: SignUpStatus.loading, errorMessage: null),
      SignUpState(
        status: SignUpStatus.failure,
        errorMessage: 'Cette adresse e-mail est déjà utilisée.',
      ),
    ],
  );
}
