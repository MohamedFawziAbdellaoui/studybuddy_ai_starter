import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/session_cubit.dart';
import '../cubit/session_state.dart';

/// Accueil provisoire (`/subjects`) : le vrai contenu arrive avec F2.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SessionCubit, SessionState>(
      builder: (context, state) {
        final user = state.user;
        final name = user?.displayName;
        return Scaffold(
          appBar: AppBar(title: const Text('StudyBuddy')),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 12,
                children: [
                  Text(
                    name == null || name.isEmpty
                        ? 'Bonjour !'
                        : 'Bonjour, $name',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  if (user != null) Text(user.email),
                  const SizedBox(height: 12),
                  FilledButton.tonalIcon(
                    onPressed: () => context.read<SessionCubit>().signOut(),
                    icon: const Icon(Icons.logout),
                    label: const Text('Se déconnecter'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
