import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:manager/data/repositories/api_auth_repository.dart';
import 'package:manager/data/services/local_store.dart';
import 'package:manager/data/services/manager_api.dart';
import 'package:manager/data/services/token_store.dart';
import 'package:manager/domain/exceptions.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _user = {'id': 'u1', 'username': 'demo', 'displayName': 'Demo User'};

// Accepts demo / secret, like server/serve.dart would
MockClient _server() {
  return MockClient((request) async {
    if (request.url.path == '/login') {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      if (body['username'] == 'demo' && body['password'] == 'secret') {
        return http.Response(jsonEncode({'token': 't-1', 'user': _user}), 200);
      }
      return http.Response('', 401);
    }
    if (request.url.path == '/logout') {
      return http.Response('', 204);
    }
    return http.Response('', 404);
  });
}

void main() {
  // shared_preferences is a plugin, this sets up the test version of it
  TestWidgetsFlutterBinding.ensureInitialized();

  late LocalStore store;
  late MemoryTokenStore tokens;
  late ApiAuthRepository repository;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = LocalStore(await SharedPreferences.getInstance());
    tokens = MemoryTokenStore();
    final api = ManagerApi(
      _server(),
      baseUrl: 'http://test',
      tokenStore: tokens,
    );
    repository = ApiAuthRepository(api: api, tokens: tokens, store: store);
  });

  test('login keeps the token, so the next start skips the login', () async {
    final user = await repository.login('demo', 'secret');

    expect(user.displayName, 'Demo User');
    expect(await tokens.read(), 't-1');
    expect(await repository.restoreUser(), user);
  });

  test('a wrong password is InvalidCredentialsException', () async {
    await expectLater(
      repository.login('demo', 'nope'),
      throwsA(isA<InvalidCredentialsException>()),
    );
    expect(await tokens.read(), isNull);
  });

  test('no answer from the server is ServerUnreachableException', () async {
    final offline = ApiAuthRepository(
      api: ManagerApi(
        MockClient((request) async => throw http.ClientException('down')),
        baseUrl: 'http://test',
        tokenStore: tokens,
      ),
      tokens: tokens,
      store: store,
    );

    await expectLater(
      offline.login('demo', 'secret'),
      throwsA(isA<ServerUnreachableException>()),
    );
  });

  test('logout forgets the token and the cached data', () async {
    await repository.login('demo', 'secret');
    await store.saveCachedTransactionsJson('[]');

    await repository.logout();

    expect(await tokens.read(), isNull);
    expect(store.cachedTransactionsJson, isNull);
    expect(await repository.restoreUser(), isNull);
  });
}
