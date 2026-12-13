import 'package:flutter/material.dart';
import 'package:speakmate_ai/app/theme/app_colors.dart';
import 'package:speakmate_ai/app/theme/app_spacing.dart';
import 'package:speakmate_ai/core/widgets/sm_status_chip.dart';
import 'package:speakmate_ai/features/learning_path/domain/course_path_models.dart';

class PathNodeCard extends StatelessWidget {
  const PathNodeCard({
    super.key,
    required this.node,
    required this.showBangla,
    required this.onTap,
  });

  final LearningPathNode node;
  final bool showBangla;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final semanticColors = SpeakMateSemanticColors.of(context);
    final borderRadius = BorderRadius.circular(AppSpacing.radiusLg);

    final (statusLabel, statusVariant) = switch (node.status) {
      PathNodeStatus.completed => ('Completed', SmStatusVariant.completed),
      PathNodeStatus.current => ('Current', SmStatusVariant.current),
      PathNodeStatus.locked => ('Locked', SmStatusVariant.locked),
    };

    final Color borderColor;
    final double borderWidth;
    final Color backgroundColor;

    if (node.isExam && node.status != PathNodeStatus.locked) {
      borderColor = semanticColors.exam;
      borderWidth = 1.5;
      backgroundColor = semanticColors.examContainer.withValues(alpha: 0.25);
    } else if (node.status == PathNodeStatus.current) {
      borderColor = colorScheme.primary;
      borderWidth = 2.0;
      backgroundColor = colorScheme.primaryContainer.withValues(alpha: 0.25);
    } else {
      borderColor = colorScheme.outlineVariant;
      borderWidth = 1.0;
      backgroundColor = colorScheme.surfaceContainerLow;
    }

    final dayOrAssessmentTag = switch (node.type) {
      PathNodeType.dailyLesson => 'Day ${node.lessonDayNumber}',
      PathNodeType.weeklyExam => 'After Day ${node.weekNumber * 7}',
      PathNodeType.monthlyExam => 'Weeks 1–4',
    };

    final semanticSummary =
        '$dayOrAssessmentTag, ${node.titleEn}, $statusLabel, ${node.estimatedMinutes} minutes';

    return Semantics(
      button: true,
      label: semanticSummary,
      child: Material(
        color: backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius,
          side: BorderSide(color: borderColor, width: borderWidth),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSpacing.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.xs,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (node.isExam)
                              SmStatusChip(
                                label: node.type == PathNodeType.monthlyExam
                                    ? 'Monthly Exam'
                                    : 'Weekly Exam',
                                variant: SmStatusVariant.exam,
                              ),
                            SmStatusChip(
                              label: statusLabel,
                              variant: statusVariant,
                            ),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: colorScheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusSm,
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm,
                                  vertical: 3,
                                ),
                                child: Text(
                                  dayOrAssessmentTag,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          node.titleEn,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: colorScheme.onSurface,
                          ),
                        ),
                        if (showBangla) ...[
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            node.subtitleBn,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          '~${node.estimatedMinutes} min • ${node.grammarOrFocus}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: ExcludeSemantics(
                      child: Icon(
                        Icons.chevron_right,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
