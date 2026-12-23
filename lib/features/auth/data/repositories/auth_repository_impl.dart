import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/data/models/app_user_model.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';

/// Firebase Auth + Cloud Firestore implementation of [AuthRepository].
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._firebaseAuth, this._firestore);

  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;
  bool _isRegistering = false;
  final StreamController<AppUser?> _registrationController =
      StreamController<AppUser?>.broadcast();

  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestore.collection('users');

  @override
  Stream<AppUser?> authStateChanges() {
    late StreamController<AppUser?> controller;
    StreamSubscription<User?>? authSub;
    StreamSubscription<AppUser?>? regSub;

    controller = StreamController<AppUser?>(
      onListen: () {
        authSub = _firebaseAuth.authStateChanges().listen((user) async {
          if (_isRegistering) return;
          if (user == null) {
            if (!controller.isClosed) controller.add(null);
            return;
          }
          final resolved = await _resolveUser(user);
          if (!_isRegistering && !controller.isClosed) {
            controller.add(resolved);
          }
        }, onError: controller.addError);

        regSub = _registrationController.stream.listen((user) {
          if (!controller.isClosed) controller.add(user);
        }, onError: controller.addError);
      },
      onCancel: () async {
        await authSub?.cancel();
        await regSub?.cancel();
      },
    );

    return controller.stream;
  }

  @override
  AppUser? get currentUser {
    if (_isRegistering) return null;
    final user = _firebaseAuth.currentUser;
    if (user == null) return null;
    return AppUserModel.fromFirebaseUser(user).toEntity();
  }

  @override
  Future<AppUser?> fetchCurrentUser() async {
    if (_isRegistering) return null;
    final user = _firebaseAuth.currentUser;
    if (user == null) return null;
    return _resolveUser(user);
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthFailure('Could not sign in. Please try again.');
      }
      return await _resolveUser(user);
    } on FirebaseAuthException catch (e) {
      throw _mapAuthException(e, isSignIn: true);
    } on FirebaseException catch (e) {
      throw _mapFirebaseException(
        e,
        fallbackMessage: 'Could not sign in. Try again.',
      );
    }
  }

  @override
  Future<AppUser> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    _isRegistering = true;
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final createdUser = credential.user;
      if (createdUser == null) {
        throw const AuthFailure('Could not create account. Please try again.');
      }

      final model = AppUserModel(
        id: createdUser.uid,
        email: email,
        displayName: displayName,
      );

      try {
        await createdUser.updateDisplayName(displayName);
        await _writeUserProfileWithRetry(createdUser, model);
      } on Failure {
        rethrow;
      } on FirebaseAuthException catch (e) {
        await _rollbackCreatedUser(createdUser);
        throw _mapAuthException(e);
      } on FirebaseException catch (e) {
        await _rollbackCreatedUser(createdUser);
        throw _mapFirebaseException(
          e,
          fallbackMessage: 'Could not save your profile. Try again.',
        );
      }

      final entity = model.toEntity();
      _isRegistering = false;
      _registrationController.add(entity);
      return entity;
    } on Failure {
      rethrow;
    } on FirebaseAuthException catch (e) {
      throw _mapAuthException(e);
    } on FirebaseException catch (e) {
      throw _mapFirebaseException(
        e,
        fallbackMessage: 'Could not create account. Try again.',
      );
    } finally {
      _isRegistering = false;
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
    } on FirebaseAuthException catch (e) {
      throw _mapAuthException(e);
    } on FirebaseException catch (e) {
      throw _mapFirebaseException(
        e,
        fallbackMessage: 'Could not sign out. Try again.',
      );
    }
  }

  @override
  Future<void> sendPasswordReset({required String email}) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      // Never disclose whether an account exists for the given email.
      if (e.code == 'user-not-found' || e.code == 'invalid-email') {
        return;
      }
      throw _mapAuthException(e);
    } on FirebaseException catch (e) {
      throw _mapFirebaseException(
        e,
        fallbackMessage: 'Could not send reset email. Try again.',
      );
    }
  }

  @override
  Future<AppUser> updateDisplayName({required String displayName}) async {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw const AuthFailure('You must be signed in.');
    }

    try {
      await _usersCollection.doc(user.uid).set({
        'displayName': displayName,
      }, SetOptions(merge: true));
      await user.updateDisplayName(displayName);
      return AppUserModel.fromFirebaseUser(
        user,
        displayName: displayName,
      ).toEntity();
    } on FirebaseAuthException catch (e) {
      throw _mapAuthException(e);
    } on FirebaseException catch (e) {
      throw _mapFirebaseException(
        e,
        fallbackMessage: 'Could not save your profile. Try again.',
      );
    }
  }

  Future<AppUser> _resolveUser(User user) async {
    try {
      final doc = await _usersCollection.doc(user.uid).get();
      final data = doc.data();
      if (data != null) {
        final model = AppUserModel.fromMap(data, id: user.uid);
        final resolvedName = model.displayName.isNotEmpty
            ? model.displayName
            : (user.displayName ?? '');
        return AppUser(
          id: user.uid,
          email: model.email.isNotEmpty ? model.email : (user.email ?? ''),
          displayName: resolvedName,
        );
      }
    } on FirebaseException {
      // Fall back to FirebaseAuth user data when offline or doc missing.
    }
    return AppUserModel.fromFirebaseUser(user).toEntity();
  }

  Future<void> _writeUserProfileWithRetry(User user, AppUserModel model) async {
    try {
      await _usersCollection.doc(user.uid).set(model.toMap());
    } on FirebaseException {
      try {
        await _usersCollection.doc(user.uid).set(model.toMap());
      } on FirebaseException catch (retryError) {
        await _rollbackCreatedUser(user);
        throw _mapFirebaseException(
          retryError,
          fallbackMessage: 'Could not save your profile. Try again.',
        );
      }
    }
  }

  Future<void> _rollbackCreatedUser(User user) async {
    try {
      await user.delete();
    } on FirebaseException {
      // If account deletion fails (e.g. offline), ensure user is signed out.
    }
    try {
      await _firebaseAuth.signOut();
    } on FirebaseException {
      // Best-effort sign-out after failed profile write.
    }
  }

  Failure _mapAuthException(
    FirebaseAuthException exception, {
    bool isSignIn = false,
  }) {
    switch (exception.code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        if (isSignIn) {
          return const AuthFailure('Wrong email or password');
        }
        return const AuthFailure('Session expired. Please sign in again.');
      case 'invalid-email':
        if (isSignIn) {
          return const AuthFailure('Wrong email or password');
        }
        return const ValidationFailure('Enter a valid email');
      case 'email-already-in-use':
        return const AuthFailure('This email is already used');
      case 'weak-password':
        return const ValidationFailure(
          'Password must be at least 8 characters',
        );
      case 'network-request-failed':
        return const NetworkFailure('No connection. Try again.');
      case 'too-many-requests':
        return const AuthFailure('Too many attempts. Wait a moment.');
      case 'user-disabled':
        return const AuthFailure('This account has been disabled.');
      case 'requires-recent-login':
      case 'user-token-expired':
        return const AuthFailure('Session expired. Please sign in again.');
      default:
        return const AuthFailure('Authentication failed. Try again.');
    }
  }

  Failure _mapFirebaseException(
    FirebaseException exception, {
    required String fallbackMessage,
  }) {
    if (exception.code == 'unavailable' ||
        exception.code == 'network-request-failed') {
      return const NetworkFailure('No connection. Try again.');
    }
    return AuthFailure(fallbackMessage);
  }
}
