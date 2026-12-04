import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../providers/goals_provider.dart';
import '../widgets/progress_ring.dart';

class AddGoalScreen extends ConsumerStatefulWidget {
  const AddGoalScreen({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(context).push(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => const AddGoalScreen(),
    ),
  );

  @override
  ConsumerState<AddGoalScreen> createState() => _AddGoalScreenState();
}

class _AddGoalScreenState extends ConsumerState<AddGoalScreen> {
  static const _emojis = [
    '✈️',
    '🏠',
    '🚗',
    '💍',
    '🎓',
    '💻',
    '🎸',
    '🐶',
    '🏖️',
    '📱',
    '🛟',
    '🎁',
  ];

  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _target = TextEditingController();
  final _initial = TextEditingController();
  String _emoji = _emojis.first;
  Color _color = AppColors.goalPalette[1];
  DateTime? _deadline;

  @override
  void dispose() {
    _title.dispose();
    _target.dispose();
    _initial.dispose();
    super.dispose();
  }

  double get _targetValue => double.tryParse(_target.text) ?? 0;
  double get _initialValue => double.tryParse(_initial.text) ?? 0;

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadline ?? now.add(const Duration(days: 90)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365 * 10)),
    );
    if (picked != null) setState(() => _deadline = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    ref
        .read(goalsProvider.notifier)
        .createGoal(
          title: _title.text.trim(),
          emoji: _emoji,
          target: _targetValue,
          colorValue: _color.toARGB32(),
          deadline: _deadline,
          initialDeposit: _initialValue,
        );
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('“${_title.text.trim()}” created. Let’s go!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final preview = _targetValue <= 0
        ? 0.0
        : (_initialValue / _targetValue).clamp(0.0, 1.0);
    final money = [
      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('New goal')),
      body: Form(
        key: _formKey,
        onChanged: () => setState(() {}),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Center(
              child: ProgressRing(
                progress: preview,
                color: _color,
                size: 120,
                strokeWidth: 10,
                duration: const Duration(milliseconds: 400),
                child: Text(_emoji, style: const TextStyle(fontSize: 42)),
              ),
            ),
            const SizedBox(height: 24),
            _Label('What are you saving for?'),
            TextFormField(
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'e.g. Summer in Lisbon',
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Give your goal a name'
                  : null,
            ),
            const SizedBox(height: 18),
            _Label('Pick an icon'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final e in _emojis)
                  _Selectable(
                    selected: e == _emoji,
                    color: _color,
                    onTap: () => setState(() => _emoji = e),
                    child: Text(e, style: const TextStyle(fontSize: 22)),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            _Label('Colour'),
            Row(
              children: [
                for (final c in AppColors.goalPalette)
                  Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: GestureDetector(
                      onTap: () => setState(() => _color = c),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: c,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: c == _color
                                ? Colors.white
                                : Colors.transparent,
                            width: 3,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Label('Target'),
                      TextFormField(
                        controller: _target,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: money,
                        decoration: const InputDecoration(
                          prefixText: r'$ ',
                          hintText: '2,000',
                        ),
                        validator: (_) =>
                            _targetValue <= 0 ? 'Enter a target' : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Label('Start with'),
                      TextFormField(
                        controller: _initial,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: money,
                        decoration: const InputDecoration(
                          prefixText: r'$ ',
                          hintText: '0',
                        ),
                        validator: (_) =>
                            _targetValue > 0 && _initialValue >= _targetValue
                            ? 'Less than target'
                            : null,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _Label('Deadline (optional)'),
            InkWell(
              onTap: _pickDeadline,
              borderRadius: BorderRadius.circular(16),
              child: InputDecorator(
                decoration: const InputDecoration(
                  suffixIcon: Icon(Icons.event_outlined),
                ),
                child: Text(
                  _deadline == null ? 'No deadline' : Fmt.date(_deadline!),
                  style: text.bodyLarge?.copyWith(
                    color: _deadline == null ? AppColors.textSecondary : null,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),
            FilledButton(onPressed: _save, child: const Text('Create goal')),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: AppColors.textSecondary,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

class _Selectable extends StatelessWidget {
  const _Selectable({
    required this.selected,
    required this.color,
    required this.onTap,
    required this.child,
  });
  final bool selected;
  final Color color;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: 48,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? color.withValues(alpha: 0.18) : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: selected ? color : AppColors.border,
          width: 1.5,
        ),
      ),
      child: child,
    ),
  );
}
