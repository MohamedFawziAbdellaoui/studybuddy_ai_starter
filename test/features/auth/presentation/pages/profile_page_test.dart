import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_state.dart';
import 'package:studybuddy/features/auth/presentation/pages/profile_page.dart';

class MockProfileCubit extends MockCubit<ProfileState>
    implements ProfileCubit {}

void main() {
  late MockProfileCubit profileCubit;

  const user = AppUser(
    id: 'uid-1',
    email: 'student@univ.edu',
    displayName: 'Sara',
  );

  setUp(() async {
    await sl.reset();
    profileCubit = MockProfileCubit();
    when(() => profileCubit.load()).thenAnswer((_) async {});
    when(() => profileCubit.updateDisplayName(any())).thenAnswer((_) async {});
    when(() => profileCubit.signOut()).thenAnswer((_) async {});
    when(() => profileCubit.state).thenReturn(const ProfileState());
    sl.registerFactory<ProfileCubit>(() => profileCubit);
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets('renders loading indicator when loading initial profile', (
    tester,
  ) async {
    when(() => profileCubit.state)
        .thenReturn(const ProfileState(status: ProfileStatus.loading));

    await tester.pumpWidget(const MaterialApp(home: ProfilePage()));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('renders error state and retries when Retry is tapped', (
    tester,
  ) async {
    when(() => profileCubit.state).thenReturn(
      const ProfileState(
        status: ProfileStatus.failure,
        errorMessage: 'No signed-in user found.',
      ),
    );

    await tester.pumpWidget(const MaterialApp(home: ProfilePage()));

    expect(find.text('No signed-in user found.'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pump();

    verify(() => profileCubit.load()).called(2);
  });

  testWidgets('renders avatar initial, editable name, and read-only email', (
    tester,
  ) async {
    when(
      () => profileCubit.state,
    ).thenReturn(const ProfileState(status: ProfileStatus.success, user: user));

    await tester.pumpWidget(const MaterialApp(home: ProfilePage()));

    expect(find.text('S'), findsOneWidget);
    expect(find.text('Sara'), findsOneWidget);
    expect(find.text('student@univ.edu'), findsOneWidget);

    final emailField = tester.widget<TextFormField>(
      find.widgetWithText(TextFormField, 'student@univ.edu'),
    );
    expect(emailField.enabled, isFalse);
  });

  testWidgets('tapping Save calls updateDisplayName and shows saved snackbar', (
    tester,
  ) async {
    final controller = StreamController<ProfileState>.broadcast();
    addTearDown(controller.close);

    whenListen(
      profileCubit,
      controller.stream,
      initialState: const ProfileState(
        status: ProfileStatus.success,
        user: user,
      ),
    );

    await tester.pumpWidget(const MaterialApp(home: ProfilePage()));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Sara'),
      'Sara Ben',
    );
    await tester.tap(find.text('Save'));
    await tester.pump();

    verify(() => profileCubit.updateDisplayName('Sara Ben')).called(1);

    controller.add(
      const ProfileState(
        status: ProfileStatus.success,
        action: ProfileAction.saved,
        user: AppUser(
          id: 'uid-1',
          email: 'student@univ.edu',
          displayName: 'Sara Ben',
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Profile updated'), findsOneWidget);
  });

  testWidgets('tapping Sign out calls profileCubit.signOut', (tester) async {
    when(
      () => profileCubit.state,
    ).thenReturn(const ProfileState(status: ProfileStatus.success, user: user));

    await tester.pumpWidget(const MaterialApp(home: ProfilePage()));
    await tester.tap(find.text('Sign out'));
    await tester.pump();

    verify(() => profileCubit.signOut()).called(1);
  });
}
