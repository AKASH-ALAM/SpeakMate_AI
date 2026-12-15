import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:speakmate_ai/app/router/app_router.dart';
import 'package:speakmate_ai/app/theme/app_colors.dart';
import 'package:speakmate_ai/app/theme/app_spacing.dart';
import 'package:speakmate_ai/core/widgets/sm_button.dart';
import 'package:speakmate_ai/features/lessons/application/lesson_session_notifier.dart';
import 'package:speakmate_ai/features/lessons/domain/lesson_models.dart';
import 'package:speakmate_ai/features/lessons/presentation/widgets/lesson_player_sections.dart';
import 'package:speakmate_ai/features/lessons/presentation/widgets/lesson_reference_sheets.dart';
import 'package:speakmate_ai/features/onboarding/domain/learner_preferences.dart';

class LessonCompletionView extends ConsumerWidget {
  const LessonCompletionView({
    super.key,
    required this.pack,
    required this.preferences,
    required this.session,
  });

  final LessonPack pack;
  final LearnerPreferences preferences;
  final LessonSessionState session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final showBangla = preferences.banglaExplanationsEnabled;
    final semanticColors = SpeakMateSemanticColors.of(context);
    final summaryStep = pack.steps.lastWhere(
      (step) => step.interactionType == ExerciseInteractionType.summaryReview,
      orElse: () => pack.steps.last,
    );
    final gradedSteps = <LessonStep>[
      for (final step in pack.steps)
        if (step.interactionType != ExerciseInteractionType.summaryReview) step,
    ];
    final firstTryCorrectCount = gradedSteps
        .where(
          (step) =>
              session.stepRecords[step.id]?.correctOnFirstAttempt ?? false,
        )
        .length;
    final reviewRecords = <StepAttemptRecord>[
      for (final step in pack.steps)
        if (session.stepRecords[step.id] != null &&
            !session.stepRecords[step.id]!.correctOnFirstAttempt)
          session.stepRecords[step.id]!,
    ];
    final requestedNodeId = session.requestedPreviewNodeId;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.maxContentWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LessonPlayerHeaderCard(
                pack: pack,
                preferences: preferences,
                session: session,
                isLessonCompleted: true,
              ),
              if (requestedNodeId != null) ...[
                const SizedBox(height: AppSpacing.md),
                LessonPreviewNotice(
                  requestedNodeId: requestedNodeId,
                  onDismiss: () => ref
                      .read(lessonSessionProvider.notifier)
                      .dismissPreviewNotice(),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: semanticColors.masteryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: ExcludeSemantics(
                            child: Icon(
                              Icons.check_rounded,
                              size: 40,
                              color: semanticColors.onMasteryContainer,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Semantics(
                        header: true,
                        child: Text(
                          'Lesson complete!',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '${pack.titleEn} • Week ${pack.weekNumber}, Day ${pack.dayNumber}',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        pack.successCriterionEn,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium,
                      ),
                      if (showBangla) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          pack.successCriterionBn,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.primary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    children: [
                      _SummaryMetric(
                        icon: Icons.stars_outlined,
                        label: 'First-try correct',
                        value:
                            '$firstTryCorrectCount / ${gradedSteps.length} activities',
                      ),
                      const Divider(height: AppSpacing.lg),
                      _SummaryMetric(
                        icon: Icons.checklist_outlined,
                        label: 'Activities completed',
                        value: '${pack.steps.length} steps',
                      ),
                      const Divider(height: AppSpacing.lg),
                      _SummaryMetric(
                        icon: Icons.replay_outlined,
                        label: 'Worth another pass',
                        value: reviewRecords.isEmpty
                            ? 'Nothing flagged'
                            : '${reviewRecords.length} activities',
                      ),
                    ],
                  ),
                ),
              ),
              if (reviewRecords.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            'Review recommended',
                            style: theme.textTheme.titleSmall,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'A wrong first attempt is useful evidence, not a penalty. '
                          'Revisit these when you are ready.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        for (final record in reviewRecords)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.xs,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ExcludeSemantics(
                                  child: Icon(
                                    Icons.arrow_right,
                                    size: 20,
                                    color: colorScheme.primary,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Expanded(
                                  child: Text(
                                    '${record.stepTitleEn} (${lessonSkillLabel(record.skill)})',
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
              if (summaryStep.keyTakeaways.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            'Key takeaways',
                            style: theme.textTheme.titleSmall,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        for (final takeaway in summaryStep.keyTakeaways)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.xs,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ExcludeSemantics(
                                  child: Icon(
                                    Icons.check,
                                    size: 18,
                                    color: semanticColors.mastery,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Text(
                                    takeaway,
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'What happens next',
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        summaryStep.feedbackOnSuccessEn,
                        style: theme.textTheme.bodyMedium,
                      ),
                      if (showBangla) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          summaryStep.feedbackOnSuccessBn,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.primary,
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Return to the Course Path to continue with the next Day 1 '
                        'review or preview upcoming lessons.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => unawaited(
                      showLessonVocabularySheet(
                        context,
                        pack: pack,
                        preferences: preferences,
                      ),
                    ),
                    icon: const Icon(Icons.menu_book_outlined, size: 18),
                    label: const Text('Review Vocabulary'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => unawaited(
                      showLessonGrammarSheet(
                        context,
                        pack: pack,
                        preferences: preferences,
                      ),
                    ),
                    icon: const Icon(Icons.rule_outlined, size: 18),
                    label: const Text('Review Grammar'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Card(
                color: colorScheme.surfaceContainerHighest,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ExcludeSemantics(
                        child: Icon(
                          Icons.privacy_tip_outlined,
                          size: 20,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          'This summary tracks completion and first-try accuracy '
                          'for this practice session only. It is not a CEFR '
                          'certificate, and XP stays separate from exam marks. '
                          'Optional voice recordings stay temporary in this '
                          'device cache, are never uploaded, and are not saved '
                          'with your progress.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              SmPrimaryButton(
                label: 'Practice Again',
                icon: Icons.restart_alt,
                onPressed: () =>
                    ref.read(lessonSessionProvider.notifier).restartLesson(),
              ),
              const SizedBox(height: AppSpacing.sm),
              SmSecondaryButton(
                label: 'Back to Course Path',
                icon: Icons.route_outlined,
                onPressed: () => context.go(AppRoutes.course),
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Icon(icon, size: 20, color: colorScheme.primary),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: theme.textTheme.titleSmall,
          ),
        ),
      ],
    );
  }
}
