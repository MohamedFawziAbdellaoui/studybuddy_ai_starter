import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/cubit/session_cubit.dart';
import '../../features/auth/presentation/cubit/session_state.dart';
import '../../features/auth/presentation/pages/home_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import 'app_routes.dart';
import 'stream_listenable.dart';

GoRouter createAppRouter(SessionCubit session) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: StreamListenable(session.stream),
    redirect: (context, state) {
      final location = state.matchedLocation;
      final status = session.state.status;

      // Firebase n'a pas encore répondu : on attend sur le splash.
      if (status == SessionStatus.unknown) {
        return location == AppRoutes.splash ? null : AppRoutes.splash;
      }

      final isAuthPage =
          location == AppRoutes.login || location == AppRoutes.register;

      // Déconnecté : seules les pages login / register sont accessibles.
      if (status == SessionStatus.unauthenticated) {
        return isAuthPage ? null : AppRoutes.login;
      }

      // Connecté : pas de retour sur login / register / splash.
      if (isAuthPage || location == AppRoutes.splash) return AppRoutes.home;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomePage(),
      ),
    ],
  );
}
