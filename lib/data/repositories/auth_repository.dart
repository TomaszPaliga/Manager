import '../../domain/models/app_user.dart';

abstract interface class AuthRepository {
  // Throws InvalidCredentialsException if the login or password is wrong
  Future<AppUser> login(String username, String password);

  Future<void> logout();

  // The user from the last session on this device, null if there isn't one.
  // Reads only local storage, so it works offline too.
  Future<AppUser?> restoreUser();
}
