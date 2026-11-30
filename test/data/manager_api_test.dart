import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:manager/data/services/api_exception.dart';
import 'package:manager/data/services/manager_api.dart';
import 'package:manager/data/services/token_store.dart';

// MockClient answers instead of a server, so no network is needed
ManagerApi apiWith(
  MockClientHandler handler, {
  TokenStore? tokens,
}) {
  return ManagerApi(
    MockClient(handler),
    baseUrl: 'http://test',
    tokenStore: tokens ?? MemoryTokenStore('abc'),
  );
}

void main() {
  test('fetchTransactions sends the token and returns the list', () async {
    http.Request? sent;
    final api = apiWith((request) async {
      sent = request;
      return http.Response(jsonEncode([{'id': 'tx-1'}]), 200);
    });

    final list = await api.fetchTransactions();

    expect(sent!.url.toString(), 'http://test/transactions');
    expect(sent!.headers['Authorization'], 'Bearer abc');
    expect(list, [
      {'id': 'tx-1'},
    ]);
  });

  test('login sends no token', () async {
    http.Request? sent;
    final api = apiWith((request) async {
      sent = request;
      return http.Response(jsonEncode({'token': 't'}), 200);
    });

    await api.login('demo', 'pass');

    expect(sent!.headers.containsKey('Authorization'), isFalse);
    expect(jsonDecode(sent!.body), {'username': 'demo', 'password': 'pass'});
  });

  test('an error status becomes an ApiException', () async {
    final api = apiWith((request) async => http.Response('oops', 500));

    await expectLater(
      api.fetchBudgets(),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 500)),
    );
  });

  test('401 clears the token and tells the app', () async {
    final tokens = MemoryTokenStore('old');
    final api = apiWith(
      (request) async => http.Response('', 401),
      tokens: tokens,
    );
    var told = false;
    api.onUnauthorized = () => told = true;

    await expectLater(api.fetchTransactions(), throwsA(isA<ApiException>()));

    expect(told, isTrue);
    expect(await tokens.read(), isNull);
  });
}
