import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/contribution.dart';
import '../../../data/models/goal.dart';
import '../../celebration/celebration_screen.dart';
import '../providers/goals_provider.dart';
import '../widgets/progress_ring.dart';
import '../widgets/savings_chart.dart';
import 'add_money_sheet.dart';

class GoalDetailScreen extends ConsumerWidget {
  const GoalDetailScreen({super.key, required this.goalId});

  final String goalId;

  static Future<void> open(BuildContext context, String goalId) => Navigator.of(
    context,
  ).push(MaterialPageRoute(builder: (_) => GoalDetailScreen(goalId: goalId)));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goal = ref.watch(goalProvider(goalId));
    if (goal == null) {
      return const Scaffold(body: Center(child: Text('Goal not found')));
    }
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(goal.title),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_horiz_rounded),
            onSelected: (v) {
              if (v == 'delete') {
                ref.read(goalsProvider.notifier).delete(goal.id);
                Navigator.of(context).pop();
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'delete', child: Text('Delete goal')),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        children: [
          Center(
            child: Hero(
              tag: 'ring-${goal.id}',
              child: ProgressRing(
                progress: goal.progress,
                color: goal.color,
                size: 210,
                strokeWidth: 16,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(goal.emoji, style: const TextStyle(fontSize: 40)),
                    const SizedBox(height: 4),
                    Text(
                      Fmt.percent(goal.progress),
                      style: text.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'saved',
                      style: text.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Center(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: Fmt.money(goal.saved),
                    style: text.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  TextSpan(
                    text: ' / ${Fmt.money(goal.target)}',
                    style: text.titleMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          _StatsRow(goal: goal),
          const SizedBox(height: 22),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Savings trend',
                    style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 14),
                  SavingsChart(goal: goal),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'History',
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          for (final c in goal.sortedContributions)
            _ContributionTile(contribution: c, color: goal.color),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: goal.isCompleted
          ? null
          : Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: FilledButton.icon(
                onPressed: () => _addMoney(context, ref, goal),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add money'),
              ),
            ),
    );
  }

  Future<void> _addMoney(BuildContext context, WidgetRef ref, Goal goal) async {
    final amount = await AddMoneySheet.show(context, goal);
    if (amount == null) return;
    final result = ref.read(goalsProvider.notifier).deposit(goal.id, amount);
    if (result == null || !context.mounted) return;
    if (result.justCompleted) {
      await CelebrationScreen.show(context, result.goal);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${Fmt.money(amount)} added to ${goal.title}')),
      );
    }
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.goal});
  final Goal goal;

  @override
  Widget build(BuildContext context) {
    final days = goal.daysLeft();
    final weekly = goal.weeklyNeeded();
    return Row(
      children: [
        _StatTile(
          icon: Icons.flag_outlined,
          label: 'Remaining',
          value: Fmt.moneyCompact(goal.remaining),
        ),
        const SizedBox(width: 10),
        _StatTile(
          icon: Icons.event_outlined,
          label: 'Deadline',
          value: goal.deadline == null ? 'None' : Fmt.dayMonth(goal.deadline!),
          sub: days == null ? null : (days >= 0 ? '$days days' : 'passed'),
        ),
        const SizedBox(width: 10),
        _StatTile(
          icon: Icons.trending_up_rounded,
          label: 'Per week',
          value: weekly == null ? '—' : Fmt.moneyCompact(weekly),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
    this.sub,
  });
  final IconData icon;
  final String label;
  final String value;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: AppColors.textSecondary),
            const SizedBox(height: 10),
            Text(
              value,
              style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            Text(
              sub ?? label,
              style: text.labelSmall?.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContributionTile extends StatelessWidget {
  const _ContributionTile({required this.contribution, required this.color});
  final Contribution contribution;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final icon = switch (contribution.source) {
      ContributionSource.manual => Icons.add_card_rounded,
      ContributionSource.roundUp => Icons.savings_outlined,
      ContributionSource.autoSave => Icons.autorenew_rounded,
    };
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.14),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(
        contribution.label,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        Fmt.date(contribution.date),
        style: const TextStyle(color: AppColors.textSecondary),
      ),
      trailing: Text(
        '+${Fmt.money(contribution.amount)}',
        style: const TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
