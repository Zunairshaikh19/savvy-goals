import '../mock/mock_data.dart';
import '../models/card_transaction.dart';
import '../models/goal.dart';

/// Data source contract. The app ships with an in-memory implementation;
/// swap in a REST, Firebase or SQLite one without touching the UI.
abstract interface class SavingsRepository {
  List<Goal> loadGoals();
  List<CardTransaction> loadTransactions();
}

class MockSavingsRepository implements SavingsRepository {
  MockSavingsRepository({DateTime? now}) : _now = now ?? DateTime.now();

  final DateTime _now;

  @override
  List<Goal> loadGoals() => MockData.goals(_now);

  @override
  List<CardTransaction> loadTransactions() => MockData.transactions(_now);
}
