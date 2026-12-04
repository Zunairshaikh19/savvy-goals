/// A card purchase that can be rounded up to the next whole dollar.
class CardTransaction {
  const CardTransaction({
    required this.id,
    required this.merchant,
    required this.category,
    required this.amount,
    required this.date,
    this.swept = false,
  });

  final String id;
  final String merchant;
  final String category;
  final double amount;
  final DateTime date;

  /// True once its round-up has been moved into a goal.
  final bool swept;

  /// Spare change to the next whole dollar. A whole-dollar purchase rounds up
  /// a full dollar, which is how most round-up apps behave.
  double get roundUp {
    final cents = (amount * 100).round();
    final remainder = cents % 100;
    return (remainder == 0 ? 100 : 100 - remainder) / 100;
  }

  CardTransaction markSwept() => CardTransaction(
    id: id,
    merchant: merchant,
    category: category,
    amount: amount,
    date: date,
    swept: true,
  );
}
