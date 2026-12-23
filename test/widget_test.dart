import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/app.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/core/router/app_router.dart';
import 'package:studybuddy/features/auth/domain/usecases/get_current_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_state.dart';

class MockWatchAuthState extends Mock implements WatchAuthState {}

class MockGetCurrentUser extends Mock implements GetCurrentUser {}

class MockLoginCubit extends MockCubit<LoginState> implements LoginCubit {}

void main() {
  setUp(() async {
    await sl.reset();
    final watchAuthState = MockWatchAuthState();
    final getCurrentUser = MockGetCurrentUser();
    final loginCubit = MockLoginCubit();

    when(() => watchAuthState()).thenAnswer((_) => const Stream.empty());
    when(() => getCurrentUser()).thenReturn(null);
    when(() => loginCubit.state).thenReturn(const LoginState());

    sl.registerFactory<LoginCubit>(() => loginCubit);
    sl.registerLazySingleton(() => AppRouter(watchAuthState, getCurrentUser));
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets('StudyBuddyApp renders login page when signed out', (
    tester,
  ) async {
    await tester.pumpWidget(const StudyBuddyApp());
    await tester.pumpAndSettle();

    expect(find.text('StudyBuddy'), findsOneWidget);
  });
}
