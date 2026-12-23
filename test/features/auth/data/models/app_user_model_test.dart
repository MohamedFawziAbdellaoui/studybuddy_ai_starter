import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/features/auth/data/models/app_user_model.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';

class MockFirebaseUser extends Mock implements User {}

void main() {
  group('AppUserModel', () {
    test('fromMap parses displayName and email with id', () {
      final model = AppUserModel.fromMap({
        'displayName': 'Sara',
        'email': 'student@univ.edu',
      }, id: 'uid-1');

      expect(model.id, 'uid-1');
      expect(model.displayName, 'Sara');
      expect(model.email, 'student@univ.edu');
    });

    test('fromMap defaults missing fields to empty string', () {
      final model = AppUserModel.fromMap(const {}, id: 'uid-1');

      expect(model.displayName, '');
      expect(model.email, '');
    });

    test('fromFirebaseUser uses fallback displayName when provided', () {
      final user = MockFirebaseUser();
      when(() => user.uid).thenReturn('uid-1');
      when(() => user.email).thenReturn('student@univ.edu');
      when(() => user.displayName).thenReturn('Old Name');

      final model = AppUserModel.fromFirebaseUser(
        user,
        displayName: 'New Name',
      );

      expect(model.id, 'uid-1');
      expect(model.email, 'student@univ.edu');
      expect(model.displayName, 'New Name');
    });

    test('toMap includes displayName, email, and serverTimestamp', () {
      const model = AppUserModel(
        id: 'uid-1',
        email: 'student@univ.edu',
        displayName: 'Sara',
      );

      final map = model.toMap();

      expect(map['displayName'], 'Sara');
      expect(map['email'], 'student@univ.edu');
      expect(map['createdAt'], isA<FieldValue>());
    });

    test('toEntity converts model to pure domain AppUser', () {
      const model = AppUserModel(
        id: 'uid-1',
        email: 'student@univ.edu',
        displayName: 'Sara',
      );

      expect(
        model.toEntity(),
        const AppUser(
          id: 'uid-1',
          email: 'student@univ.edu',
          displayName: 'Sara',
        ),
      );
    });
  });
}
