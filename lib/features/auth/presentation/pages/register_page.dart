import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_routes.dart';
import '../../domain/validators/auth_validators.dart';
import '../cubit/register_cubit.dart';
import '../cubit/register_state.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/auth_form_layout.dart';
import '../widgets/email_field.dart';
import '../widgets/password_field.dart';
import '../widgets/submit_button.dart';

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<RegisterCubit>(),
      child: const _RegisterForm(),
    );
  }
}

class _RegisterForm extends StatefulWidget {
  const _RegisterForm();

  @override
  State<_RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<_RegisterForm> {
  final _formKey = GlobalKey<FormState>();

  // Remplis uniquement par les onSaved des champs.
  String _fullName = '';
  String _email = '';
  String _password = '';

  void _submit() {
    final form = _formKey.currentState!;
    if (!form.validate()) return;
    form.save();
    context.read<RegisterCubit>().register(
      fullName: _fullName,
      email: _email,
      password: _password,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthFormLayout(
      title: 'Créer un compte',
      child: BlocBuilder<RegisterCubit, RegisterState>(
        builder: (context, state) {
          return Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                TextFormField(
                  enabled: !state.isLoading,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  autofillHints: const [AutofillHints.name],
                  decoration: const InputDecoration(
                    labelText: 'Nom complet',
                    prefixIcon: Icon(Icons.person_outline),
                    border: OutlineInputBorder(),
                  ),
                  validator: AuthValidators.fullName,
                  onSaved: (value) => _fullName = value ?? '',
                ),
                EmailField(
                  enabled: !state.isLoading,
                  onSaved: (value) => _email = value ?? '',
                ),
                PasswordField(
                  enabled: !state.isLoading,
                  validator: AuthValidators.newPassword,
                  onSaved: (value) => _password = value ?? '',
                  onSubmitted: _submit,
                ),
                if (state.status == RegisterStatus.failure &&
                    state.errorMessage != null)
                  AuthErrorBanner(message: state.errorMessage!),
                SubmitButton(
                  label: 'Créer mon compte',
                  isLoading: state.isLoading,
                  onPressed: _submit,
                ),
                TextButton(
                  onPressed: state.isLoading
                      ? null
                      : () => context.go(AppRoutes.login),
                  child: const Text('Déjà un compte ? Se connecter'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
