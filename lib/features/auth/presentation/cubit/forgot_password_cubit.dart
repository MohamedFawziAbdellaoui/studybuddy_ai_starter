import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/usecases/send_password_reset.dart';
import 'package:studybuddy/features/auth/presentation/cubit/forgot_password_state.dart';

/// Manages password-reset email request state.
class ForgotPasswordCubit extends Cubit<ForgotPasswordState> {
  ForgotPasswordCubit(this._sendPasswordReset)
    : super(const ForgotPasswordState());

  final SendPasswordReset _sendPasswordReset;

  /// Requests a password-reset email for [email].
  Future<void> submit({required String email}) async {
    emit(state.copyWith(status: ForgotPasswordStatus.loading));
    try {
      await _sendPasswordReset(email: email);
      if (isClosed) return;
      emit(state.copyWith(status: ForgotPasswordStatus.success));
    } on Failure catch (f) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ForgotPasswordStatus.failure,
          errorMessage: f.message,
        ),
      );
    }
  }
}
