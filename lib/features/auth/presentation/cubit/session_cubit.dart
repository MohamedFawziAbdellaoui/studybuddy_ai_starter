import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/usecases/sign_out.dart';
import '../../domain/usecases/watch_auth_state.dart';
import 'session_state.dart';

/// Sait qui est connecté. Le routeur l'écoute pour rediriger
/// vers `/login` ou vers l'accueil.
class SessionCubit extends Cubit<SessionState> {
  SessionCubit(WatchAuthState watchAuthState, this._signOut)
    : super(const SessionState()) {
    _subscription = watchAuthState().listen(_onUserChanged);
  }

  final SignOut _signOut;
  late final StreamSubscription<AppUser?> _subscription;

  void _onUserChanged(AppUser? user) {
    emit(
      user == null
          ? const SessionState(status: SessionStatus.unauthenticated)
          : SessionState(status: SessionStatus.authenticated, user: user),
    );
  }

  Future<void> signOut() async {
    try {
      await _signOut();
    } on Failure {
      // La session reste ouverte : l'utilisateur peut réessayer.
    }
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
