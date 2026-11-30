import 'package:flutter_test/flutter_test.dart';
import 'package:manager/ui/auth/auth_view_model.dart';
import 'package:manager/ui/transactions/transactions_view_model.dart';

import 'support/stub_repositories.dart';

void main() {
  group('AuthViewModel session', () {
    test('restoreSession() signs in the user from last time', () async {
      final vm = AuthViewModel(
        StubAuthRepository(savedUser: StubAuthRepository.user),
      );

      await vm.restoreSession();

      expect(vm.isSignedIn, isTrue);
      expect(vm.user, StubAuthRepository.user);
    });

    test('restoreSession() with nothing saved stays logged out', () async {
      final vm = AuthViewModel(StubAuthRepository());

      await vm.restoreSession();

      expect(vm.isSignedIn, isFalse);
    });

    test('sessionExpired() logs out with a message', () async {
      final vm = AuthViewModel(StubAuthRepository());
      await vm.login('demo', 'correct');

      vm.sessionExpired();

      expect(vm.isSignedIn, isFalse);
      expect(vm.state, isA<AuthError>());
    });
  });

  group('TransactionsViewModel offline', () {
    test('data from the cache is marked as offline', () async {
      final vm = TransactionsViewModel(
        StubTransactionRepository(initial: [paycheck], fromCache: true),
      );

      await vm.load();

      expect(vm.isOffline, isTrue);
      expect(vm.transactions, [paycheck]);
    });

    test('clear() drops the data after logout', () async {
      final vm = TransactionsViewModel(
        StubTransactionRepository(initial: [paycheck]),
      );
      await vm.load();

      vm.clear();

      expect(vm.state, isA<TransactionsLoading>());
      expect(vm.transactions, isEmpty);
    });
  });
}
