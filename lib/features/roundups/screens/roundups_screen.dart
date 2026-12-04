import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/card_transaction.dart';
import '../../celebration/celebration_screen.dart';
import '../../goals/providers/goals_provider.dart';
import '../providers/roundups_provider.dart';

class RoundUpsScreen extends ConsumerWidget {
  const RoundUpsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(roundUpProvider);
    final notifier = ref.read(roundUpProvider.notifier);
    final goals = ref
        .watch(goalsProvider)
        .where((g) => !g.isCompleted)
        .toList();
    final settings = state.settings;
    final text = Theme.of(context).textTheme;
    final target = goals
        .where((g) => g.id == settings.targetGoalId)
        .firstOrNull;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.paddingOf(context).top + 16,
        20,
        120,
      ),
      children: [
        Text(
          'Round-ups',
          style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          'Every card purchase rounds up to the next dollar. The change goes to a goal.',
          style: text.bodyMedium?.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 20),
        _PendingCard(
          amount: state.pendingTotal,
          enabled: settings.enabled,
          goalLabel: target == null
              ? 'Pick a goal'
              : '${target.emoji} ${target.title}',
          onSweep: state.pending.isEmpty || !settings.enabled || target == null
              ? null
              : () async {
                  final amount = state.pendingTotal;
                  final result = notifier.sweep();
                  if (result == null || !context.mounted) return;
                  if (result.justCompleted) {
                    await CelebrationScreen.show(context, result.goal);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '${Fmt.money(amount)} swept into ${result.goal.title}',
                        ),
                      ),
                    );
                  }
                },
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                value: settings.enabled,
                onChanged: notifier.toggle,
                title: const Text(
                  'Round up purchases',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text(
                  'Uses your linked debit card',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
              const Divider(height: 1, color: AppColors.border),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Boost multiplier',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<int>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(value: 1, label: Text('1×')),
                          ButtonSegment(value: 2, label: Text('2×')),
                          ButtonSegment(value: 3, label: Text('3×')),
                          ButtonSegment(value: 5, label: Text('5×')),
                        ],
                        selected: {settings.multiplier},
                        onSelectionChanged: settings.enabled
                            ? (s) => notifier.setMultiplier(s.first)
                            : null,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Send change to',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final g in goals)
                          ChoiceChip(
                            avatar: Text(g.emoji),
                            label: Text(g.title),
                            selected: g.id == settings.targetGoalId,
                            selectedColor: g.color.withValues(alpha: 0.25),
                            onSelected: settings.enabled
                                ? (_) => notifier.setTargetGoal(g.id)
                                : null,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Recent purchases',
          style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        for (final t in state.transactions)
          _TransactionTile(transaction: t, multiplier: settings.multiplier),
      ],
    );
  }
}

class _PendingCard extends StatelessWidget {
  const _PendingCard({
    required this.amount,
    required this.enabled,
    required this.goalLabel,
    required this.onSweep,
  });
  final double amount;
  final bool enabled;
  final String goalLabel;
  final VoidCallback? onSweep;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF6B4A12), Color(0xFF3A2A5C)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.savings_rounded, color: AppColors.accent),
              const SizedBox(width: 8),
              Text(
                enabled ? 'Ready to sweep' : 'Round-ups paused',
                style: text.bodyMedium?.copyWith(color: Colors.white70),
              ),
            ],
          ),
          const SizedBox(height: 8),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, anim) =>
                ScaleTransition(scale: anim, child: child),
            child: Text(
              Fmt.money(amount),
              key: ValueKey(amount),
              style: text.displaySmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                letterSpacing: -1,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Going to $goalLabel',
            style: text.bodySmall?.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: AppColors.background,
            ),
            onPressed: onSweep,
            icon: const Icon(Icons.bolt_rounded),
            label: const Text('Sweep to goal'),
          ),
        ],
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({required this.transaction, required this.multiplier});
  final CardTransaction transaction;
  final int multiplier;

  static const _icons = <String, IconData>{
    'Coffee': Icons.local_cafe_outlined,
    'Transport': Icons.directions_car_outlined,
    'Groceries': Icons.shopping_basket_outlined,
    'Subscriptions': Icons.music_note_outlined,
    'Food': Icons.lunch_dining_outlined,
    'Shopping': Icons.shopping_bag_outlined,
    'Fuel': Icons.local_gas_station_outlined,
    'Entertainment': Icons.movie_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final t = transaction;
    return Opacity(
      opacity: t.swept ? 0.5 : 1,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: CircleAvatar(
          backgroundColor: AppColors.surfaceHigh,
          child: Icon(
            _icons[t.category] ?? Icons.receipt_long_outlined,
            color: AppColors.textPrimary,
            size: 20,
          ),
        ),
        title: Text(
          t.merchant,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${Fmt.money(t.amount)} · ${Fmt.dayMonth(t.date)}',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '+${Fmt.money(t.roundUp * multiplier)}',
              style: const TextStyle(
                color: AppColors.accent,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              t.swept ? 'Swept' : 'Pending',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
