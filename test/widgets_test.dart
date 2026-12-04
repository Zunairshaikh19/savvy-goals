import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:savvy_goals/data/models/contribution.dart';
import 'package:savvy_goals/data/models/goal.dart';
import 'package:savvy_goals/features/goals/widgets/goal_card.dart';
import 'package:savvy_goals/features/goals/widgets/progress_ring.dart';

void main() {
  final goal = Goal(
    id: 'g',
    title: 'Japan trip',
    emoji: '🗾',
    target: 1000,
    color: const Color(0xFF8B8CFF),
    createdAt: DateTime(2026),
    contributions: [
      Contribution(
        id: 'c',
        amount: 250,
        date: DateTime(2026),
        source: ContributionSource.manual,
      ),
    ],
  );

  testWidgets('GoalCard shows title, amount and percent', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GoalCard(goal: goal, onTap: () => tapped = true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Japan trip'), findsOneWidget);
    expect(find.text('25%'), findsOneWidget);
    expect(find.byType(ProgressRing), findsOneWidget);

    await tester.tap(find.byType(GoalCard));
    expect(tapped, isTrue);
  });
}
