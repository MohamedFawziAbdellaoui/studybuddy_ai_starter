import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/get_current_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:studybuddy/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:studybuddy/features/auth/presentation/pages/login_page.dart';
import 'package:studybuddy/features/auth/presentation/pages/profile_page.dart';
import 'package:studybuddy/features/auth/presentation/pages/register_page.dart';

/// Central application router and route path constants.
class AppRouter {
  AppRouter(WatchAuthState watchAuthState, GetCurrentUser getCurrentUser)
    : _refreshNotifier = _AuthRefreshNotifier(watchAuthState, getCurrentUser);

  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String subjects = '/subjects';
  static const String profile = '/profile';

  final _AuthRefreshNotifier _refreshNotifier;

  late final GoRouter router = GoRouter(
    initialLocation: subjects,
    refreshListenable: _refreshNotifier,
    redirect: (context, state) {
      final isSignedIn = _refreshNotifier.isSignedIn;
      final location = state.matchedLocation;
      final isAuthRoute =
          location == login ||
          location == register ||
          location == forgotPassword;

      if (!isSignedIn && !isAuthRoute) {
        return login;
      }
      if (isSignedIn && isAuthRoute) {
        return subjects;
      }
      return null;
    },
    routes: [
      GoRoute(path: login, builder: (context, state) => const LoginPage()),
      GoRoute(
        path: register,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: forgotPassword,
        builder: (context, state) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: subjects,
        builder: (context, state) => const _SubjectsPlaceholderPage(),
      ),
      GoRoute(path: profile, builder: (context, state) => const ProfilePage()),
    ],
  );

  void dispose() {
    _refreshNotifier.dispose();
    router.dispose();
  }
}

class _AuthRefreshNotifier extends ChangeNotifier {
  _AuthRefreshNotifier(
    WatchAuthState watchAuthState,
    GetCurrentUser getCurrentUser,
  ) : _isSignedIn = getCurrentUser() != null {
    _subscription = watchAuthState().listen((user) {
      final nextSignedIn = user != null;
      if (nextSignedIn != _isSignedIn) {
        _isSignedIn = nextSignedIn;
        notifyListeners();
      }
    }, onError: (_) {});
  }

  late final StreamSubscription<AppUser?> _subscription;
  bool _isSignedIn;

  bool get isSignedIn => _isSignedIn;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

class _SubjectsPlaceholderPage extends StatelessWidget {
  const _SubjectsPlaceholderPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Subjects'),
        actions: [
          IconButton(
            onPressed: () => context.push(AppRouter.profile),
            tooltip: 'Profile',
            icon: const Icon(Icons.person_outline),
          ),
        ],
      ),
      body: const Center(child: Text('Subjects will be implemented in F2.')),
    );
  }
}
