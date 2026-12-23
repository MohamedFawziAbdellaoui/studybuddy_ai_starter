import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/fetch_current_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/sign_out.dart';
import 'package:studybuddy/features/auth/domain/usecases/update_display_name.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_state.dart';

class MockFetchCurrentUser extends Mock implements FetchCurrentUser {}

class MockUpdateDisplayName extends Mock implements UpdateDisplayName {}

class MockSignOut extends Mock implements SignOut {}

void main() {
  late MockFetchCurrentUser fetchCurrentUser;
  late MockUpdateDisplayName updateDisplayName;
  late MockSignOut signOut;

  const user = AppUser(
    id: 'uid-1',
    email: 'student@univ.edu',
    displayName: 'Sara',
  );
  const updatedUser = AppUser(
    id: 'uid-1',
    email: 'student@univ.edu',
    displayName: 'Sara Ben',
  );

  setUp(() {
    fetchCurrentUser = MockFetchCurrentUser();
    updateDisplayName = MockUpdateDisplayName();
    signOut = MockSignOut();
  });

  blocTest<ProfileCubit, ProfileState>(
    'load emits [loading, success] when current user exists',
    build: () {
      when(() => fetchCurrentUser()).thenAnswer((_) async => user);
      return ProfileCubit(fetchCurrentUser, updateDisplayName, signOut);
    },
    act: (cubit) => cubit.load(),
    expect: () => const [
      ProfileState(status: ProfileStatus.loading),
      ProfileState(status: ProfileStatus.success, user: user),
    ],
  );

  blocTest<ProfileCubit, ProfileState>(
    'load emits [loading, failure] when current user is null',
    build: () {
      when(() => fetchCurrentUser()).thenAnswer((_) async => null);
      return ProfileCubit(fetchCurrentUser, updateDisplayName, signOut);
    },
    act: (cubit) => cubit.load(),
    expect: () => const [
      ProfileState(status: ProfileStatus.loading),
      ProfileState(
        status: ProfileStatus.failure,
        errorMessage: 'No signed-in user found.',
      ),
    ],
  );

  blocTest<ProfileCubit, ProfileState>(
    'load emits [loading, failure] when fetchCurrentUser throws Failure',
    build: () {
      when(() => fetchCurrentUser())
          .thenThrow(const NetworkFailure('No connection. Try again.'));
      return ProfileCubit(fetchCurrentUser, updateDisplayName, signOut);
    },
    act: (cubit) => cubit.load(),
    expect: () => const [
      ProfileState(status: ProfileStatus.loading),
      ProfileState(
        status: ProfileStatus.failure,
        errorMessage: 'No connection. Try again.',
      ),
    ],
  );

  blocTest<ProfileCubit, ProfileState>(
    'updateDisplayName emits [loading, success] with updated user',
    build: () {
      when(() => updateDisplayName(displayName: 'Sara Ben'))
          .thenAnswer((_) async => updatedUser);
      return ProfileCubit(fetchCurrentUser, updateDisplayName, signOut);
    },
    seed: () => const ProfileState(status: ProfileStatus.success, user: user),
    act: (cubit) => cubit.updateDisplayName('Sara Ben'),
    expect: () => const [
      ProfileState(
        status: ProfileStatus.loading,
        action: ProfileAction.saving,
        user: user,
      ),
      ProfileState(
        status: ProfileStatus.success,
        action: ProfileAction.saved,
        user: updatedUser,
      ),
    ],
  );

  blocTest<ProfileCubit, ProfileState>(
    'updateDisplayName emits [loading, failure] when use case throws',
    build: () {
      when(() => updateDisplayName(displayName: 'A'))
          .thenThrow(const ValidationFailure('Name must be 2–40 characters'));
      return ProfileCubit(fetchCurrentUser, updateDisplayName, signOut);
    },
    seed: () => const ProfileState(status: ProfileStatus.success, user: user),
    act: (cubit) => cubit.updateDisplayName('A'),
    expect: () => const [
      ProfileState(
        status: ProfileStatus.loading,
        action: ProfileAction.saving,
        user: user,
      ),
      ProfileState(
        status: ProfileStatus.failure,
        action: ProfileAction.none,
        user: user,
        errorMessage: 'Name must be 2–40 characters',
      ),
    ],
  );

  blocTest<ProfileCubit, ProfileState>(
    'signOut emits [loading, success] with signedOut action',
    build: () {
      when(() => signOut()).thenAnswer((_) async {});
      return ProfileCubit(fetchCurrentUser, updateDisplayName, signOut);
    },
    seed: () => const ProfileState(status: ProfileStatus.success, user: user),
    act: (cubit) => cubit.signOut(),
    expect: () => const [
      ProfileState(
        status: ProfileStatus.loading,
        action: ProfileAction.signingOut,
        user: user,
      ),
      ProfileState(
        status: ProfileStatus.success,
        action: ProfileAction.signedOut,
        user: user,
      ),
    ],
  );

  blocTest<ProfileCubit, ProfileState>(
    'signOut emits [loading, failure] when signOut fails',
    build: () {
      when(() => signOut())
          .thenThrow(const NetworkFailure('No connection. Try again.'));
      return ProfileCubit(fetchCurrentUser, updateDisplayName, signOut);
    },
    seed: () => const ProfileState(status: ProfileStatus.success, user: user),
    act: (cubit) => cubit.signOut(),
    expect: () => const [
      ProfileState(
        status: ProfileStatus.loading,
        action: ProfileAction.signingOut,
        user: user,
      ),
      ProfileState(
        status: ProfileStatus.failure,
        action: ProfileAction.none,
        user: user,
        errorMessage: 'No connection. Try again.',
      ),
    ],
  );
}
