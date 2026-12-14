import 'dart:async';

import 'package:flutter/material.dart';
import 'package:speakmate_ai/app/theme/app_spacing.dart';
import 'package:speakmate_ai/core/widgets/sm_progress_bar.dart';
import 'package:speakmate_ai/core/widgets/sm_status_chip.dart';
import 'package:speakmate_ai/features/lessons/application/lesson_session_notifier.dart';
import 'package:speakmate_ai/features/lessons/domain/lesson_models.dart';
import 'package:speakmate_ai/features/lessons/presentation/widgets/lesson_reference_sheets.dart';
import 'package:speakmate_ai/features/onboarding/domain/learner_preferences.dart';

class LessonPlayerHeaderCard extends StatelessWidget {
  const LessonPlayerHeaderCard({
    super.key,
    required this.pack,
    required this.preferences,
    required this.session,
    required this.isLessonCompleted,
  });

  final LessonPack pack;
  final LearnerPreferences preferences;
  final LessonSessionState session;
  final bool isLessonCompleted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final showBangla = preferences.banglaExplanationsEnabled;
    final totalSteps = pack.steps.length;
    final stepNumber = (session.currentStepIndex + 1).clamp(1, totalSteps);
    final progress = isLessonCompleted ? 1.0 : stepNumber / totalSteps;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Daily Lesson Player',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colorScheme.primary,
                  ),
                ),
                SmStatusChip(
                  label: 'Week ${pack.weekNumber} • Day ${pack.dayNumber}',
                  variant: SmStatusVariant.current,
                ),
                SmStatusChip(
                  label: '~${pack.estimatedMinutes} min',
                  variant: SmStatusVariant.streak,
                  icon: Icons.schedule_outlined,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Semantics(
              header: true,
              child: Text(pack.titleEn, style: theme.textTheme.headlineSmall),
            ),
            if (showBangla) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                pack.titleBn,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: colorScheme.primary,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            SmLabeledProgressBar(
              label: 'Lesson progress',
              progress: progress,
              trailingLabel: isLessonCompleted
                  ? 'All $totalSteps steps complete'
                  : '$stepNumber / $totalSteps',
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
                  label: const Text('Vocabulary'),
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
                  label: const Text('Grammar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class LessonPreviewNotice extends StatelessWidget {
  const LessonPreviewNotice({
    super.key,
    required this.requestedNodeId,
    required this.onDismiss,
  });

  final String requestedNodeId;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final nodeLabel = _describeNodeId(requestedNodeId);

    return Card(
      color: colorScheme.secondaryContainer.withValues(alpha: 0.5),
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
                    Icons.info_outline,
                    size: 20,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Course preview note',
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'You opened $nodeLabel from the course path. This build '
                        'includes the reviewed Day 1 starter lesson, so the player '
                        'is showing "Hello and Goodbye". Full content for that day '
                        'will follow in a later content update.',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: onDismiss,
                child: const Text('Got it'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LessonGoalCard extends StatelessWidget {
  const LessonGoalCard({
    super.key,
    required this.pack,
    required this.showBangla,
  });

  final LessonPack pack;
  final bool showBangla;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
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
                    Icons.flag_outlined,
                    size: 20,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    "Today's goal",
                    style: theme.textTheme.titleSmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(pack.objectiveEn, style: theme.textTheme.bodyMedium),
            if (showBangla) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                pack.objectiveBn,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.primary,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Success check: ${pack.successCriterionEn}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            if (showBangla)
              Text(
                pack.successCriterionBn,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.primary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class LessonStepHeader extends StatelessWidget {
  const LessonStepHeader({
    super.key,
    required this.step,
    required this.stepNumber,
    required this.totalSteps,
    required this.showBangla,
  });

  final LessonStep step;
  final int stepNumber;
  final int totalSteps;
  final bool showBangla;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SmStatusChip(
              label: 'Step $stepNumber of $totalSteps',
              variant: SmStatusVariant.current,
            ),
            Text.rich(
              TextSpan(
                children: [
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.xs),
                      child: ExcludeSemantics(
                        child: Icon(
                          Icons.track_changes_outlined,
                          size: 16,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                  TextSpan(text: lessonSkillLabel(step.skill)),
                ],
              ),
              style: theme.textTheme.labelMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            Text(
              '${step.targetMinutes} min',
              style: theme.textTheme.labelMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Semantics(
          header: true,
          child: Text(step.titleEn, style: theme.textTheme.titleLarge),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(step.promptEn, style: theme.textTheme.bodyLarge),
        if (showBangla) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            step.explanationBn,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.primary,
            ),
          ),
        ],
      ],
    );
  }
}

String lessonSkillLabel(LessonSkillCategory skill) {
  return switch (skill) {
    LessonSkillCategory.listening => 'Listening',
    LessonSkillCategory.speaking => 'Speaking',
    LessonSkillCategory.pronunciation => 'Pronunciation',
    LessonSkillCategory.fluency => 'Fluency',
    LessonSkillCategory.vocabulary => 'Vocabulary',
    LessonSkillCategory.grammar => 'Grammar',
    LessonSkillCategory.reading => 'Reading',
    LessonSkillCategory.writing => 'Writing',
  };
}

String _describeNodeId(String nodeId) {
  final lessonMatch = RegExp(r'a1_w(\d+)_d(\d+)').firstMatch(nodeId);
  if (lessonMatch != null) {
    return 'Week ${lessonMatch.group(1)}, Day ${lessonMatch.group(2)}';
  }
  final examMatch = RegExp(r'a1_w(\d+)_exam').firstMatch(nodeId);
  if (examMatch != null) {
    return 'Week ${examMatch.group(1)} assessment';
  }
  return 'another course node';
}
