import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_routes.dart';
import '../../domain/validators/auth_validators.dart';
import '../cubit/login_cubit.dart';
import '../cubit/login_state.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/auth_form_layout.dart';
import '../widgets/email_field.dart';
import '../widgets/password_field.dart';
import '../widgets/submit_button.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<LoginCubit>(),
      child: const _LoginForm(),
    );
  }
}

class _LoginForm extends StatefulWidget {
  const _LoginForm();

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final _formKey = GlobalKey<FormState>();

  // Remplis uniquement par les onSaved des champs.
  String _email = '';
  String _password = '';

  void _submit() {
    final form = _formKey.currentState!;
    // 1. validate() : si un champ est invalide, on s'arrête (aucun appel réseau).
    if (!form.validate()) return;
    // 2. save() : appelle le onSaved de chaque champ → remplit _email et _password.
    form.save();
    // 3. Appel Firebase, via le Cubit (jamais directement depuis le widget).
    context.read<LoginCubit>().signIn(email: _email, password: _password);
  }

  @override
  Widget build(BuildContext context) {
    // La redirection vers l'accueil après la connexion est faite par le
    // routeur, qui écoute l'état de la session.
    return AuthFormLayout(
      title: 'Connexion',
      child: BlocBuilder<LoginCubit, LoginState>(
        builder: (context, state) {
          return Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                EmailField(
                  enabled: !state.isLoading,
                  onSaved: (value) => _email = value ?? '',
                ),
                PasswordField(
                  enabled: !state.isLoading,
                  validator: AuthValidators.password,
                  onSaved: (value) => _password = value ?? '',
                  onSubmitted: _submit,
                ),
                if (state.status == LoginStatus.failure &&
                    state.errorMessage != null)
                  AuthErrorBanner(message: state.errorMessage!),
                SubmitButton(
                  label: 'Se connecter',
                  isLoading: state.isLoading,
                  onPressed: _submit,
                ),
                TextButton(
                  onPressed: state.isLoading
                      ? null
                      : () => context.go(AppRoutes.register),
                  child: const Text('Pas encore de compte ? Créer un compte'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
