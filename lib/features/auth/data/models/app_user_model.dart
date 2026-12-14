import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/app_user.dart';

/// Fait le lien entre l'utilisateur Firebase et l'entité [AppUser].
class AppUserModel {
  const AppUserModel({required this.id, required this.email, this.displayName});

  factory AppUserModel.fromFirebaseUser(User user) {
    return AppUserModel(
      id: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
    );
  }

  final String id;
  final String email;
  final String? displayName;

  AppUser toEntity() => AppUser(id: id, email: email, displayName: displayName);
}
