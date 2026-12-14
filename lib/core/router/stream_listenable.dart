import 'dart:async';

import 'package:flutter/foundation.dart';

/// Transforme un Stream en Listenable pour `GoRouter.refreshListenable` :
/// à chaque événement, le routeur réévalue sa redirection.
class StreamListenable extends ChangeNotifier {
  StreamListenable(Stream<Object?> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
