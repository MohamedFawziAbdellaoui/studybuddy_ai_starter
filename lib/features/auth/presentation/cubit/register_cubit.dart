import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/usecases/register.dart';
import 'package:studybuddy/features/auth/presentation/cubit/register_state.dart';

/// Manages new account registration state.
class RegisterCubit extends Cubit<RegisterState> {
  RegisterCubit(this._register) : super(const RegisterState());

  final Register _register;

  /// Attempts to register a new user account.
  Future<void> submit({
    required String displayName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    emit(state.copyWith(status: RegisterStatus.loading));
    try {
      await _register(
        displayName: displayName,
        email: email,
        password: password,
        confirmPassword: confirmPassword,
      );
      if (isClosed) return;
      emit(state.copyWith(status: RegisterStatus.success));
    } on Failure catch (f) {
      if (isClosed) return;
      emit(
        state.copyWith(status: RegisterStatus.failure, errorMessage: f.message),
      );
    }
  }
}
