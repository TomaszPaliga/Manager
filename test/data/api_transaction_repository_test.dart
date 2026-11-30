import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:manager/data/repositories/api_transaction_repository.dart';
import 'package:manager/data/services/api_exception.dart';
import 'package:manager/data/services/local_store.dart';
import 'package:manager/data/services/manager_api.dart';
import 'package:manager/data/services/token_store.dart';
import 'package:manager/domain/models/transaction.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/stub_repositories.dart';

final _serverData = [
  sampleTransaction().toJson(),
  paycheck.toJson(),
];

// online: answers with _serverData, offline: the request fails like it does
// without a network
MockClient _server({required bool online, int status = 200}) {
  return MockClient((request) async {
    if (!online) {
      throw http.ClientException('No network');
    }
    if (request.method == 'POST') {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      return http.Response(jsonEncode({...body, 'id': 'tx-new'}), 201);
    }
    return http.Response(jsonEncode(_serverData), status);
  });
}

ApiTransactionRepository _repository(MockClient client, LocalStore store) {
  final api = ManagerApi(
    client,
    baseUrl: 'http://test',
    tokenStore: MemoryTokenStore('token'),
  );
  return ApiTransactionRepository(api: api, store: store);
}

void main() {
  // shared_preferences is a plugin, this sets up the test version of it
  TestWidgetsFlutterBinding.ensureInitialized();

  late LocalStore store;

  setUp(() async {
    // Empty storage for every test
    SharedPreferences.setMockInitialValues({});
    store = LocalStore(await SharedPreferences.getInstance());
  });

  test('online: returns server data and saves a copy', () async {
    final result = await _repository(_server(online: true), store)
        .fetchTransactions();

    expect(result.fromCache, isFalse);
    expect(result.items, [sampleTransaction(), paycheck]);
    expect(store.cachedTransactionsJson, isNotNull);
  });

  test('offline after one successful load: returns the cache', () async {
    await _repository(_server(online: true), store).fetchTransactions();

    final result = await _repository(_server(online: false), store)
        .fetchTransactions();

    expect(result.fromCache, isTrue);
    expect(result.items, hasLength(2));
  });

  test('offline and never loaded: the error goes through', () async {
    await expectLater(
      _repository(_server(online: false), store).fetchTransactions(),
      throwsA(isA<http.ClientException>()),
    );
  });

  test('401 is not hidden behind the cache', () async {
    await _repository(_server(online: true), store).fetchTransactions();

    await expectLater(
      _repository(_server(online: true, status: 401), store)
          .fetchTransactions(),
      throwsA(isA<ApiException>()),
    );
  });

  test('a broken item is skipped, the rest still loads', () async {
    final client = MockClient((request) async {
      return http.Response(
        jsonEncode([
          paycheck.toJson(),
          {'id': 'bad', 'title': 'No amount'},
        ]),
        200,
      );
    });

    final result = await _repository(client, store).fetchTransactions();

    expect(result.items, [paycheck]);
  });

  test('a new transaction is added to the saved copy too', () async {
    final repository = _repository(_server(online: true), store);
    await repository.fetchTransactions();

    await repository.addTransaction(
      sampleTransaction(id: '', title: 'Lunch', amount: 12),
    );
    final offline = await _repository(_server(online: false), store)
        .fetchTransactions();

    expect(offline.items.map((t) => t.title), contains('Lunch'));
    expect(
      offline.items.firstWhere((t) => t.id == 'tx-new').type,
      TransactionType.expense,
    );
  });
}
