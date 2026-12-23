import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';

/// Firestore and Firebase Auth data transfer model for [AppUser].
class AppUserModel {
  const AppUserModel({
    required this.id,
    required this.email,
    required this.displayName,
  });

  final String id;
  final String email;
  final String displayName;

  /// Builds a model from a Firestore `users/{uid}` document map.
  factory AppUserModel.fromMap(Map<String, dynamic> map, {required String id}) {
    return AppUserModel(
      id: id,
      email: map['email'] as String? ?? '',
      displayName: map['displayName'] as String? ?? '',
    );
  }

  /// Builds a model from a Firebase Auth [User] and optional fallback name.
  factory AppUserModel.fromFirebaseUser(User user, {String? displayName}) {
    return AppUserModel(
      id: user.uid,
      email: user.email ?? '',
      displayName: displayName ?? user.displayName ?? '',
    );
  }

  /// Serializes this model for initial `users/{uid}` creation in Firestore.
  Map<String, dynamic> toMap() {
    return {
      'displayName': displayName,
      'email': email,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  /// Converts this data model into a pure domain [AppUser].
  AppUser toEntity() {
    return AppUser(id: id, email: email, displayName: displayName);
  }
}
