import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/auth/domain/entities/app_user.dart';
import 'package:flutter_application_1/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_application_1/features/auth/domain/usecases/sign_in.dart';
import 'package:flutter_application_1/features/auth/presentation/cubit/login_cubit.dart';
import 'package:flutter_application_1/features/auth/presentation/cubit/login_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late LoginCubit cubit;

  const user = AppUser(
    id: 'u1',
    email: 'test@example.com',
    displayName: 'Test User',
  );

  setUp(() {
    repository = MockAuthRepository();
    cubit = LoginCubit(SignIn(repository));
  });

  tearDown(() async {
    await cubit.close();
  });

  test('initial state is LoginStatus.initial', () {
    expect(cubit.state.status, LoginStatus.initial);
    expect(cubit.state.errorMessage, isNull);
  });

  blocTest<LoginCubit, LoginState>(
    'emits [loading, success] when sign in succeeds',
    build: () {
      when(
        () => repository.signIn(email: 'test@example.com', password: 'secret123'),
      ).thenAnswer((_) async => user);
      return cubit;
    },
    act: (c) => c.submit(email: 'test@example.com', password: 'secret123'),
    expect: () => const [
      LoginState(status: LoginStatus.loading, errorMessage: null),
      LoginState(status: LoginStatus.success, errorMessage: null),
    ],
    verify: (_) {
      verify(
        () => repository.signIn(email: 'test@example.com', password: 'secret123'),
      ).called(1);
    },
  );

  blocTest<LoginCubit, LoginState>(
    'emits [loading, failure] with readable message when sign in fails',
    build: () {
      when(
        () => repository.signIn(email: 'bad@example.com', password: 'wrong'),
      ).thenThrow(const AuthFailure('E-mail ou mot de passe incorrect.'));
      return cubit;
    },
    act: (c) => c.submit(email: 'bad@example.com', password: 'wrong'),
    expect: () => const [
      LoginState(status: LoginStatus.loading, errorMessage: null),
      LoginState(
        status: LoginStatus.failure,
        errorMessage: 'E-mail ou mot de passe incorrect.',
      ),
    ],
  );
}
