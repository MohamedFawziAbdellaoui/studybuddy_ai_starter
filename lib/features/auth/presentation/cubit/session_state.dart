import 'package:equatable/equatable.dart';

import '../../domain/entities/app_user.dart';

/// `unknown` = Firebase n'a pas encore répondu (au démarrage de l'app).
enum SessionStatus { unknown, authenticated, unauthenticated }

class SessionState extends Equatable {
  const SessionState({this.status = SessionStatus.unknown, this.user});

  final SessionStatus status;
  final AppUser? user;

  @override
  List<Object?> get props => [status, user];
}
