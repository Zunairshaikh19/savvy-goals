enum ContributionSource { manual, roundUp, autoSave }

/// A single deposit into a goal.
class Contribution {
  const Contribution({
    required this.id,
    required this.amount,
    required this.date,
    required this.source,
    this.note,
  });

  final String id;
  final double amount;
  final DateTime date;
  final ContributionSource source;
  final String? note;

  String get label => switch (source) {
    ContributionSource.manual => note ?? 'Manual deposit',
    ContributionSource.roundUp => 'Round-up sweep',
    ContributionSource.autoSave => 'Weekly auto-save',
  };
}
