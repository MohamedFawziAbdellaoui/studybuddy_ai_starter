import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/sign_up.dart';
import 'sign_up_state.dart';

class SignUpCubit extends Cubit<SignUpState> {
  SignUpCubit(this._signUp) : super(const SignUpState());

  final SignUp _signUp;

  Future<void> submit({
    required String fullName,
    required String email,
    required String password,
  }) async {
    emit(state.copyWith(status: SignUpStatus.loading, errorMessage: null));
    try {
      await _signUp(fullName: fullName, email: email, password: password);
      emit(state.copyWith(status: SignUpStatus.success, errorMessage: null));
    } on Failure catch (e) {
      emit(
        state.copyWith(status: SignUpStatus.failure, errorMessage: e.message),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: SignUpStatus.failure,
          errorMessage: 'Une erreur inattendue est survenue.',
        ),
      );
    }
  }

  void resetError() {
    if (state.status == SignUpStatus.failure) {
      emit(state.copyWith(status: SignUpStatus.initial, errorMessage: null));
    }
  }
}
