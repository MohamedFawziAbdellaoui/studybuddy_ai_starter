import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockFirebaseFirestore extends Mock implements FirebaseFirestore {}

class MockUserCredential extends Mock implements UserCredential {}

class MockUser extends Mock implements User {}

// ignore: subtype_of_sealed_class
class MockCollectionReference extends Mock
    implements CollectionReference<Map<String, dynamic>> {}

// ignore: subtype_of_sealed_class
class MockDocumentReference extends Mock
    implements DocumentReference<Map<String, dynamic>> {}

// ignore: subtype_of_sealed_class
class MockDocumentSnapshot extends Mock
    implements DocumentSnapshot<Map<String, dynamic>> {}

void main() {
  late MockFirebaseAuth firebaseAuth;
  late MockFirebaseFirestore firestore;
  late MockCollectionReference usersCollection;
  late MockDocumentReference userDoc;
  late MockDocumentSnapshot userSnapshot;
  late MockUserCredential userCredential;
  late MockUser firebaseUser;
  late AuthRepositoryImpl repository;

  setUp(() {
    firebaseAuth = MockFirebaseAuth();
    firestore = MockFirebaseFirestore();
    usersCollection = MockCollectionReference();
    userDoc = MockDocumentReference();
    userSnapshot = MockDocumentSnapshot();
    userCredential = MockUserCredential();
    firebaseUser = MockUser();

    when(() => firestore.collection('users')).thenReturn(usersCollection);
    when(() => usersCollection.doc('uid-1')).thenReturn(userDoc);
    when(() => firebaseUser.uid).thenReturn('uid-1');
    when(() => firebaseUser.email).thenReturn('student@univ.edu');
    when(() => firebaseUser.displayName).thenReturn('Sara');
    when(() => userCredential.user).thenReturn(firebaseUser);

    repository = AuthRepositoryImpl(firebaseAuth, firestore);
  });

  group('signIn', () {
    test('returns resolved Firestore profile user on success', () async {
      when(
        () => firebaseAuth.signInWithEmailAndPassword(
          email: 'student@univ.edu',
          password: 'password123',
        ),
      ).thenAnswer((_) async => userCredential);
      when(() => userDoc.get()).thenAnswer((_) async => userSnapshot);
      when(() => userSnapshot.data()).thenReturn({
        'displayName': 'Sara Firestore',
        'email': 'student@univ.edu',
      });

      final result = await repository.signIn(
        email: 'student@univ.edu',
        password: 'password123',
      );

      expect(
        result,
        const AppUser(
          id: 'uid-1',
          email: 'student@univ.edu',
          displayName: 'Sara Firestore',
        ),
      );
    });

    test(
      'maps wrong-password and user-not-found to generic AuthFailure',
      () async {
        when(
          () => firebaseAuth.signInWithEmailAndPassword(
            email: 'student@univ.edu',
            password: 'wrong',
          ),
        ).thenThrow(FirebaseAuthException(code: 'wrong-password'));

        await expectLater(
          () => repository.signIn(email: 'student@univ.edu', password: 'wrong'),
          throwsA(
            isA<AuthFailure>().having(
              (f) => f.message,
              'message',
              'Wrong email or password',
            ),
          ),
        );
      },
    );
  });

  group('register', () {
    test(
      'retries Firestore profile write once and succeeds on second attempt',
      () async {
        var setCalls = 0;
        when(
          () => firebaseAuth.createUserWithEmailAndPassword(
            email: 'student@univ.edu',
            password: 'password123',
          ),
        ).thenAnswer((_) async => userCredential);
        when(() => firebaseUser.updateDisplayName('Sara'))
            .thenAnswer((_) async {});
        when(() => userDoc.set(any())).thenAnswer((_) async {
          setCalls++;
          if (setCalls == 1) {
            throw FirebaseException(plugin: 'firestore', code: 'unavailable');
          }
        });

        final result = await repository.register(
          displayName: 'Sara',
          email: 'student@univ.edu',
          password: 'password123',
        );

        expect(
          result,
          const AppUser(
            id: 'uid-1',
            email: 'student@univ.edu',
            displayName: 'Sara',
          ),
        );
        verify(() => userDoc.set(any())).called(2);
        verifyNever(() => firebaseUser.delete());
      },
    );

    test(
      'rolls back created user and signs out when Firestore retry fails',
      () async {
        when(
          () => firebaseAuth.createUserWithEmailAndPassword(
            email: 'student@univ.edu',
            password: 'password123',
          ),
        ).thenAnswer((_) async => userCredential);
        when(() => firebaseUser.updateDisplayName('Sara'))
            .thenAnswer((_) async {});
        when(() => userDoc.set(any())).thenThrow(
          FirebaseException(plugin: 'firestore', code: 'unavailable'),
        );
        when(() => firebaseUser.delete()).thenAnswer((_) async {});
        when(() => firebaseAuth.signOut()).thenAnswer((_) async {});

        await expectLater(
          () => repository.register(
            displayName: 'Sara',
            email: 'student@univ.edu',
            password: 'password123',
          ),
          throwsA(isA<NetworkFailure>()),
        );

        verify(() => userDoc.set(any())).called(2);
        verify(() => firebaseUser.delete()).called(1);
        verify(() => firebaseAuth.signOut()).called(1);
      },
    );

    test('rolls back created user when updateDisplayName fails', () async {
      when(
        () => firebaseAuth.createUserWithEmailAndPassword(
          email: 'student@univ.edu',
          password: 'password123',
        ),
      ).thenAnswer((_) async => userCredential);
      when(() => firebaseUser.updateDisplayName('Sara'))
          .thenThrow(FirebaseAuthException(code: 'network-request-failed'));
      when(() => firebaseUser.delete()).thenAnswer((_) async {});
      when(() => firebaseAuth.signOut()).thenAnswer((_) async {});

      await expectLater(
        () => repository.register(
          displayName: 'Sara',
          email: 'student@univ.edu',
          password: 'password123',
        ),
        throwsA(isA<NetworkFailure>()),
      );

      verify(() => firebaseUser.delete()).called(1);
      verify(() => firebaseAuth.signOut()).called(1);
    });

    test(
      'gates authStateChanges during registration until profile is written',
      () async {
        final authController = StreamController<User?>.broadcast();
        final setCompleter = Completer<void>();
        when(() => firebaseAuth.authStateChanges())
            .thenAnswer((_) => authController.stream);
        when(
          () => firebaseAuth.createUserWithEmailAndPassword(
            email: 'student@univ.edu',
            password: 'password123',
          ),
        ).thenAnswer((_) async {
          // Simulate Firebase emitting the newly created user immediately.
          authController.add(firebaseUser);
          return userCredential;
        });
        when(() => firebaseUser.updateDisplayName('Sara'))
            .thenAnswer((_) async {});
        when(() => userDoc.set(any())).thenAnswer((_) => setCompleter.future);

        final emitted = <AppUser?>[];
        final sub = repository.authStateChanges().listen(emitted.add);

        final registerFuture = repository.register(
          displayName: 'Sara',
          email: 'student@univ.edu',
          password: 'password123',
        );
        await Future<void>.delayed(Duration.zero);

        expect(emitted, isEmpty);

        setCompleter.complete();
        final result = await registerFuture;
        await Future<void>.delayed(Duration.zero);

        expect(emitted, [result]);

        await sub.cancel();
        await authController.close();
      },
    );
  });

  group('sendPasswordReset', () {
    test('does not throw when user-not-found is returned', () async {
      when(() => firebaseAuth.sendPasswordResetEmail(email: 'missing@univ.edu'))
          .thenThrow(FirebaseAuthException(code: 'user-not-found'));

      await repository.sendPasswordReset(email: 'missing@univ.edu');
    });
  });

  group('fetchCurrentUser', () {
    test('reads displayName from Firestore users/{uid}', () async {
      when(() => firebaseAuth.currentUser).thenReturn(firebaseUser);
      when(() => userDoc.get()).thenAnswer((_) async => userSnapshot);
      when(() => userSnapshot.data()).thenReturn({
        'displayName': 'Sara From Firestore',
        'email': 'student@univ.edu',
      });

      final user = await repository.fetchCurrentUser();

      expect(
        user,
        const AppUser(
          id: 'uid-1',
          email: 'student@univ.edu',
          displayName: 'Sara From Firestore',
        ),
      );
    });
  });

  group('updateDisplayName', () {
    test('updates Firestore users/{uid} and FirebaseAuth user', () async {
      when(() => firebaseAuth.currentUser).thenReturn(firebaseUser);
      when(() => userDoc.set(any(), any())).thenAnswer((_) async {});
      when(() => firebaseUser.updateDisplayName('Sara Ben'))
          .thenAnswer((_) async {});

      final updated = await repository.updateDisplayName(
        displayName: 'Sara Ben',
      );

      expect(
        updated,
        const AppUser(
          id: 'uid-1',
          email: 'student@univ.edu',
          displayName: 'Sara Ben',
        ),
      );
    });
  });
}
