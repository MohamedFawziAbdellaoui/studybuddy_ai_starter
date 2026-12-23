import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/usecases/fetch_current_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/sign_out.dart';
import 'package:studybuddy/features/auth/domain/usecases/update_display_name.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_state.dart';

/// Manages profile loading, display name updates, and sign-out.
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._fetchCurrentUser, this._updateDisplayName, this._signOut)
    : super(const ProfileState());

  final FetchCurrentUser _fetchCurrentUser;
  final UpdateDisplayName _updateDisplayName;
  final SignOut _signOut;

  /// Loads the currently signed-in user profile.
  Future<void> load() async {
    emit(
      state.copyWith(status: ProfileStatus.loading, action: ProfileAction.none),
    );
    try {
      final user = await _fetchCurrentUser();
      if (isClosed) return;
      if (user == null) {
        emit(
          state.copyWith(
            status: ProfileStatus.failure,
            action: ProfileAction.none,
            errorMessage: 'No signed-in user found.',
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          status: ProfileStatus.success,
          action: ProfileAction.none,
          user: user,
        ),
      );
    } on Failure catch (f) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProfileStatus.failure,
          action: ProfileAction.none,
          errorMessage: f.message,
        ),
      );
    }
  }

  /// Updates the user's display name to [displayName].
  Future<void> updateDisplayName(String displayName) async {
    emit(
      state.copyWith(
        status: ProfileStatus.loading,
        action: ProfileAction.saving,
      ),
    );
    try {
      final updated = await _updateDisplayName(displayName: displayName);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProfileStatus.success,
          action: ProfileAction.saved,
          user: updated,
        ),
      );
    } on Failure catch (f) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProfileStatus.failure,
          action: ProfileAction.none,
          errorMessage: f.message,
        ),
      );
    }
  }

  /// Signs out the current user.
  Future<void> signOut() async {
    emit(
      state.copyWith(
        status: ProfileStatus.loading,
        action: ProfileAction.signingOut,
      ),
    );
    try {
      await _signOut();
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProfileStatus.success,
          action: ProfileAction.signedOut,
        ),
      );
    } on Failure catch (f) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProfileStatus.failure,
          action: ProfileAction.none,
          errorMessage: f.message,
        ),
      );
    }
  }
}
