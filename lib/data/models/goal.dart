import 'dart:ui' show Color;

import 'contribution.dart';

class Goal {
  const Goal({
    required this.id,
    required this.title,
    required this.emoji,
    required this.target,
    required this.color,
    required this.createdAt,
    this.deadline,
    this.contributions = const [],
  });

  final String id;
  final String title;
  final String emoji;
  final double target;
  final Color color;
  final DateTime createdAt;
  final DateTime? deadline;
  final List<Contribution> contributions;

  double get saved => contributions.fold(0, (sum, c) => sum + c.amount);
  double get remaining => (target - saved).clamp(0, double.infinity);
  double get progress => target <= 0 ? 0 : (saved / target).clamp(0, 1);
  bool get isCompleted => saved >= target;

  /// Days left until the deadline, or null when there is none.
  int? daysLeft([DateTime? now]) {
    if (deadline == null) return null;
    final today = now ?? DateTime.now();
    return deadline!
        .difference(DateTime(today.year, today.month, today.day))
        .inDays;
  }

  /// How much to save per week to hit the target on time.
  double? weeklyNeeded([DateTime? now]) {
    final days = daysLeft(now);
    if (days == null || isCompleted) return null;
    final weeks = (days / 7).ceil().clamp(1, 1 << 30);
    return remaining / weeks;
  }

  List<Contribution> get sortedContributions =>
      [...contributions]..sort((a, b) => b.date.compareTo(a.date));

  Goal copyWith({
    String? title,
    String? emoji,
    double? target,
    Color? color,
    DateTime? deadline,
    List<Contribution>? contributions,
  }) {
    return Goal(
      id: id,
      title: title ?? this.title,
      emoji: emoji ?? this.emoji,
      target: target ?? this.target,
      color: color ?? this.color,
      createdAt: createdAt,
      deadline: deadline ?? this.deadline,
      contributions: contributions ?? this.contributions,
    );
  }
}
