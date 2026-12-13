import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:speakmate_ai/app/router/app_destination.dart';
import 'package:speakmate_ai/features/learning_path/presentation/widgets/learner_preferences_sheet.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onDestinationSelected(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SpeakMate', overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            onPressed: () => unawaited(showLearnerPreferencesSheet(context)),
            tooltip: 'Edit study preferences',
            icon: const Icon(Icons.tune_outlined),
          ),
        ],
      ),
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _onDestinationSelected,
        destinations: [
          for (final destination in AppDestination.values)
            NavigationDestination(
              icon: Icon(destination.icon),
              selectedIcon: Icon(destination.selectedIcon),
              label: destination.label,
              tooltip: destination.tooltip,
            ),
        ],
      ),
    );
  }
}
