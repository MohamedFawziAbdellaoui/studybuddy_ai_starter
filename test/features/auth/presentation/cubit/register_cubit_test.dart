import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_buddy_ai_starter/core/error/failure.dart';
import 'package:study_buddy_ai_starter/features/auth/domain/entities/app_user.dart';
import 'package:study_buddy_ai_starter/features/auth/domain/usecases/register.dart';
import 'package:study_buddy_ai_starter/features/auth/presentation/cubit/register_cubit.dart';
import 'package:study_buddy_ai_starter/features/auth/presentation/cubit/register_state.dart';

class MockRegister extends Mock implements Register {}

void main() {
  late MockRegister register;

  const user = AppUser(
    id: 'uid',
    email: 'chaima@mail.com',
    displayName: 'Chaima',
  );

  setUp(() => register = MockRegister());

  blocTest<RegisterCubit, RegisterState>(
    'emits [loading, success] when the account is created',
    setUp: () => when(
      () => register(
        fullName: 'Chaima',
        email: 'chaima@mail.com',
        password: 'secret1',
      ),
    ).thenAnswer((_) async => user),
    build: () => RegisterCubit(register),
    act: (cubit) => cubit.register(
      fullName: 'Chaima',
      email: 'chaima@mail.com',
      password: 'secret1',
    ),
    expect: () => const [
      RegisterState(status: RegisterStatus.loading),
      RegisterState(status: RegisterStatus.success),
    ],
  );

  blocTest<RegisterCubit, RegisterState>(
    'emits [loading, failure] when the email is already used',
    setUp: () => when(
      () => register(
        fullName: any(named: 'fullName'),
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenThrow(const AuthFailure('Cet e-mail est déjà utilisé.')),
    build: () => RegisterCubit(register),
    act: (cubit) => cubit.register(
      fullName: 'Chaima',
      email: 'chaima@mail.com',
      password: 'secret1',
    ),
    expect: () => const [
      RegisterState(status: RegisterStatus.loading),
      RegisterState(
        status: RegisterStatus.failure,
        errorMessage: 'Cet e-mail est déjà utilisé.',
      ),
    ],
  );
}
