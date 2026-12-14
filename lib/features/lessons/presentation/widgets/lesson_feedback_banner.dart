import 'package:flutter/material.dart';
import 'package:speakmate_ai/app/theme/app_colors.dart';
import 'package:speakmate_ai/app/theme/app_spacing.dart';
import 'package:speakmate_ai/features/lessons/domain/lesson_answer_evaluator.dart';

class LessonFeedbackBanner extends StatelessWidget {
  const LessonFeedbackBanner({
    super.key,
    required this.evaluation,
    required this.showBangla,
  });

  final StepEvaluationResult evaluation;
  final bool showBangla;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semanticColors = SpeakMateSemanticColors.of(context);

    final backgroundColor = evaluation.isCorrect
        ? semanticColors.masteryContainer
        : theme.colorScheme.errorContainer;
    final foregroundColor = evaluation.isCorrect
        ? semanticColors.onMasteryContainer
        : theme.colorScheme.onErrorContainer;

    return Semantics(
      liveRegion: true,
      label: evaluation.isCorrect
          ? 'Correct. ${evaluation.feedbackEn}'
          : 'Needs review. ${evaluation.feedbackEn}',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: Icon(
                      evaluation.isCorrect
                          ? Icons.check_circle_outline
                          : Icons.lightbulb_outline,
                      size: 22,
                      color: foregroundColor,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      evaluation.headlineEn,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: foregroundColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                evaluation.feedbackEn,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: foregroundColor,
                ),
              ),
              if (showBangla) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  evaluation.feedbackBn,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: foregroundColor,
                  ),
                ),
              ],
              if (evaluation.expectedAnswerDisplay != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Expected answer: ${evaluation.expectedAnswerDisplay}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: foregroundColor,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
