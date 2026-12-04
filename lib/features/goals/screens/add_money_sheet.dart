import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/goal.dart';

/// Bottom sheet with quick amounts and a custom field. Pops with the amount.
class AddMoneySheet extends StatefulWidget {
  const AddMoneySheet({super.key, required this.goal});

  final Goal goal;

  static Future<double?> show(BuildContext context, Goal goal) =>
      showModalBottomSheet<double>(
        context: context,
        isScrollControlled: true,
        builder: (_) => AddMoneySheet(goal: goal),
      );

  @override
  State<AddMoneySheet> createState() => _AddMoneySheetState();
}

class _AddMoneySheetState extends State<AddMoneySheet> {
  final _controller = TextEditingController();
  double? _selected;

  List<double> get _quick {
    final remaining = widget.goal.remaining;
    final options = <double>{
      25,
      50,
      100,
      250,
    }.where((v) => v < remaining).toList();
    return [...options, double.parse(remaining.toStringAsFixed(2))];
  }

  double? get _amount => _selected ?? double.tryParse(_controller.text);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final amount = _amount;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Add to ${widget.goal.title} ${widget.goal.emoji}',
            style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            '${Fmt.money(widget.goal.remaining)} left to reach your goal',
            style: text.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final v in _quick)
                ChoiceChip(
                  label: Text(
                    v == _quick.last
                        ? 'Finish it · ${Fmt.money(v)}'
                        : Fmt.money(v),
                  ),
                  selected: _selected == v,
                  selectedColor: widget.goal.color.withValues(alpha: 0.25),
                  onSelected: (_) => setState(() {
                    _selected = v;
                    _controller.clear();
                  }),
                ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
            ],
            decoration: const InputDecoration(
              prefixText: r'$ ',
              hintText: 'Custom amount',
            ),
            onChanged: (_) => setState(() => _selected = null),
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: amount == null || amount <= 0
                ? null
                : () => Navigator.pop(context, amount),
            child: Text(
              amount == null || amount <= 0
                  ? 'Add money'
                  : 'Add ${Fmt.money(amount)}',
            ),
          ),
        ],
      ),
    );
  }
}
