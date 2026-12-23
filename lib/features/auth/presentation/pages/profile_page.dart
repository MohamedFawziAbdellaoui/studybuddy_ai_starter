import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/core/router/app_router.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/validators/auth_validators.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_state.dart';
import 'package:studybuddy/features/auth/presentation/widgets/auth_text_field.dart';

/// User profile page showing display name, read-only email, and sign-out.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProfileCubit>()..load(),
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatefulWidget {
  const _ProfileView();

  @override
  State<_ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<_ProfileView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  String? _syncedUserId;
  String? _syncedName;

  @override
  void initState() {
    super.initState();
    _syncControllers(context.read<ProfileCubit>().state);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _syncControllers(ProfileState state) {
    final user = state.user;
    if (user == null) return;
    if (_syncedUserId != user.id || _syncedName != user.displayName) {
      _nameController.text = user.displayName;
      _emailController.text = user.email;
      _syncedUserId = user.id;
      _syncedName = user.displayName;
    }
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<ProfileCubit>().updateDisplayName(_nameController.text);
  }

  void _onStateChanged(BuildContext context, ProfileState state) {
    _syncControllers(state);
    if (state.action == ProfileAction.saved) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Profile updated')));
    } else if (state.action == ProfileAction.signedOut) {
      GoRouter.maybeOf(context)?.go(AppRouter.login);
    } else if (state.status == ProfileStatus.failure &&
        state.user != null &&
        state.errorMessage != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: BlocConsumer<ProfileCubit, ProfileState>(
        listener: _onStateChanged,
        builder: (context, state) {
          final user = state.user;
          if ((state.status == ProfileStatus.initial ||
                  state.status == ProfileStatus.loading) &&
              user == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (user == null) {
            return _ProfileErrorView(
              message: state.errorMessage ?? 'No profile data available.',
              onRetry: () => context.read<ProfileCubit>().load(),
            );
          }

          return _ProfileForm(
            formKey: _formKey,
            nameController: _nameController,
            emailController: _emailController,
            user: user,
            state: state,
            onSave: _save,
            onSignOut: () => context.read<ProfileCubit>().signOut(),
          );
        },
      ),
    );
  }
}

class _ProfileErrorView extends StatelessWidget {
  const _ProfileErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}

class _ProfileForm extends StatelessWidget {
  const _ProfileForm({
    required this.formKey,
    required this.nameController,
    required this.emailController,
    required this.user,
    required this.state,
    required this.onSave,
    required this.onSignOut,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final AppUser user;
  final ProfileState state;
  final VoidCallback onSave;
  final VoidCallback onSignOut;

  String get _initial {
    final source = user.displayName.trim().isNotEmpty
        ? user.displayName.trim()
        : user.email.trim();
    return source.isNotEmpty ? source[0].toUpperCase() : '?';
  }

  @override
  Widget build(BuildContext context) {
    final isBusy = state.status == ProfileStatus.loading;
    final isSaving = isBusy && state.action == ProfileAction.saving;
    final isSigningOut = isBusy && state.action == ProfileAction.signingOut;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: CircleAvatar(
                    radius: 36,
                    child: Text(
                      _initial,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                AuthTextField(
                  controller: nameController,
                  label: 'Display name',
                  prefixIcon: Icons.person_outline,
                  enabled: !isBusy,
                  textInputAction: TextInputAction.done,
                  validator: (v) => AuthValidators.validateDisplayName(v ?? ''),
                  onFieldSubmitted: (_) => isBusy ? null : onSave(),
                ),
                const SizedBox(height: 16),
                AuthTextField(
                  controller: emailController,
                  label: 'Email',
                  prefixIcon: Icons.email_outlined,
                  enabled: false,
                  readOnly: true,
                ),
                const SizedBox(height: 24),
                _ProfileSubmitButton(
                  label: 'Save',
                  isLoading: isSaving,
                  isBusy: isBusy,
                  onPressed: onSave,
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: isBusy ? null : onSignOut,
                  child: isSigningOut
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Sign out'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileSubmitButton extends StatelessWidget {
  const _ProfileSubmitButton({
    required this.label,
    required this.isLoading,
    required this.isBusy,
    required this.onPressed,
  });

  final String label;
  final bool isLoading;
  final bool isBusy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: isBusy ? null : onPressed,
      child: isLoading
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(label),
    );
  }
}
