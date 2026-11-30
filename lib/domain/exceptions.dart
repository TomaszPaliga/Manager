// Wrong login or password, as opposed to a network problem
class InvalidCredentialsException implements Exception {
  const InvalidCredentialsException();

  @override
  String toString() => 'InvalidCredentialsException';
}

// The server didn't answer, as opposed to answering "wrong password"
class ServerUnreachableException implements Exception {
  const ServerUnreachableException();

  @override
  String toString() => 'ServerUnreachableException';
}
