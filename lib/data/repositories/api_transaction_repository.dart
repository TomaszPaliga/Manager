import 'dart:convert';

import '../../domain/models/transaction.dart';
import '../services/api_exception.dart';
import '../services/local_store.dart';
import '../services/manager_api.dart';
import 'fetch_result.dart';
import 'transaction_repository.dart';

// Server data with a local copy of the last good response.
// Offline: reading falls back to the copy, saving fails with an error.
class ApiTransactionRepository implements TransactionRepository {
  ApiTransactionRepository({required this._api, required this._store});

  final ManagerApi _api;
  final LocalStore _store;

  @override
  Future<FetchResult<Transaction>> fetchTransactions() async {
    try {
      final json = await _api.fetchTransactions();
      await _store.saveCachedTransactionsJson(jsonEncode(json));
      return (items: parseItems(json, Transaction.fromJson), fromCache: false);
    } catch (e) {
      // Logged out on the server, old data would be misleading here
      if (e is ApiException && e.isUnauthorized) {
        rethrow;
      }
      // No network, a timeout, or a response we couldn't read
      final cached = _cachedItems();
      if (cached == null) {
        // Offline and never loaded before, nothing to show
        rethrow;
      }
      return (items: cached, fromCache: true);
    }
  }

  @override
  Future<Transaction> addTransaction(Transaction transaction) async {
    final json = await _api.createTransaction(transaction.toJson());
    final saved = Transaction.fromJson(json);
    await _updateCache((list) => [...list, saved.toJson()]);
    return saved;
  }

  @override
  Future<Transaction> updateTransaction(Transaction transaction) async {
    final json = await _api.updateTransaction(
      transaction.id,
      transaction.toJson(),
    );
    final saved = Transaction.fromJson(json);
    await _updateCache((list) {
      return [
        for (final item in list)
          if (item['id'] == saved.id) saved.toJson() else item,
      ];
    });
    return saved;
  }

  @override
  Future<void> deleteTransaction(String id) async {
    await _api.deleteTransaction(id);
    await _updateCache((list) => list.where((t) => t['id'] != id).toList());
  }

  List<Transaction>? _cachedItems() {
    final cached = _store.cachedTransactionsJson;
    if (cached == null) {
      return null;
    }
    return parseItems(_decode(cached), Transaction.fromJson);
  }

  // Keeps the saved copy in line with what we just changed on the server,
  // so an offline restart doesn't show a stale list
  Future<void> _updateCache(
    List<JsonMap> Function(List<JsonMap> list) change,
  ) async {
    final cached = _store.cachedTransactionsJson;
    if (cached == null) {
      return;
    }
    await _store.saveCachedTransactionsJson(
      jsonEncode(change(_decode(cached))),
    );
  }

  List<JsonMap> _decode(String json) {
    final decoded = jsonDecode(json);
    return decoded is List ? decoded.whereType<JsonMap>().toList() : [];
  }
}
