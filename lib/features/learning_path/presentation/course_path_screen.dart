import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speakmate_ai/app/theme/app_spacing.dart';
import 'package:speakmate_ai/core/widgets/sm_button.dart';
import 'package:speakmate_ai/core/widgets/sm_progress_bar.dart';
import 'package:speakmate_ai/features/learning_path/application/learning_path_providers.dart';
import 'package:speakmate_ai/features/learning_path/domain/course_path_models.dart';
import 'package:speakmate_ai/features/learning_path/presentation/widgets/learner_preferences_sheet.dart';
import 'package:speakmate_ai/features/learning_path/presentation/widgets/path_node_card.dart';
import 'package:speakmate_ai/features/learning_path/presentation/widgets/path_node_preview_sheet.dart';
import 'package:speakmate_ai/features/onboarding/application/onboarding_providers.dart';
import 'package:speakmate_ai/features/onboarding/domain/learner_preferences.dart';

class CoursePathScreen extends ConsumerWidget {
  const CoursePathScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefsState = ref.watch(learnerPreferencesProvider);
    final courseState = ref.watch(coursePathOverviewProvider);

    final preferences = prefsState.asData?.value ?? LearnerPreferences.defaults;

    return SafeArea(
      child: courseState.when(
        loading: () => Center(
          child: Semantics(
            label: 'Loading course path',
            child: const CircularProgressIndicator(),
          ),
        ),
        error: (_, _) => _CourseErrorView(
          onRetry: () => ref.invalidate(coursePathOverviewProvider),
        ),
        data: (overview) =>
            _CoursePathContent(overview: overview, preferences: preferences),
      ),
    );
  }
}

class _CourseErrorView extends StatelessWidget {
  const _CourseErrorView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.maxContentWidth,
          ),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExcludeSemantics(
                    child: Icon(
                      Icons.error_outline,
                      size: 36,
                      color: colorScheme.error,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Could not load your course path.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Please try again to load the 4-week A1 starter plan.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SmPrimaryButton(
                    label: 'Try Again',
                    icon: Icons.refresh,
                    onPressed: onRetry,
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

class _CoursePathContent extends StatelessWidget {
  const _CoursePathContent({required this.overview, required this.preferences});

  final CoursePathOverview overview;
  final LearnerPreferences preferences;

  @override
  Widget build(BuildContext context) {
    final showBangla = preferences.banglaExplanationsEnabled;
    final activeNode = overview.activeOrLastNode;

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
              _CourseOverviewHeaderCard(
                overview: overview,
                preferences: preferences,
                activeNode: activeNode,
              ),
              const SizedBox(height: AppSpacing.xl),
              for (final week in overview.weeks) ...[
                _WeekUnitSection(
                  week: week,
                  showBangla: showBangla,
                  onNodeTap: (node) => unawaited(
                    showPathNodePreviewSheet(
                      context,
                      node: node,
                      preferences: preferences,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
              _MonthlyAssessmentSection(
                monthlyExam: overview.monthlyExam,
                showBangla: showBangla,
                onTap: () => unawaited(
                  showPathNodePreviewSheet(
                    context,
                    node: overview.monthlyExam,
                    preferences: preferences,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}

class _CourseOverviewHeaderCard extends StatelessWidget {
  const _CourseOverviewHeaderCard({
    required this.overview,
    required this.preferences,
    required this.activeNode,
  });

  final CoursePathOverview overview;
  final LearnerPreferences preferences;
  final LearningPathNode activeNode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final showBangla = preferences.banglaExplanationsEnabled;

    final primaryActionLabel = activeNode.lessonDayNumber != null
        ? 'Preview Current: Day ${activeNode.lessonDayNumber}'
        : 'Preview Current: ${activeNode.titleEn}';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs + 2,
                ),
                child: Text(
                  overview.levelBadge,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSecondaryContainer,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Semantics(
              header: true,
              child: Text(
                overview.titleEn,
                style: theme.textTheme.headlineSmall,
              ),
            ),
            if (showBangla) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                overview.subtitleBn,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colorScheme.primary,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            SmLabeledProgressBar(
              label: 'A1 Starter Progress',
              progress: overview.lessonProgressFraction,
              trailingLabel:
                  '${overview.completedLessonDays} / ${overview.totalLessonDays} lessons',
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                _PreferenceSummaryTag(
                  icon: Icons.schedule_outlined,
                  label: '${preferences.dailyTarget.minutes} min / day',
                ),
                _PreferenceSummaryTag(
                  icon: preferences.goal.icon,
                  label: preferences.goal.titleEn,
                ),
                _PreferenceSummaryTag(
                  icon: Icons.school_outlined,
                  label: preferences.startingLevel.badge,
                ),
                if (preferences.preferNonRecordingMode)
                  const _PreferenceSummaryTag(
                    icon: Icons.hearing_outlined,
                    label: 'Non-recording mode',
                  ),
              ],
            ),
            if (overview.isSamplePreviewProgress) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                'Sample Stage 2 progress • Unlocking follows learning mastery, never XP or paywalls.',
                style: theme.textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            SmPrimaryButton(
              label: primaryActionLabel,
              icon: Icons.play_arrow_outlined,
              onPressed: () => unawaited(
                showPathNodePreviewSheet(
                  context,
                  node: activeNode,
                  preferences: preferences,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            SmSecondaryButton(
              label: 'Edit Study Preferences',
              icon: Icons.tune_outlined,
              onPressed: () => unawaited(showLearnerPreferencesSheet(context)),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreferenceSummaryTag extends StatelessWidget {
  const _PreferenceSummaryTag({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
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
              child: Icon(icon, size: 16, color: colorScheme.onSurfaceVariant),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekUnitSection extends StatelessWidget {
  const _WeekUnitSection({
    required this.week,
    required this.showBangla,
    required this.onNodeTap,
  });

  final LearningWeekUnit week;
  final bool showBangla;
  final ValueChanged<LearningPathNode> onNodeTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(week.titleEn, style: theme.textTheme.titleLarge),
        ),
        if (showBangla) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            week.subtitleBn,
            style: theme.textTheme.titleSmall?.copyWith(
              color: colorScheme.primary,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xs),
        Text(
          '${week.completedLessonsCount} / ${week.totalLessonsCount} lessons completed • 1 weekly exam after Day ${week.weekNumber * 7}',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: AppSpacing.md),
        for (var i = 0; i < week.nodes.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.sm),
          PathNodeCard(
            node: week.nodes[i],
            showBangla: showBangla,
            onTap: () => onNodeTap(week.nodes[i]),
          ),
        ],
      ],
    );
  }
}

class _MonthlyAssessmentSection extends StatelessWidget {
  const _MonthlyAssessmentSection({
    required this.monthlyExam,
    required this.showBangla,
    required this.onTap,
  });

  final LearningPathNode monthlyExam;
  final bool showBangla;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Monthly Comprehensive Assessment',
            style: theme.textTheme.titleLarge,
          ),
        ),
        if (showBangla) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            'চার সপ্তাহ শেষের সমন্বিত মূল্যায়ন',
            style: theme.textTheme.titleSmall?.copyWith(
              color: colorScheme.primary,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Covers Weeks 1–4 across all 8 skill categories with new transfer examples.',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: AppSpacing.md),
        PathNodeCard(node: monthlyExam, showBangla: showBangla, onTap: onTap),
      ],
    );
  }
}
