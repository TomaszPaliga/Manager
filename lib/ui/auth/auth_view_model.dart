import 'package:flutter/foundation.dart';

import '../../data/repositories/auth_repository.dart';
import '../../domain/exceptions.dart';
import '../../domain/models/app_user.dart';

// Sealed so the compiler checks that every switch handles all the states
sealed class AuthState {
  const AuthState();
}

final class AuthLoggedOut extends AuthState {
  const AuthLoggedOut();
}

final class AuthInProgress extends AuthState {
  const AuthInProgress();
}

final class AuthLoggedIn extends AuthState {
  const AuthLoggedIn(this.user);

  final AppUser user;
}

// Why logging in failed. The login screen picks the translated text.
enum AuthFailure { wrongCredentials, serverUnreachable, sessionExpired, other }

final class AuthError extends AuthState {
  const AuthError(this.reason);

  final AuthFailure reason;
}

class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this._repository);

  final AuthRepository _repository;

  AuthState _state = const AuthLoggedOut();
  // A request can finish after the view model is gone, see _setState
  bool _disposed = false;

  AuthState get state => _state;

  // The router watches this to decide between /login and the rest of the app
  bool get isSignedIn => _state is AuthLoggedIn;

  AppUser? get user => switch (_state) {
    AuthLoggedIn(:final user) => user,
    _ => null,
  };

  // Called once in main.dart before the first frame, so someone who logged
  // in yesterday lands on the dashboard and not on the login screen
  Future<void> restoreSession() async {
    try {
      final user = await _repository.restoreUser();
      if (user != null) {
        _setState(AuthLoggedIn(user));
      }
    } catch (_) {
      // Broken saved session, just show the login screen
    }
  }

  // The server rejected our token, e.g. it was restarted
  void sessionExpired() {
    if (isSignedIn) {
      _setState(const AuthError(AuthFailure.sessionExpired));
    }
  }

  Future<void> login(String username, String password) async {
    _setState(const AuthInProgress());
    try {
      final user = await _repository.login(username, password);
      _setState(AuthLoggedIn(user));
    } on InvalidCredentialsException {
      _setState(const AuthError(AuthFailure.wrongCredentials));
    } on ServerUnreachableException {
      _setState(const AuthError(AuthFailure.serverUnreachable));
    } catch (_) {
      _setState(const AuthError(AuthFailure.other));
    }
  }

  Future<void> logout() async {
    try {
      await _repository.logout();
    } catch (_) {
      // Log out locally even if the server can't be reached
    }
    _setState(const AuthLoggedOut());
  }

  void _setState(AuthState state) {
    _state = state;
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
