import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/core/router/app_router.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/get_current_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_state.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_state.dart';

class MockWatchAuthState extends Mock implements WatchAuthState {}

class MockGetCurrentUser extends Mock implements GetCurrentUser {}

class MockLoginCubit extends MockCubit<LoginState> implements LoginCubit {}

class MockProfileCubit extends MockCubit<ProfileState>
    implements ProfileCubit {}

void main() {
  late MockWatchAuthState watchAuthState;
  late MockGetCurrentUser getCurrentUser;
  late MockLoginCubit loginCubit;
  late MockProfileCubit profileCubit;
  late StreamController<AppUser?> authController;

  const user = AppUser(
    id: 'uid-1',
    email: 'student@univ.edu',
    displayName: 'Sara',
  );

  setUp(() async {
    await sl.reset();
    watchAuthState = MockWatchAuthState();
    getCurrentUser = MockGetCurrentUser();
    loginCubit = MockLoginCubit();
    profileCubit = MockProfileCubit();
    authController = StreamController<AppUser?>.broadcast();

    when(() => watchAuthState()).thenAnswer((_) => authController.stream);
    when(() => loginCubit.state).thenReturn(const LoginState());
    when(() => profileCubit.state).thenReturn(const ProfileState());
    when(() => profileCubit.load()).thenAnswer((_) async {});
    sl.registerFactory<LoginCubit>(() => loginCubit);
    sl.registerFactory<ProfileCubit>(() => profileCubit);
  });

  tearDown(() async {
    await authController.close();
    await sl.reset();
  });

  testWidgets('signed-out user is redirected to /login', (tester) async {
    when(() => getCurrentUser()).thenReturn(null);
    final appRouter = AppRouter(watchAuthState, getCurrentUser);
    addTearDown(appRouter.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: appRouter.router));
    await tester.pumpAndSettle();

    expect(find.text('StudyBuddy'), findsOneWidget);
    expect(find.text('Sign in'), findsNWidgets(2));
  });

  testWidgets('signed-out user opening /profile is redirected to /login', (
    tester,
  ) async {
    when(() => getCurrentUser()).thenReturn(null);
    final appRouter = AppRouter(watchAuthState, getCurrentUser);
    addTearDown(appRouter.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: appRouter.router));
    await tester.pumpAndSettle();
    appRouter.router.go(AppRouter.profile);
    await tester.pumpAndSettle();

    expect(find.text('StudyBuddy'), findsOneWidget);
  });

  testWidgets('signed-in user opens directly on /subjects', (tester) async {
    when(() => getCurrentUser()).thenReturn(user);
    final appRouter = AppRouter(watchAuthState, getCurrentUser);
    addTearDown(appRouter.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: appRouter.router));
    await tester.pumpAndSettle();

    expect(find.text('Subjects'), findsOneWidget);
  });

  testWidgets('signed-in user opening /login is redirected to /subjects', (
    tester,
  ) async {
    when(() => getCurrentUser()).thenReturn(user);
    final appRouter = AppRouter(watchAuthState, getCurrentUser);
    addTearDown(appRouter.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: appRouter.router));
    await tester.pumpAndSettle();
    appRouter.router.go(AppRouter.login);
    await tester.pumpAndSettle();

    expect(find.text('Subjects'), findsOneWidget);
  });

  testWidgets(
    'redirects to /login when auth stream emits null after sign out',
    (tester) async {
      when(() => getCurrentUser()).thenReturn(user);
      final appRouter = AppRouter(watchAuthState, getCurrentUser);
      addTearDown(appRouter.dispose);

      await tester.pumpWidget(
        MaterialApp.router(routerConfig: appRouter.router),
      );
      await tester.pumpAndSettle();
      expect(find.text('Subjects'), findsOneWidget);

      authController.add(null);
      await tester.pumpAndSettle();

      expect(find.text('StudyBuddy'), findsOneWidget);
    },
  );
}
