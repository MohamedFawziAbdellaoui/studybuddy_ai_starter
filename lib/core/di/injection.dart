import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:studybuddy/core/router/app_router.dart';
import 'package:studybuddy/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';
import 'package:studybuddy/features/auth/domain/usecases/fetch_current_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/get_current_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/register.dart';
import 'package:studybuddy/features/auth/domain/usecases/send_password_reset.dart';
import 'package:studybuddy/features/auth/domain/usecases/sign_in.dart';
import 'package:studybuddy/features/auth/domain/usecases/sign_out.dart';
import 'package:studybuddy/features/auth/domain/usecases/update_display_name.dart';
import 'package:studybuddy/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:studybuddy/features/auth/presentation/cubit/forgot_password_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/register_cubit.dart';

/// Global service locator instance.
final sl = GetIt.instance;

/// Registers application dependencies.
Future<void> initDependencies() async {
  // External SDKs
  sl.registerLazySingleton(() => FirebaseAuth.instance);
  sl.registerLazySingleton(() => FirebaseFirestore.instance);

  // Repositories
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sl(), sl()),
  );

  // Use cases
  sl.registerLazySingleton(() => WatchAuthState(sl()));
  sl.registerLazySingleton(() => GetCurrentUser(sl()));
  sl.registerLazySingleton(() => FetchCurrentUser(sl()));
  sl.registerLazySingleton(() => SignIn(sl()));
  sl.registerLazySingleton(() => Register(sl()));
  sl.registerLazySingleton(() => SignOut(sl()));
  sl.registerLazySingleton(() => SendPasswordReset(sl()));
  sl.registerLazySingleton(() => UpdateDisplayName(sl()));

  // Cubits
  sl.registerFactory(() => LoginCubit(sl()));
  sl.registerFactory(() => RegisterCubit(sl()));
  sl.registerFactory(() => ForgotPasswordCubit(sl()));
  sl.registerFactory(() => ProfileCubit(sl(), sl(), sl()));

  // Router
  sl.registerLazySingleton(() => AppRouter(sl(), sl()));
}
