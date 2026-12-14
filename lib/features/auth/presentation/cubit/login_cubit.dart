import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/sign_in.dart';
import 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._signIn) : super(const LoginState());

  final SignIn _signIn;

  Future<void> signIn({required String email, required String password}) async {
    // Pas de double soumission : on ignore un appel pendant le chargement.
    if (state.isLoading) return;

    emit(state.copyWith(status: LoginStatus.loading));
    try {
      await _signIn(email: email, password: password);
      if (isClosed) return;
      emit(state.copyWith(status: LoginStatus.success));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: LoginStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }
}
