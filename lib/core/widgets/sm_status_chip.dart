import 'package:flutter/material.dart';
import 'package:speakmate_ai/app/theme/app_colors.dart';
import 'package:speakmate_ai/app/theme/app_spacing.dart';

enum SmStatusVariant { current, completed, locked, exam, streak }

class SmStatusChip extends StatelessWidget {
  const SmStatusChip({
    super.key,
    required this.label,
    required this.variant,
    this.icon,
  });

  final String label;
  final SmStatusVariant variant;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final semanticColors = SpeakMateSemanticColors.of(context);
    final theme = Theme.of(context);

    final (backgroundColor, foregroundColor, defaultIcon) = switch (variant) {
      SmStatusVariant.current => (
        semanticColors.practiceContainer,
        semanticColors.onPracticeContainer,
        Icons.play_circle_outline,
      ),
      SmStatusVariant.completed => (
        semanticColors.masteryContainer,
        semanticColors.onMasteryContainer,
        Icons.check_circle_outline,
      ),
      SmStatusVariant.locked => (
        semanticColors.lockedContainer,
        semanticColors.onLockedContainer,
        Icons.lock_outline,
      ),
      SmStatusVariant.exam => (
        semanticColors.examContainer,
        semanticColors.onExamContainer,
        Icons.assignment_outlined,
      ),
      SmStatusVariant.streak => (
        semanticColors.streakContainer,
        semanticColors.onStreakContainer,
        Icons.local_fire_department_outlined,
      ),
    };

    final resolvedIcon = icon ?? defaultIcon;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs + 2,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: Icon(resolvedIcon, size: 16, color: foregroundColor),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: foregroundColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
