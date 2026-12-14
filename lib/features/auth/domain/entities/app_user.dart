import 'package:equatable/equatable.dart';

/// L'utilisateur connecté, vu par l'application (pas par Firebase).
class AppUser extends Equatable {
  const AppUser({required this.id, required this.email, this.displayName});

  final String id;
  final String email;
  final String? displayName;

  @override
  List<Object?> get props => [id, email, displayName];
}
