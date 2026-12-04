import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'features/shell/home_shell.dart';

class SavvyGoalsApp extends StatelessWidget {
  const SavvyGoalsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Savvy Goals',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      home: const HomeShell(),
    );
  }
}
