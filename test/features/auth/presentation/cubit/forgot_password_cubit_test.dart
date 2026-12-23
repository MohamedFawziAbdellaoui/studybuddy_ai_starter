import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/usecases/send_password_reset.dart';
import 'package:studybuddy/features/auth/presentation/cubit/forgot_password_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/forgot_password_state.dart';

class MockSendPasswordReset extends Mock implements SendPasswordReset {}

void main() {
  late MockSendPasswordReset sendPasswordReset;

  setUp(() {
    sendPasswordReset = MockSendPasswordReset();
  });

  blocTest<ForgotPasswordCubit, ForgotPasswordState>(
    'emits [loading, success] when sendPasswordReset succeeds',
    build: () {
      when(() => sendPasswordReset(email: 'student@univ.edu'))
          .thenAnswer((_) async {});
      return ForgotPasswordCubit(sendPasswordReset);
    },
    act: (cubit) => cubit.submit(email: 'student@univ.edu'),
    expect: () => const [
      ForgotPasswordState(status: ForgotPasswordStatus.loading),
      ForgotPasswordState(status: ForgotPasswordStatus.success),
    ],
    verify: (_) {
      verify(() => sendPasswordReset(email: 'student@univ.edu')).called(1);
    },
  );

  blocTest<ForgotPasswordCubit, ForgotPasswordState>(
    'emits [loading, failure] when sendPasswordReset throws NetworkFailure',
    build: () {
      when(() => sendPasswordReset(email: 'student@univ.edu'))
          .thenThrow(const NetworkFailure('No connection. Try again.'));
      return ForgotPasswordCubit(sendPasswordReset);
    },
    act: (cubit) => cubit.submit(email: 'student@univ.edu'),
    expect: () => const [
      ForgotPasswordState(status: ForgotPasswordStatus.loading),
      ForgotPasswordState(
        status: ForgotPasswordStatus.failure,
        errorMessage: 'No connection. Try again.',
      ),
    ],
  );
}
