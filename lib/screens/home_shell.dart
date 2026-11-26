import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../widgets/common.dart';
import 'dashboard_screen.dart';
import 'history_screen.dart';
import 'settings_screen.dart';

/// Home / History / Settings with the shared bottom navigation.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    return Scaffold(
      backgroundColor: context.c.bg,
      body: IndexedStack(
        index: app.tab,
        children: [
          DashboardScreen(onOpenHistory: () => app.goToTab(1)),
          const HistoryScreen(),
          const SettingsScreen(),
        ],
      ),
      bottomNavigationBar: AppBottomNav(index: app.tab, onTap: app.goToTab),
    );
  }
}
