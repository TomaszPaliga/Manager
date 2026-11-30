import '../../domain/models/budget.dart';
import 'fetch_result.dart';

// Read only for now, budgets are not editable in the app yet
abstract interface class BudgetRepository {
  Future<FetchResult<Budget>> fetchBudgets();
}
