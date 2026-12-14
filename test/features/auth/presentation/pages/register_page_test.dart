import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_buddy_ai_starter/core/di/injection.dart';
import 'package:study_buddy_ai_starter/features/auth/presentation/cubit/register_cubit.dart';
import 'package:study_buddy_ai_starter/features/auth/presentation/cubit/register_state.dart';
import 'package:study_buddy_ai_starter/features/auth/presentation/pages/register_page.dart';

class MockRegisterCubit extends MockCubit<RegisterState>
    implements RegisterCubit {}

void main() {
  late MockRegisterCubit cubit;

  setUp(() {
    cubit = MockRegisterCubit();
    when(() => cubit.state).thenReturn(const RegisterState());
    when(
      () => cubit.register(
        fullName: any(named: 'fullName'),
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async {});
    sl.registerFactory<RegisterCubit>(() => cubit);
  });

  tearDown(() => sl.reset());

  testWidgets('has exactly three fields: name, email, password', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: RegisterPage()));

    expect(find.byType(TextFormField), findsNWidgets(3));
  });

  testWidgets('invalid form: shows field errors and never calls the cubit', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: RegisterPage()));

    await tester.enterText(find.byType(TextFormField).at(2), '123');
    await tester.tap(find.byType(FilledButton));
    await tester.pump();

    expect(find.text('Le nom est obligatoire'), findsOneWidget);
    expect(find.text("L'e-mail est obligatoire"), findsOneWidget);
    expect(
      find.text('Le mot de passe doit contenir au moins 6 caractères'),
      findsOneWidget,
    );
    verifyNever(
      () => cubit.register(
        fullName: any(named: 'fullName'),
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    );
  });

  testWidgets('valid form: sends the values saved by onSaved to the cubit', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: RegisterPage()));

    await tester.enterText(find.byType(TextFormField).at(0), 'Chaima');
    await tester.enterText(find.byType(TextFormField).at(1), 'chaima@mail.com');
    await tester.enterText(find.byType(TextFormField).at(2), 'secret1');
    await tester.tap(find.byType(FilledButton));
    await tester.pump();

    verify(
      () => cubit.register(
        fullName: 'Chaima',
        email: 'chaima@mail.com',
        password: 'secret1',
      ),
    ).called(1);
  });
}
