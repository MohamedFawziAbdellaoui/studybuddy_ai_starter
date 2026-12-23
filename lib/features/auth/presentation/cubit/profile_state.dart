import 'package:equatable/equatable.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';

/// Lifecycle states for the profile screen.
enum ProfileStatus { initial, loading, success, failure }

/// Specific profile mutation or session action in progress or completed.
enum ProfileAction { none, saving, saved, signingOut, signedOut }

/// Immutable state for [ProfileCubit].
class ProfileState extends Equatable {
  const ProfileState({
    this.status = ProfileStatus.initial,
    this.action = ProfileAction.none,
    this.user,
    this.errorMessage,
  });

  final ProfileStatus status;
  final ProfileAction action;
  final AppUser? user;
  final String? errorMessage;

  ProfileState copyWith({
    ProfileStatus? status,
    ProfileAction? action,
    AppUser? user,
    String? errorMessage,
  }) {
    return ProfileState(
      status: status ?? this.status,
      action: action ?? this.action,
      user: user ?? this.user,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, action, user, errorMessage];
}
