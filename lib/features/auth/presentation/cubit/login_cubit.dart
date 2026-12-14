import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/sign_in.dart';
import 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._signIn) : super(const LoginState());

  final SignIn _signIn;

  Future<void> submit({required String email, required String password}) async {
    emit(state.copyWith(status: LoginStatus.loading, errorMessage: null));
    try {
      await _signIn(email: email, password: password);
      emit(state.copyWith(status: LoginStatus.success, errorMessage: null));
    } on Failure catch (e) {
      emit(
        state.copyWith(status: LoginStatus.failure, errorMessage: e.message),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: LoginStatus.failure,
          errorMessage: 'Une erreur inattendue est survenue.',
        ),
      );
    }
  }

  void resetError() {
    if (state.status == LoginStatus.failure) {
      emit(state.copyWith(status: LoginStatus.initial, errorMessage: null));
    }
  }
}
