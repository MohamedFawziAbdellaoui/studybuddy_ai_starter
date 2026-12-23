import 'package:flutter/material.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/core/router/app_router.dart';
import 'package:studybuddy/core/theme/app_theme.dart';

/// Root widget for StudyBuddy.
class StudyBuddyApp extends StatelessWidget {
  const StudyBuddyApp({super.key, this.routerConfig});

  final RouterConfig<Object>? routerConfig;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'StudyBuddy',
      theme: AppTheme.light,
      routerConfig: routerConfig ?? sl<AppRouter>().router,
    );
  }
}
