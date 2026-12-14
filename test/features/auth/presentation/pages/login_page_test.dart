import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_buddy_ai_starter/core/di/injection.dart';
import 'package:study_buddy_ai_starter/features/auth/presentation/cubit/login_cubit.dart';
import 'package:study_buddy_ai_starter/features/auth/presentation/cubit/login_state.dart';
import 'package:study_buddy_ai_starter/features/auth/presentation/pages/login_page.dart';

class MockLoginCubit extends MockCubit<LoginState> implements LoginCubit {}

void main() {
  late MockLoginCubit cubit;

  setUp(() {
    cubit = MockLoginCubit();
    when(
      () => cubit.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async {});
    sl.registerFactory<LoginCubit>(() => cubit);
  });

  tearDown(() => sl.reset());

  Future<void> pumpLoginPage(WidgetTester tester, LoginState state) async {
    when(() => cubit.state).thenReturn(state);
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));
  }

  testWidgets('loading: shows a progress indicator and disables the button', (
    tester,
  ) async {
    await pumpLoginPage(tester, const LoginState(status: LoginStatus.loading));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('failure: shows the French error message', (tester) async {
    await pumpLoginPage(
      tester,
      const LoginState(
        status: LoginStatus.failure,
        errorMessage: 'E-mail ou mot de passe incorrect.',
      ),
    );

    expect(find.text('E-mail ou mot de passe incorrect.'), findsOneWidget);
  });

  testWidgets('invalid form: shows field errors and never calls the cubit', (
    tester,
  ) async {
    await pumpLoginPage(tester, const LoginState());

    await tester.tap(find.byType(FilledButton));
    await tester.pump();

    expect(find.text("L'e-mail est obligatoire"), findsOneWidget);
    expect(find.text('Le mot de passe est obligatoire'), findsOneWidget);
    verifyNever(
      () => cubit.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    );
  });

  testWidgets('valid form: sends the values saved by onSaved to the cubit', (
    tester,
  ) async {
    await pumpLoginPage(tester, const LoginState());

    await tester.enterText(find.byType(TextFormField).at(0), 'chaima@mail.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'secret1');
    await tester.tap(find.byType(FilledButton));
    await tester.pump();

    verify(() => cubit.signIn(email: 'chaima@mail.com', password: 'secret1'))
        .called(1);
  });
}
