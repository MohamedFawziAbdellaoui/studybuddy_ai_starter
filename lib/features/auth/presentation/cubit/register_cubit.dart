import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/register.dart';
import 'register_state.dart';

class RegisterCubit extends Cubit<RegisterState> {
  RegisterCubit(this._register) : super(const RegisterState());

  final Register _register;

  Future<void> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    if (state.isLoading) return;

    emit(state.copyWith(status: RegisterStatus.loading));
    try {
      await _register(fullName: fullName, email: email, password: password);
      if (isClosed) return;
      emit(state.copyWith(status: RegisterStatus.success));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: RegisterStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }
}
