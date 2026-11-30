import 'package:flutter_test/flutter_test.dart';
import 'package:manager/router.dart';

void main() {
  test('signed out: every page goes to login and remembers where', () {
    expect(
      authRedirect(false, Uri.parse('/transactions/tx-3')),
      '/login?from=%2Ftransactions%2Ftx-3',
    );
    expect(authRedirect(false, Uri.parse('/dashboard')), '/login');
    expect(authRedirect(false, Uri.parse('/login')), isNull);
  });

  test('signed in: login sends you back to where you were going', () {
    final atLogin = Uri.parse('/login?from=%2Ftransactions%2Ftx-3');

    expect(authRedirect(true, atLogin), '/transactions/tx-3');
    expect(authRedirect(true, Uri.parse('/login')), '/dashboard');
    expect(authRedirect(true, Uri.parse('/budgets')), isNull);
  });

  test('from must be one of our paths', () {
    final sneaky = Uri.parse('/login?from=https%3A%2F%2Fevil.example');

    expect(authRedirect(true, sneaky), '/dashboard');
  });
}
