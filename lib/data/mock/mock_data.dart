import 'package:material_ui/material_ui.dart';

import '../models/card_transaction.dart';
import '../models/contribution.dart';
import '../models/goal.dart';

/// Seed data so the app looks alive on first launch.
abstract final class MockData {
  static List<Goal> goals(DateTime now) {
    DateTime ago(int days) => now.subtract(Duration(days: days));
    DateTime ahead(int days) => now.add(Duration(days: days));

    Contribution c(
      String id,
      double amount,
      int daysAgo, [
      ContributionSource source = ContributionSource.manual,
      String? note,
    ]) => Contribution(
      id: id,
      amount: amount,
      date: ago(daysAgo),
      source: source,
      note: note,
    );

    return [
      Goal(
        id: 'g-japan',
        title: 'Japan trip',
        emoji: '🗾',
        target: 3200,
        color: const Color(0xFF8B8CFF),
        createdAt: ago(120),
        deadline: ahead(140),
        contributions: [
          c('c1', 500, 118, ContributionSource.manual, 'Kick-off deposit'),
          c('c2', 250, 90, ContributionSource.autoSave),
          c('c3', 250, 60, ContributionSource.autoSave),
          c('c4', 38.4, 45, ContributionSource.roundUp),
          c('c5', 400, 30, ContributionSource.manual, 'Freelance bonus'),
          c('c6', 250, 14, ContributionSource.autoSave),
          c('c7', 41.75, 3, ContributionSource.roundUp),
        ],
      ),
      Goal(
        id: 'g-emergency',
        title: 'Emergency fund',
        emoji: '🛟',
        target: 5000,
        color: const Color(0xFF7CF29C),
        createdAt: ago(200),
        contributions: [
          c('c8', 1200, 190, ContributionSource.manual, 'Opening balance'),
          c('c9', 600, 150, ContributionSource.autoSave),
          c('c10', 600, 100, ContributionSource.autoSave),
          c('c11', 600, 50, ContributionSource.autoSave),
          c('c12', 520, 10, ContributionSource.manual),
        ],
      ),
      Goal(
        id: 'g-laptop',
        title: 'New MacBook',
        emoji: '💻',
        target: 1800,
        color: const Color(0xFFFFC66D),
        createdAt: ago(70),
        deadline: ahead(35),
        contributions: [
          c('c13', 400, 68),
          c('c14', 300, 40, ContributionSource.autoSave),
          c('c15', 300, 20, ContributionSource.autoSave),
          c('c16', 22.3, 8, ContributionSource.roundUp),
          c('c17', 650, 2, ContributionSource.manual, 'Sold old phone'),
        ],
      ),
      Goal(
        id: 'g-gym',
        title: 'Home gym',
        emoji: '🏋️',
        target: 900,
        color: const Color(0xFFFF8FB1),
        createdAt: ago(30),
        deadline: ahead(90),
        contributions: [
          c('c18', 120, 28),
          c('c19', 60, 12, ContributionSource.autoSave),
        ],
      ),
    ];
  }

  static List<CardTransaction> transactions(DateTime now) {
    DateTime ago(int days, int hour) => DateTime(
      now.year,
      now.month,
      now.day,
      hour,
    ).subtract(Duration(days: days));
    return [
      CardTransaction(
        id: 't1',
        merchant: 'Blue Bottle Coffee',
        category: 'Coffee',
        amount: 4.35,
        date: ago(0, 9),
      ),
      CardTransaction(
        id: 't2',
        merchant: 'Uber',
        category: 'Transport',
        amount: 13.62,
        date: ago(0, 8),
      ),
      CardTransaction(
        id: 't3',
        merchant: 'Whole Foods',
        category: 'Groceries',
        amount: 57.18,
        date: ago(1, 19),
      ),
      CardTransaction(
        id: 't4',
        merchant: 'Spotify',
        category: 'Subscriptions',
        amount: 10.99,
        date: ago(1, 7),
      ),
      CardTransaction(
        id: 't5',
        merchant: 'Chipotle',
        category: 'Food',
        amount: 12.45,
        date: ago(2, 13),
      ),
      CardTransaction(
        id: 't6',
        merchant: 'Amazon',
        category: 'Shopping',
        amount: 34.07,
        date: ago(3, 21),
      ),
      CardTransaction(
        id: 't7',
        merchant: 'Shell',
        category: 'Fuel',
        amount: 41.2,
        date: ago(4, 18),
      ),
      CardTransaction(
        id: 't8',
        merchant: 'Cinema City',
        category: 'Entertainment',
        amount: 18.5,
        date: ago(5, 20),
      ),
    ];
  }
}
