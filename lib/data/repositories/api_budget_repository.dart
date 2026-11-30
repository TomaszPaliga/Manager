import 'dart:convert';

import '../../domain/models/budget.dart';
import '../services/api_exception.dart';
import '../services/local_store.dart';
import '../services/manager_api.dart';
import 'budget_repository.dart';
import 'fetch_result.dart';

// Same idea as ApiTransactionRepository, but read only
class ApiBudgetRepository implements BudgetRepository {
  ApiBudgetRepository({required this._api, required this._store});

  final ManagerApi _api;
  final LocalStore _store;

  @override
  Future<FetchResult<Budget>> fetchBudgets() async {
    try {
      final json = await _api.fetchBudgets();
      await _store.saveCachedBudgetsJson(jsonEncode(json));
      return (items: parseItems(json, Budget.fromJson), fromCache: false);
    } catch (e) {
      if (e is ApiException && e.isUnauthorized) {
        rethrow;
      }
      final cached = _store.cachedBudgetsJson;
      if (cached == null) {
        rethrow;
      }
      final decoded = jsonDecode(cached);
      final list = decoded is List
          ? decoded.whereType<JsonMap>().toList()
          : <JsonMap>[];
      return (items: parseItems(list, Budget.fromJson), fromCache: true);
    }
  }
}
