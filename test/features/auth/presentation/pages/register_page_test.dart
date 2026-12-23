import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/features/auth/presentation/cubit/register_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/register_state.dart';
import 'package:studybuddy/features/auth/presentation/pages/register_page.dart';

class MockRegisterCubit extends MockCubit<RegisterState>
    implements RegisterCubit {}

void main() {
  late MockRegisterCubit registerCubit;

  setUp(() async {
    await sl.reset();
    registerCubit = MockRegisterCubit();
    when(() => registerCubit.state).thenReturn(const RegisterState());
    sl.registerFactory<RegisterCubit>(() => registerCubit);
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets(
    'renders progress indicator and disables button in loading state',
    (tester) async {
      when(() => registerCubit.state)
          .thenReturn(const RegisterState(status: RegisterStatus.loading));

      await tester.pumpWidget(const MaterialApp(home: RegisterPage()));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull);
    },
  );

  testWidgets('shows snackbar when failure state is emitted', (tester) async {
    whenListen(
      registerCubit,
      Stream.fromIterable(const [
        RegisterState(status: RegisterStatus.loading),
        RegisterState(
          status: RegisterStatus.failure,
          errorMessage: 'This email is already used',
        ),
      ]),
      initialState: const RegisterState(),
    );

    await tester.pumpWidget(const MaterialApp(home: RegisterPage()));
    await tester.pump();

    expect(find.text('This email is already used'), findsOneWidget);
  });

  testWidgets('shows field errors without calling cubit when form is invalid', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: RegisterPage()));

    await tester.tap(find.byType(FilledButton));
    await tester.pump();

    expect(find.text('Name must be 2–40 characters'), findsOneWidget);
    expect(find.text('Enter a valid email'), findsOneWidget);
    expect(find.text('Password must be at least 8 characters'), findsOneWidget);
    verifyNever(
      () => registerCubit.submit(
        displayName: any(named: 'displayName'),
        email: any(named: 'email'),
        password: any(named: 'password'),
        confirmPassword: any(named: 'confirmPassword'),
      ),
    );
  });
}
