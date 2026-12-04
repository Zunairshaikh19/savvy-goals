import 'dart:ui' show Color;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../data/models/contribution.dart';
import '../../../data/models/goal.dart';
import '../../../data/repositories/savings_repository.dart';

final savingsRepositoryProvider = Provider<SavingsRepository>(
  (ref) => MockSavingsRepository(),
);

const _uuid = Uuid();

/// Result of a deposit, so the UI knows when to celebrate.
class DepositResult {
  const DepositResult({required this.goal, required this.justCompleted});
  final Goal goal;
  final bool justCompleted;
}

class GoalsNotifier extends Notifier<List<Goal>> {
  @override
  List<Goal> build() => ref.read(savingsRepositoryProvider).loadGoals();

  Goal? byId(String id) {
    for (final g in state) {
      if (g.id == id) return g;
    }
    return null;
  }

  void addGoal(Goal goal) => state = [goal, ...state];

  Goal createGoal({
    required String title,
    required String emoji,
    required double target,
    required int colorValue,
    DateTime? deadline,
    double initialDeposit = 0,
  }) {
    final now = DateTime.now();
    final goal = Goal(
      id: _uuid.v4(),
      title: title,
      emoji: emoji,
      target: target,
      color: _color(colorValue),
      createdAt: now,
      deadline: deadline,
      contributions: [
        if (initialDeposit > 0)
          Contribution(
            id: _uuid.v4(),
            amount: initialDeposit,
            date: now,
            source: ContributionSource.manual,
            note: 'First deposit',
          ),
      ],
    );
    addGoal(goal);
    return goal;
  }

  /// Adds money to a goal. Returns null when the goal no longer exists.
  DepositResult? deposit(
    String goalId,
    double amount, {
    ContributionSource source = ContributionSource.manual,
    String? note,
  }) {
    final goal = byId(goalId);
    if (goal == null || amount <= 0) return null;
    final wasComplete = goal.isCompleted;
    final updated = goal.copyWith(
      contributions: [
        ...goal.contributions,
        Contribution(
          id: _uuid.v4(),
          amount: amount,
          date: DateTime.now(),
          source: source,
          note: note,
        ),
      ],
    );
    state = [for (final g in state) g.id == goalId ? updated : g];
    return DepositResult(
      goal: updated,
      justCompleted: !wasComplete && updated.isCompleted,
    );
  }

  void delete(String goalId) =>
      state = state.where((g) => g.id != goalId).toList();
}

Color _color(int value) => Color(value);

final goalsProvider = NotifierProvider<GoalsNotifier, List<Goal>>(
  GoalsNotifier.new,
);

final goalProvider = Provider.family<Goal?, String>((ref, id) {
  final goals = ref.watch(goalsProvider);
  for (final g in goals) {
    if (g.id == id) return g;
  }
  return null;
});

class SavingsSummary {
  const SavingsSummary({
    required this.totalSaved,
    required this.totalTarget,
    required this.activeGoals,
    required this.completedGoals,
    required this.savedThisMonth,
  });

  final double totalSaved;
  final double totalTarget;
  final int activeGoals;
  final int completedGoals;
  final double savedThisMonth;

  double get progress =>
      totalTarget == 0 ? 0 : (totalSaved / totalTarget).clamp(0, 1);
}

final summaryProvider = Provider<SavingsSummary>((ref) {
  final goals = ref.watch(goalsProvider);
  final now = DateTime.now();
  final monthStart = DateTime(now.year, now.month);
  var thisMonth = 0.0;
  for (final g in goals) {
    for (final c in g.contributions) {
      if (!c.date.isBefore(monthStart)) thisMonth += c.amount;
    }
  }
  return SavingsSummary(
    totalSaved: goals.fold(0, (s, g) => s + g.saved),
    totalTarget: goals.fold(0, (s, g) => s + g.target),
    activeGoals: goals.where((g) => !g.isCompleted).length,
    completedGoals: goals.where((g) => g.isCompleted).length,
    savedThisMonth: thisMonth,
  );
});
