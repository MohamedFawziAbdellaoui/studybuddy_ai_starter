import 'package:flutter/material.dart';

/// Affiché au démarrage, le temps que Firebase dise si on est connecté.
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
