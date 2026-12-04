# Savvy Goals: a savings goals app in Flutter

Savvy Goals is a fintech UI concept for saving toward goals, built with Flutter. You create goals like a trip or an emergency fund, watch each one fill up on a circular progress ring, add money in a couple of taps, and let round-ups from everyday card purchases do the rest. When a goal hits 100%, a confetti screen celebrates it.

It's a portfolio project, so it runs on mock data with no backend. The data layer sits behind a repository interface, which means you could plug in a real API, Firebase or SQLite without touching the UI.

![Savvy Goals screens](screenshots/banner.png)

## Features

- **Goal cards with circular progress.** Every goal has an animated gradient ring, the saved amount, its percentage and a "per week" target worked out from the deadline.
- **Dashboard summary.** Total saved across all goals, overall progress, this month's deposits, and active and completed counts. The numbers count up when the screen opens.
- **Goal detail.** A large Hero-animated ring, stat tiles (remaining, deadline, per week), a cumulative savings chart with a target line (fl_chart), and the full deposit history.
- **Add money sheet.** Quick-amount chips, a "Finish it" shortcut that fills the remaining amount, and a custom amount field limited to valid money input.
- **Round-up savings.** Each card purchase rounds up to the next dollar. You can turn round-ups on or off, pick a 1×, 2×, 3× or 5× boost, choose which goal gets the change, and sweep it all in one tap.
- **Celebration.** Reaching a goal opens a full-screen moment with confetti, an elastic pop animation and a haptic tap.
- **Create a goal.** Name, emoji icon, colour, target, starting amount and an optional deadline, with a live ring preview while you type.
- **Dark theme** built around Material 3 with Plus Jakarta Sans.

## Screenshots

| Home | Goal detail | Add money |
|:---:|:---:|:---:|
| <img src="screenshots/home.png" width="250"> | <img src="screenshots/detail.png" width="250"> | <img src="screenshots/sheet.png" width="250"> |
| **Round-ups** | **New goal** | **Goal reached** |
| <img src="screenshots/roundups.png" width="250"> | <img src="screenshots/addgoal.png" width="250"> | <img src="screenshots/celebrate.png" width="250"> |

## Tech stack

| | |
|---|---|
| Framework | Flutter 3.50, Dart 3.14, Material 3 (`material_ui`) |
| State management | Riverpod 3 (`Notifier`, `NotifierProvider`, `Provider.family`) |
| Charts | fl_chart |
| Animations | CustomPainter ring, `TweenAnimationBuilder`, Hero, `AnimatedSwitcher`, confetti |
| Other | google_fonts, intl, uuid |

## Project structure

The code is organised by feature, with data and presentation kept apart.

```
lib/
├── main.dart                     # ProviderScope + app entry
├── app.dart                      # MaterialApp and theme
├── core/
│   ├── theme/                    # colours and ThemeData
│   └── utils/formatters.dart     # money, date and percent formatting
├── data/
│   ├── models/                   # Goal, Contribution, CardTransaction
│   ├── mock/mock_data.dart       # seed goals and card purchases
│   └── repositories/             # SavingsRepository interface + mock implementation
└── features/
    ├── goals/
    │   ├── providers/            # GoalsNotifier, summary provider
    │   ├── screens/              # list, detail, add goal, add money sheet
    │   └── widgets/              # ProgressRing, GoalCard, SummaryHero, SavingsChart
    ├── roundups/                 # round-up state, sweep logic and screen
    ├── celebration/              # confetti screen
    └── shell/                    # bottom navigation
```

Business rules such as progress, weekly targets, round-up maths and "did this deposit just finish the goal?" live in the models and notifiers, not in widgets, so they can be unit tested.

## Getting started

```bash
git clone https://github.com/Zunairshaikh19/savvy-goals.git
cd savvy-goals
flutter pub get
flutter run            # Android, iOS or web
```

You need Flutter 3.50 or newer.

## Tests

```bash
flutter analyze
flutter test
```

The tests cover goal progress and weekly targets, round-up maths (including whole-dollar purchases), deposits that complete a goal, sweeping round-ups into a goal, creating a goal, and a widget test for the goal card.

## Ideas for next steps

- Save goals locally with Drift or Hive
- Recurring auto-save rules (weekly or payday)
- Shared goals with friends
- Light theme and a theme toggle

## Author

**Zunair Shaikh**, Flutter developer. [GitHub](https://github.com/Zunairshaikh19)

This app is a design concept. The names, transactions and amounts are mock data.
