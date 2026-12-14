import 'package:flutter/material.dart';

/// Mise en page commune aux écrans de connexion et d'inscription :
/// centrée, défilable, largeur limitée sur grand écran.
class AuthFormLayout extends StatelessWidget {
  const AuthFormLayout({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 24,
                children: [
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  child,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
