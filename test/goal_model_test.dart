import 'dart:ui' show Color;

import 'package:flutter_test/flutter_test.dart';
import 'package:savvy_goals/data/models/card_transaction.dart';
import 'package:savvy_goals/data/models/contribution.dart';
import 'package:savvy_goals/data/models/goal.dart';

void main() {
  final now = DateTime(2026, 1, 1);

  Goal goal({
    double target = 1000,
    List<double> deposits = const [],
    DateTime? deadline,
  }) => Goal(
    id: 'g',
    title: 'Test',
    emoji: '🎯',
    target: target,
    color: const Color(0xFF000000),
    createdAt: now,
    deadline: deadline,
    contributions: [
      for (final (i, d) in deposits.indexed)
        Contribution(
          id: '$i',
          amount: d,
          date: now,
          source: ContributionSource.manual,
        ),
    ],
  );

  group('Goal', () {
    test('sums contributions and clamps progress', () {
      final g = goal(deposits: [200, 300]);
      expect(g.saved, 500);
      expect(g.remaining, 500);
      expect(g.progress, 0.5);
      expect(g.isCompleted, isFalse);

      final over = goal(deposits: [1500]);
      expect(over.progress, 1);
      expect(over.remaining, 0);
      expect(over.isCompleted, isTrue);
    });

    test('weekly amount needed spreads the remainder over weeks left', () {
      final g = goal(
        deposits: [400],
        deadline: now.add(const Duration(days: 42)),
      );
      expect(g.daysLeft(now), 42);
      expect(g.weeklyNeeded(now), closeTo(100, 0.001));
    });

    test('no deadline means no weekly target', () {
      expect(goal().weeklyNeeded(now), isNull);
    });
  });

  group('CardTransaction.roundUp', () {
    CardTransaction tx(double amount) => CardTransaction(
      id: 't',
      merchant: 'm',
      category: 'c',
      amount: amount,
      date: now,
    );

    test('rounds up to the next dollar', () {
      expect(tx(4.35).roundUp, closeTo(0.65, 1e-9));
      expect(tx(10.99).roundUp, closeTo(0.01, 1e-9));
    });

    test('whole-dollar purchases round up a full dollar', () {
      expect(tx(12.00).roundUp, 1.0);
    });
  });
}
