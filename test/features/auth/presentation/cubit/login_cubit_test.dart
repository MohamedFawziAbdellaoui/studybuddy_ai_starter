import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/sign_in.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_state.dart';

class MockSignIn extends Mock implements SignIn {}

void main() {
  late MockSignIn signIn;

  const user = AppUser(
    id: 'uid-1',
    email: 'student@univ.edu',
    displayName: 'Sara',
  );

  setUp(() {
    signIn = MockSignIn();
  });

  blocTest<LoginCubit, LoginState>(
    'emits [loading, success] when signIn succeeds',
    build: () {
      when(() => signIn(email: 'student@univ.edu', password: 'password123'))
          .thenAnswer((_) async => user);
      return LoginCubit(signIn);
    },
    act: (cubit) =>
        cubit.submit(email: 'student@univ.edu', password: 'password123'),
    expect: () => const [
      LoginState(status: LoginStatus.loading),
      LoginState(status: LoginStatus.success),
    ],
    verify: (_) {
      verify(() => signIn(email: 'student@univ.edu', password: 'password123'))
          .called(1);
    },
  );

  blocTest<LoginCubit, LoginState>(
    'emits [loading, failure] when signIn throws AuthFailure',
    build: () {
      when(() => signIn(email: 'student@univ.edu', password: 'wrong'))
          .thenThrow(const AuthFailure('Wrong email or password'));
      return LoginCubit(signIn);
    },
    act: (cubit) => cubit.submit(email: 'student@univ.edu', password: 'wrong'),
    expect: () => const [
      LoginState(status: LoginStatus.loading),
      LoginState(
        status: LoginStatus.failure,
        errorMessage: 'Wrong email or password',
      ),
    ],
  );
}
