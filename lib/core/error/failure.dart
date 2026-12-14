/// Erreurs « métier » de l'application.
///
/// La couche data attrape les exceptions Firebase et les transforme en
/// [Failure]. Le [message] est déjà rédigé pour l'utilisateur (en français) :
/// la couche presentation peut l'afficher tel quel.
sealed class Failure implements Exception {
  const Failure(this.message);

  final String message;

  @override
  String toString() => message;
}

class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

class AiFailure extends Failure {
  const AiFailure(super.message);
}
