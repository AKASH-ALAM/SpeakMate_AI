import 'package:flutter/material.dart';

enum AppDestination {
  course(
    label: 'Course',
    tooltip: 'Learning path and units',
    icon: Icons.route_outlined,
    selectedIcon: Icons.route,
  ),
  dailyLesson(
    label: 'Lesson',
    tooltip: 'Daily 25-minute lesson',
    icon: Icons.headphones_outlined,
    selectedIcon: Icons.headphones,
  ),
  aiTutor(
    label: 'AI Tutor',
    tooltip: 'AI speaking tutor',
    icon: Icons.record_voice_over_outlined,
    selectedIcon: Icons.record_voice_over,
  ),
  progress(
    label: 'Progress',
    tooltip: 'Skill progress and exams',
    icon: Icons.insights_outlined,
    selectedIcon: Icons.insights,
  );

  const AppDestination({
    required this.label,
    required this.tooltip,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final String tooltip;
  final IconData icon;
  final IconData selectedIcon;
}
