import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/card_transaction.dart';
import '../../../data/models/contribution.dart';
import '../../goals/providers/goals_provider.dart';

class RoundUpSettings {
  const RoundUpSettings({
    this.enabled = true,
    this.multiplier = 1,
    this.targetGoalId = 'g-japan',
  });

  final bool enabled;
  final int multiplier;
  final String? targetGoalId;

  RoundUpSettings copyWith({
    bool? enabled,
    int? multiplier,
    String? targetGoalId,
  }) => RoundUpSettings(
    enabled: enabled ?? this.enabled,
    multiplier: multiplier ?? this.multiplier,
    targetGoalId: targetGoalId ?? this.targetGoalId,
  );
}

class RoundUpState {
  const RoundUpState({required this.settings, required this.transactions});

  final RoundUpSettings settings;
  final List<CardTransaction> transactions;

  List<CardTransaction> get pending =>
      transactions.where((t) => !t.swept).toList();

  /// Spare change waiting to be swept, with the multiplier applied.
  double get pendingTotal =>
      pending.fold(0.0, (s, t) => s + t.roundUp) * settings.multiplier;

  RoundUpState copyWith({
    RoundUpSettings? settings,
    List<CardTransaction>? transactions,
  }) => RoundUpState(
    settings: settings ?? this.settings,
    transactions: transactions ?? this.transactions,
  );
}

class RoundUpNotifier extends Notifier<RoundUpState> {
  @override
  RoundUpState build() => RoundUpState(
    settings: const RoundUpSettings(),
    transactions: ref.read(savingsRepositoryProvider).loadTransactions(),
  );

  void toggle(bool enabled) => state = state.copyWith(
    settings: state.settings.copyWith(enabled: enabled),
  );

  void setMultiplier(int m) =>
      state = state.copyWith(settings: state.settings.copyWith(multiplier: m));

  void setTargetGoal(String id) => state = state.copyWith(
    settings: state.settings.copyWith(targetGoalId: id),
  );

  /// Moves all pending spare change into the target goal.
  DepositResult? sweep() {
    final goalId = state.settings.targetGoalId;
    final amount = double.parse(state.pendingTotal.toStringAsFixed(2));
    if (!state.settings.enabled || goalId == null || amount <= 0) return null;
    final result = ref
        .read(goalsProvider.notifier)
        .deposit(goalId, amount, source: ContributionSource.roundUp);
    if (result != null) {
      state = state.copyWith(
        transactions: [
          for (final t in state.transactions) t.swept ? t : t.markSwept(),
        ],
      );
    }
    return result;
  }
}

final roundUpProvider = NotifierProvider<RoundUpNotifier, RoundUpState>(
  RoundUpNotifier.new,
);
