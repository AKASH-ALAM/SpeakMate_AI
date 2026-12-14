import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:speakmate_ai/app/router/app_router.dart';
import 'package:speakmate_ai/app/theme/app_spacing.dart';
import 'package:speakmate_ai/core/widgets/sm_button.dart';
import 'package:speakmate_ai/core/widgets/sm_status_chip.dart';
import 'package:speakmate_ai/features/learning_path/domain/course_path_models.dart';
import 'package:speakmate_ai/features/lessons/application/lesson_session_notifier.dart';
import 'package:speakmate_ai/features/onboarding/domain/learner_preferences.dart';

Future<void> showPathNodePreviewSheet(
  BuildContext context, {
  required LearningPathNode node,
  required LearnerPreferences preferences,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
    builder: (_) => PathNodePreviewSheet(node: node, preferences: preferences),
  );
}

class PathNodePreviewSheet extends ConsumerWidget {
  const PathNodePreviewSheet({
    super.key,
    required this.node,
    required this.preferences,
  });

  final LearningPathNode node;
  final LearnerPreferences preferences;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final showBangla = preferences.banglaExplanationsEnabled;
    final maxSheetHeight = MediaQuery.sizeOf(context).height * 0.88;

    final (statusLabel, statusVariant) = switch (node.status) {
      PathNodeStatus.completed => ('Completed', SmStatusVariant.completed),
      PathNodeStatus.current => ('Current', SmStatusVariant.current),
      PathNodeStatus.locked => ('Locked', SmStatusVariant.locked),
    };

    final contextTag = switch (node.type) {
      PathNodeType.dailyLesson =>
        'Week ${node.weekNumber} • Day ${node.lessonDayNumber}',
      PathNodeType.weeklyExam => 'Week ${node.weekNumber} Assessment',
      PathNodeType.monthlyExam => 'Weeks 1–4 Cumulative Assessment',
    };

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxSheetHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.sm,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      contextTag,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: 'Close',
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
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
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Semantics(
                      header: true,
                      child: Text(
                        node.titleEn,
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    if (showBangla) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        node.subtitleBn,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: colorScheme.primary,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    _DetailBlock(
                      icon: Icons.flag_outlined,
                      title: 'Learning Objective',
                      bodyEn: node.objectiveEn,
                      bodyBn: showBangla ? node.objectiveBn : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (!node.isExam) ...[
                      _DetailBlock(
                        icon: Icons.menu_book_outlined,
                        title: 'Language Focus',
                        bodyEn: node.grammarOrFocus,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _DetailBlock(
                        icon: Icons.record_voice_over_outlined,
                        title: 'Pronunciation & Listening Target',
                        bodyEn: node.pronunciationTarget,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _DetailBlock(
                        icon: Icons.schedule_outlined,
                        title:
                            'Planned Daily Flow (~${node.estimatedMinutes} min)',
                        bodyEn:
                            'Quick Revision, Listen for Meaning, Dictation, Connected Speech, Pronunciation Lab, Tongue Twister, Shadowing, Sentence Building, AI Roleplay & Feedback.',
                      ),
                      if (preferences.preferNonRecordingMode) ...[
                        const SizedBox(height: AppSpacing.md),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ExcludeSemantics(
                                  child: Icon(
                                    Icons.hearing_outlined,
                                    size: 20,
                                    color: colorScheme.primary,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Text(
                                    'Non-recording mode active: listening and tap-based alternatives will be offered whenever you cannot speak aloud.',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ] else ...[
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Semantics(
                                header: true,
                                child: Text(
                                  '100-Mark 8-Category Blueprint (~${node.estimatedMinutes} min)',
                                  style: theme.textTheme.titleSmall,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              for (
                                var i = 0;
                                i <
                                    ExamCategoryAllocation
                                        .standard100MarkBlueprint
                                        .length;
                                i++
                              ) ...[
                                if (i > 0) const Divider(height: AppSpacing.lg),
                                _BlueprintRow(
                                  allocation: ExamCategoryAllocation
                                      .standard100MarkBlueprint[i],
                                  showBangla: showBangla,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Row(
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
                                child: Text(
                                  'XP stays separate from exam marks. AI speech feedback is an estimate, not formal CEFR certification.',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    if (!node.isUnlocked) ...[
                      const SizedBox(height: AppSpacing.md),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ExcludeSemantics(
                                child: Icon(
                                  Icons.lock_outline,
                                  size: 20,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      node.unlockRuleEn,
                                      style: theme.textTheme.titleSmall,
                                    ),
                                    const SizedBox(height: AppSpacing.xs),
                                    Text(
                                      'Unlocking depends on learning progress, never XP or spending.',
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    _buildActionBar(context, ref),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionBar(BuildContext context, WidgetRef ref) {
    if (!node.isUnlocked) {
      return SmSecondaryButton(
        label: 'Close',
        onPressed: () => Navigator.of(context).pop(),
      );
    }

    final primaryLabel = node.isExam
        ? 'View Assessment Roadmap'
        : (node.status == PathNodeStatus.completed
              ? 'Review in Lesson Tab'
              : 'Go to Lesson Tab');
    final primaryIcon = node.isExam
        ? Icons.insights_outlined
        : Icons.headphones_outlined;
    final targetRoute = node.isExam ? AppRoutes.progress : AppRoutes.lesson;

    void onPrimaryPressed() {
      Navigator.of(context).pop();
      if (!node.isExam) {
        ref
            .read(lessonSessionProvider.notifier)
            .openLessonFromCourseNode(node.id);
      }
      context.go(targetRoute);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompactLayout =
            constraints.maxWidth < 360 ||
            MediaQuery.textScalerOf(context).scale(14) > 20;

        if (isCompactLayout) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SmPrimaryButton(
                label: primaryLabel,
                icon: primaryIcon,
                onPressed: onPrimaryPressed,
              ),
              const SizedBox(height: AppSpacing.sm),
              SmSecondaryButton(
                label: 'Close',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          );
        }

        return Row(
          children: [
            Expanded(
              child: SmSecondaryButton(
                label: 'Close',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              flex: 2,
              child: SmPrimaryButton(
                label: primaryLabel,
                icon: primaryIcon,
                onPressed: onPrimaryPressed,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DetailBlock extends StatelessWidget {
  const _DetailBlock({
    required this.icon,
    required this.title,
    required this.bodyEn,
    this.bodyBn,
  });

  final IconData icon;
  final String title;
  final String bodyEn;
  final String? bodyBn;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: ExcludeSemantics(
                child: Icon(icon, size: 20, color: colorScheme.primary),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.xs),
                  Text(bodyEn, style: theme.textTheme.bodyMedium),
                  if (bodyBn != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      bodyBn!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.primary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BlueprintRow extends StatelessWidget {
  const _BlueprintRow({required this.allocation, required this.showBangla});

  final ExamCategoryAllocation allocation;
  final bool showBangla;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(allocation.categoryEn, style: theme.textTheme.titleSmall),
              if (showBangla)
                Text(allocation.categoryBn, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        DecoratedBox(
          decoration: BoxDecoration(
            color: colorScheme.secondaryContainer,
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            child: Text(
              '${allocation.marks} marks',
              style: theme.textTheme.labelMedium?.copyWith(
                color: colorScheme.onSecondaryContainer,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
