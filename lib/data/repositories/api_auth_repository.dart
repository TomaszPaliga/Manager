import 'dart:convert';

import '../../domain/exceptions.dart';
import '../../domain/models/app_user.dart';
import '../services/api_exception.dart';
import '../services/local_store.dart';
import '../services/manager_api.dart';
import '../services/token_store.dart';
import 'auth_repository.dart';

// The password is checked by the server, the app only keeps the token it gets
// back. Token goes to secure storage, the user's name to shared_preferences.
class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository({
    required this._api,
    required this._tokens,
    required this._store,
  });

  final ManagerApi _api;
  final TokenStore _tokens;
  final LocalStore _store;

  @override
  Future<AppUser> login(String username, String password) async {
    final JsonMap json;
    try {
      json = await _api.login(username, password);
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        throw const InvalidCredentialsException();
      }
      rethrow;
    } on FormatException {
      rethrow;
    } catch (_) {
      // No answer at all: server not started, wrong address or a timeout
      throw const ServerUnreachableException();
    }

    final token = json['token'];
    final userJson = json['user'];
    if (token is! String || token.isEmpty || userJson is! JsonMap) {
      throw const FormatException('Login response is missing token or user');
    }
    final user = AppUser.fromJson(userJson);

    // Drop the previous person's cache before saving the new session
    await _store.clearUserData();
    await _tokens.write(token);
    await _store.saveUserJson(jsonEncode(user.toJson()));
    return user;
  }

  @override
  Future<void> logout() async {
    try {
      await _api.logout();
    } catch (_) {
      // Offline or the token already expired, clear it locally anyway
    }
    await _tokens.clear();
    await _store.clearUserData();
  }

  @override
  Future<AppUser?> restoreUser() async {
    final token = await _tokens.read();
    final saved = _store.savedUserJson;
    if (token == null || saved == null) {
      return null;
    }
    final json = jsonDecode(saved);
    if (json is! JsonMap) {
      return null;
    }
    try {
      return AppUser.fromJson(json);
    } on FormatException {
      return null;
    }
  }
}
