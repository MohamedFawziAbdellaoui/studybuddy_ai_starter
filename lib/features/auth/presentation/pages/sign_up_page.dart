import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../cubit/sign_up_cubit.dart';
import '../cubit/sign_up_state.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  String _fullName = '';
  String _email = '';
  String _password = '';
  bool _obscurePassword = true;

  String? _validateFullName(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Le nom complet est obligatoire.';
    if (v.length < 2) return 'Le nom doit contenir au moins 2 caract├â┬¿res.';
    return null;
  }

  String? _validateEmail(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'L├óÔé¼Ôäóe-mail est obligatoire.';
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(v)) return 'Entrez une adresse e-mail valide.';
    return null;
  }

  String? _validatePassword(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Le mot de passe est obligatoire.';
    if (v.length < 6) {
      return 'Le mot de passe doit contenir au moins 6 caract├â┬¿res.';
    }
    return null;
  }

  void _submit(BuildContext context) {
    final form = _formKey.currentState;
    if (form == null) {
      return;
    }
    if (!form.validate()) {
      return;
    }
    form.save();
    context.read<SignUpCubit>().submit(
      fullName: _fullName,
      email: _email,
      password: _password,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SignUpCubit>(),
      child: BlocConsumer<SignUpCubit, SignUpState>(
        listener: (context, state) {
          if (state.status == SignUpStatus.failure &&
              state.errorMessage != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(state.errorMessage!),
                  backgroundColor: Theme.of(context).colorScheme.error,
                ),
              );
          }
          if (state.status == SignUpStatus.success) {
            context.go('/home');
          }
        },
        builder: (context, state) {
          final isLoading = state.status == SignUpStatus.loading;
          return Scaffold(
            appBar: AppBar(title: const Text('Cr├â┬®er un compte')),
            body: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Icon(
                            Icons.person_add_alt_1_rounded,
                            size: 72,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Rejoignez StudyBuddy',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Cr├â┬®ez votre compte pour commencer.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: Colors.grey.shade700),
                          ),
                          const SizedBox(height: 32),
                          TextFormField(
                            key: const Key('signup_full_name'),
                            decoration: const InputDecoration(
                              labelText: 'Nom complet',
                              hintText: 'Ex. Lina Benali',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                            textInputAction: TextInputAction.next,
                            textCapitalization: TextCapitalization.words,
                            autofillHints: const [AutofillHints.name],
                            validator: _validateFullName,
                            onSaved: (value) =>
                                _fullName = (value ?? '').trim(),
                            enabled: !isLoading,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            key: const Key('signup_email'),
                            decoration: const InputDecoration(
                              labelText: 'E-mail',
                              hintText: 'vous@example.com',
                              prefixIcon: Icon(Icons.email_outlined),
                            ),
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.email],
                            validator: _validateEmail,
                            onSaved: (value) => _email = (value ?? '').trim(),
                            enabled: !isLoading,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            key: const Key('signup_password'),
                            decoration: InputDecoration(
                              labelText: 'Mot de passe',
                              hintText: 'Au moins 6 caract├â┬¿res',
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                onPressed: () {
                                  setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  );
                                },
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                                tooltip: _obscurePassword
                                    ? 'Afficher le mot de passe'
                                    : 'Masquer le mot de passe',
                              ),
                            ),
                            obscureText: _obscurePassword,
                            textInputAction: TextInputAction.done,
                            autofillHints: const [AutofillHints.newPassword],
                            validator: _validatePassword,
                            onSaved: (value) => _password = value ?? '',
                            onFieldSubmitted: (_) =>
                                isLoading ? null : _submit(context),
                            enabled: !isLoading,
                          ),
                          const SizedBox(height: 24),
                          FilledButton(
                            onPressed: isLoading
                                ? null
                                : () => _submit(context),
                            child: isLoading
                                ? const SizedBox(
                                    height: 22,
                                    width: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.4,
                                    ),
                                  )
                                : const Text('Cr├â┬®er mon compte'),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('D├â┬®j├â┬á un compte ?'),
                              TextButton(
                                onPressed: isLoading
                                    ? null
                                    : () => context.go('/login'),
                                child: const Text('Se connecter'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
