import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_buddy_ai_starter/core/error/failure.dart';
import 'package:study_buddy_ai_starter/features/auth/domain/entities/app_user.dart';
import 'package:study_buddy_ai_starter/features/auth/domain/usecases/sign_in.dart';
import 'package:study_buddy_ai_starter/features/auth/presentation/cubit/login_cubit.dart';
import 'package:study_buddy_ai_starter/features/auth/presentation/cubit/login_state.dart';

class MockSignIn extends Mock implements SignIn {}

void main() {
  late MockSignIn signIn;

  const user = AppUser(id: 'uid', email: 'chaima@mail.com');

  setUp(() => signIn = MockSignIn());

  test('initial state is LoginStatus.initial', () {
    expect(LoginCubit(signIn).state, const LoginState());
  });

  blocTest<LoginCubit, LoginState>(
    'emits [loading, success] when sign-in succeeds',
    setUp: () =>
        when(() => signIn(email: 'chaima@mail.com', password: 'secret1'))
            .thenAnswer((_) async => user),
    build: () => LoginCubit(signIn),
    act: (cubit) => cubit.signIn(email: 'chaima@mail.com', password: 'secret1'),
    expect: () => const [
      LoginState(status: LoginStatus.loading),
      LoginState(status: LoginStatus.success),
    ],
  );

  blocTest<LoginCubit, LoginState>(
    'emits [loading, failure] with the French message when sign-in fails',
    setUp: () => when(
      () => signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenThrow(const AuthFailure('E-mail ou mot de passe incorrect.')),
    build: () => LoginCubit(signIn),
    act: (cubit) => cubit.signIn(email: 'chaima@mail.com', password: 'wrong'),
    expect: () => const [
      LoginState(status: LoginStatus.loading),
      LoginState(
        status: LoginStatus.failure,
        errorMessage: 'E-mail ou mot de passe incorrect.',
      ),
    ],
  );

  blocTest<LoginCubit, LoginState>(
    'ignores a second submit while loading (no double submission)',
    setUp: () => when(
      () => signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => user),
    build: () => LoginCubit(signIn),
    seed: () => const LoginState(status: LoginStatus.loading),
    act: (cubit) => cubit.signIn(email: 'chaima@mail.com', password: 'secret1'),
    expect: () => const <LoginState>[],
    verify: (_) => verifyNever(
      () => signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ),
  );
}
