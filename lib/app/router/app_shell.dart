import 'package:flutter/material.dart';
import 'package:speakmate_ai/app/router/app_destination.dart';
import 'package:speakmate_ai/features/ai_tutor/presentation/ai_tutor_placeholder_screen.dart';
import 'package:speakmate_ai/features/learning_path/presentation/course_placeholder_screen.dart';
import 'package:speakmate_ai/features/lessons/presentation/daily_lesson_placeholder_screen.dart';
import 'package:speakmate_ai/features/progress/presentation/progress_placeholder_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  static const List<Widget> _screens = [
    CoursePlaceholderScreen(),
    DailyLessonPlaceholderScreen(),
    AiTutorPlaceholderScreen(),
    ProgressPlaceholderScreen(),
  ];

  void _onDestinationSelected(int index) {
    if (index == _currentIndex) {
      return;
    }
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('SpeakMate', overflow: TextOverflow.ellipsis),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Semantics(
              label: 'Stage 1 preview build',
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 110),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    child: Text(
                      'Preview',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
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
