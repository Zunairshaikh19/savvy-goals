import 'dart:math' as math;

import 'package:confetti/confetti.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/contribution.dart';
import '../../data/models/goal.dart';
import '../goals/widgets/progress_ring.dart';

/// Full-screen confetti moment shown when a goal hits 100%.
class CelebrationScreen extends StatefulWidget {
  const CelebrationScreen({
    super.key,
    required this.goal,
    this.autoPlay = true,
  });

  final Goal goal;
  final bool autoPlay;

  static Future<void> show(BuildContext context, Goal goal) =>
      Navigator.of(context).push(
        PageRouteBuilder(
          opaque: false,
          transitionDuration: const Duration(milliseconds: 450),
          pageBuilder: (_, _, _) => CelebrationScreen(goal: goal),
          transitionsBuilder: (_, anim, _, child) =>
              FadeTransition(opacity: anim, child: child),
        ),
      );

  @override
  State<CelebrationScreen> createState() => _CelebrationScreenState();
}

class _CelebrationScreenState extends State<CelebrationScreen>
    with SingleTickerProviderStateMixin {
  late final _confetti = ConfettiController(
    duration: const Duration(seconds: 3),
  );
  late final _pop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    if (widget.autoPlay) {
      _confetti.play();
      _pop.forward();
      HapticFeedback.heavyImpact();
    } else {
      _pop.value = 1;
    }
  }

  @override
  void dispose() {
    _confetti.dispose();
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final goal = widget.goal;
    final text = Theme.of(context).textTheme;
    final days = DateTime.now().difference(goal.createdAt).inDays;
    final scale = CurvedAnimation(parent: _pop, curve: Curves.elasticOut);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Spacer(),
                  ScaleTransition(
                    scale: scale,
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: goal.color.withValues(alpha: 0.35),
                            blurRadius: 80,
                            spreadRadius: 10,
                          ),
                        ],
                      ),
                      child: ProgressRing(
                        progress: 1,
                        color: goal.color,
                        size: 200,
                        strokeWidth: 16,
                        child: Text(
                          goal.emoji,
                          style: const TextStyle(fontSize: 72),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 36),
                  Text(
                    'Goal reached!',
                    style: text.headlineLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'You saved ${Fmt.money(goal.saved)} for ${goal.title}'
                    '${days > 0 ? ' in $days days' : ''}. That is real discipline.',
                    textAlign: TextAlign.center,
                    style: text.bodyLarge?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _Badge(
                        icon: Icons.receipt_long_rounded,
                        label: '${goal.contributions.length} deposits',
                      ),
                      const SizedBox(width: 10),
                      _Badge(
                        icon: Icons.savings_rounded,
                        label:
                            '${goal.contributions.where((c) => c.source == ContributionSource.roundUp).length} round-ups',
                      ),
                    ],
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Awesome, thanks!'),
                  ),
                ],
              ),
            ),
          ),
          ConfettiWidget(
            confettiController: _confetti,
            blastDirection: math.pi / 2,
            blastDirectionality: BlastDirectionality.explosive,
            emissionFrequency: 0.06,
            numberOfParticles: 24,
            maxBlastForce: 28,
            minBlastForce: 10,
            gravity: 0.25,
            pauseEmissionOnLowFrameRate: false,
            colors: [goal.color, ...AppColors.goalPalette],
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(99),
      border: Border.all(color: AppColors.border),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppColors.accent),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    ),
  );
}
