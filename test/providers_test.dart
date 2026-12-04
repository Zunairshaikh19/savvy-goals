import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savvy_goals/features/goals/providers/goals_provider.dart';
import 'package:savvy_goals/features/roundups/providers/roundups_provider.dart';

void main() {
  late ProviderContainer container;

  setUp(() => container = ProviderContainer());
  tearDown(() => container.dispose());

  test('deposit reports when a goal is just completed', () {
    final notifier = container.read(goalsProvider.notifier);
    final goal = notifier.byId('g-laptop')!;

    final partial = notifier.deposit(goal.id, 1);
    expect(partial!.justCompleted, isFalse);

    final finish = notifier.deposit(goal.id, partial.goal.remaining);
    expect(finish!.justCompleted, isTrue);
    expect(container.read(goalProvider(goal.id))!.isCompleted, isTrue);

    // Depositing more into a finished goal is not a second celebration.
    expect(notifier.deposit(goal.id, 10)!.justCompleted, isFalse);
  });

  test('sweeping round-ups moves spare change into the target goal', () {
    final before = container.read(goalProvider('g-japan'))!.saved;
    final roundUps = container.read(roundUpProvider.notifier);
    roundUps.setMultiplier(2);
    final pending = container.read(roundUpProvider).pendingTotal;
    expect(pending, greaterThan(0));

    roundUps.sweep();

    expect(
      container.read(goalProvider('g-japan'))!.saved,
      closeTo(before + pending, 0.01),
    );
    expect(container.read(roundUpProvider).pending, isEmpty);
    expect(roundUps.sweep(), isNull);
  });

  test('createGoal adds a goal with its first deposit', () {
    final count = container.read(goalsProvider).length;
    final g = container
        .read(goalsProvider.notifier)
        .createGoal(
          title: 'Bike',
          emoji: '🚲',
          target: 600,
          colorValue: 0xFF7CF29C,
          initialDeposit: 60,
        );
    expect(container.read(goalsProvider).length, count + 1);
    expect(g.progress, closeTo(0.1, 1e-9));
  });
}
