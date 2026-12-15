import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speakmate_ai/app/theme/app_spacing.dart';
import 'package:speakmate_ai/core/widgets/sm_button.dart';
import 'package:speakmate_ai/features/lessons/application/lesson_providers.dart';
import 'package:speakmate_ai/features/lessons/application/lesson_session_notifier.dart';
import 'package:speakmate_ai/features/lessons/domain/lesson_answer_evaluator.dart';
import 'package:speakmate_ai/features/lessons/domain/lesson_models.dart';
import 'package:speakmate_ai/features/lessons/presentation/widgets/lesson_audio_script_card.dart';
import 'package:speakmate_ai/features/lessons/presentation/widgets/lesson_completion_view.dart';
import 'package:speakmate_ai/features/lessons/presentation/widgets/lesson_feedback_banner.dart';
import 'package:speakmate_ai/features/lessons/presentation/widgets/lesson_player_sections.dart';
import 'package:speakmate_ai/features/lessons/presentation/widgets/lesson_step_interaction_card.dart';
import 'package:speakmate_ai/features/onboarding/application/onboarding_providers.dart';
import 'package:speakmate_ai/features/onboarding/domain/learner_preferences.dart';

class LessonPlayerScreen extends ConsumerWidget {
  const LessonPlayerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferences =
        ref.watch(learnerPreferencesProvider).asData?.value ??
        LearnerPreferences.defaults;
    final lessonState = ref.watch(publishedLessonProvider(kStarterLessonId));
    final session = ref.watch(lessonSessionProvider);

    return SafeArea(
      child: lessonState.when(
        loading: () => const _LessonLoadingView(),
        error: (_, _) => _LessonErrorView(
          onRetry: () =>
              ref.invalidate(publishedLessonProvider(kStarterLessonId)),
        ),
        data: (pack) {
          if (pack.steps.isEmpty) {
            return _LessonErrorView(
              onRetry: () =>
                  ref.invalidate(publishedLessonProvider(kStarterLessonId)),
            );
          }
          if (session.isLessonCompleted) {
            return LessonCompletionView(
              pack: pack,
              preferences: preferences,
              session: session,
            );
          }
          return _LessonSessionView(
            pack: pack,
            preferences: preferences,
            session: session,
          );
        },
      ),
    );
  }
}

class _LessonLoadingView extends StatelessWidget {
  const _LessonLoadingView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              label: 'Loading the Day 1 lesson',
              child: const CircularProgressIndicator(),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Loading your Day 1 lesson...',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _LessonErrorView extends StatelessWidget {
  const _LessonErrorView({required this.onRetry});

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
                    'Could not load the Day 1 lesson.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'The bundled lesson pack could not be opened. Please try again.',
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

class _LessonSessionView extends ConsumerWidget {
  const _LessonSessionView({
    required this.pack,
    required this.preferences,
    required this.session,
  });

  final LessonPack pack;
  final LearnerPreferences preferences;
  final LessonSessionState session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showBangla = preferences.banglaExplanationsEnabled;
    final stepIndex = session.currentStepIndex.clamp(0, pack.steps.length - 1);
    final step = pack.steps[stepIndex];
    final isFirstStep = stepIndex == 0;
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
                isLessonCompleted: false,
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
              if (isFirstStep) ...[
                const SizedBox(height: AppSpacing.md),
                LessonGoalCard(pack: pack, showBangla: showBangla),
              ],
              const SizedBox(height: AppSpacing.xl),
              LessonStepHeader(
                step: step,
                stepNumber: stepIndex + 1,
                totalSteps: pack.steps.length,
                showBangla: showBangla,
              ),
              if (step.audioAssetId != null) ...[
                const SizedBox(height: AppSpacing.md),
                LessonAudioScriptCard(
                  key: ValueKey<String>('audio_${step.id}'),
                  pack: pack,
                  step: step,
                  transcriptRevealed: session.transcriptRevealed,
                  showBangla: showBangla,
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              LessonStepInteractionCard(
                key: ValueKey<String>('interaction_${step.id}'),
                step: step,
                session: session,
                preferences: preferences,
                showBangla: showBangla,
              ),
              if (session.latestEvaluation != null) ...[
                const SizedBox(height: AppSpacing.md),
                LessonFeedbackBanner(
                  evaluation: session.latestEvaluation!,
                  showBangla: showBangla,
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              _LessonActionBar(
                pack: pack,
                step: step,
                session: session,
                preferences: preferences,
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }
}

class _LessonActionBar extends ConsumerWidget {
  const _LessonActionBar({
    required this.pack,
    required this.step,
    required this.session,
    required this.preferences,
  });

  final LessonPack pack;
  final LessonStep step;
  final LessonSessionState session;
  final LearnerPreferences preferences;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(lessonSessionProvider.notifier);
    final evaluation = session.latestEvaluation;
    final hasPrevious = session.currentStepIndex > 0;
    final isSummaryStep =
        step.interactionType == ExerciseInteractionType.summaryReview;
    final hasMoreQuestions = session.hasMoreComprehensionQuestions(step);
    final hasMoreDictationItems = session.hasMoreDictationItems(step);
    final hasMorePronunciationItems = session.hasMorePronunciationItems(step);
    final currentSpeakingStage = session.currentSpeakingStage(step);
    final guidedSpeakingActive =
        currentSpeakingStage != null &&
        !session.effectiveNonRecordingMode(preferences);
    final atFinalSpeakingCheck = session.isAtFinalSpeakingCheck(step);
    final hasMoreSpeakingChunks = session.hasMoreSpeakingChunks(step);
    final submission = session.buildSubmission(preferences, step);
    final canSubmit = LessonAnswerEvaluator.canSubmit(step, submission);

    final Widget? secondary;
    final Widget primary;

    if (isSummaryStep && evaluation == null) {
      secondary = hasPrevious
          ? SmSecondaryButton(
              label: 'Previous Step',
              icon: Icons.arrow_back,
              onPressed: notifier.goToPreviousStep,
            )
          : null;
      primary = SmPrimaryButton(
        label: 'Finish Lesson',
        icon: Icons.check_circle_outline,
        onPressed: () => notifier.advanceToNextStep(pack),
      );
    } else if (evaluation == null) {
      secondary = hasPrevious
          ? SmSecondaryButton(
              label: 'Previous Step',
              icon: Icons.arrow_back,
              onPressed: notifier.goToPreviousStep,
            )
          : null;
      if (guidedSpeakingActive && !atFinalSpeakingCheck) {
        final isChunkStep =
            currentSpeakingStage.kind == LessonSpeakingStageKind.chunkPractice;
        final label = isChunkStep && hasMoreSpeakingChunks
            ? 'Next Chunk'
            : step.stepType == LessonStepType.tongueTwister
            ? 'Next Round'
            : 'Next Stage';
        primary = SmPrimaryButton(
          label: label,
          icon: Icons.arrow_forward,
          onPressed: session.completedSpeakingAloud
              ? (isChunkStep && hasMoreSpeakingChunks
                    ? () => notifier.advanceToNextSpeakingChunk(step)
                    : () => notifier.advanceToNextSpeakingStage(step))
              : null,
        );
      } else {
        primary = SmPrimaryButton(
          label: 'Check Answer',
          icon: Icons.fact_check_outlined,
          onPressed: canSubmit
              ? () => notifier.checkCurrentStep(step, preferences: preferences)
              : null,
        );
      }
    } else if (evaluation.isCorrect) {
      secondary = hasPrevious
          ? SmSecondaryButton(
              label: 'Previous Step',
              icon: Icons.arrow_back,
              onPressed: notifier.goToPreviousStep,
            )
          : null;
      primary = SmPrimaryButton(
        label: hasMoreQuestions
            ? 'Next Question'
            : hasMoreDictationItems || hasMorePronunciationItems
            ? 'Next Item'
            : 'Next Step',
        icon: Icons.arrow_forward,
        onPressed: hasMoreQuestions
            ? () => notifier.advanceToNextListeningQuestion(step)
            : hasMoreDictationItems
            ? () => notifier.advanceToNextDictationItem(step)
            : hasMorePronunciationItems
            ? () => notifier.advanceToNextPronunciationItem(step)
            : () => notifier.advanceToNextStep(pack),
      );
    } else {
      secondary = SmSecondaryButton(
        label: 'Continue Anyway',
        icon: Icons.skip_next_outlined,
        onPressed: () => notifier.advanceToNextStep(pack),
      );
      primary = SmPrimaryButton(
        label: 'Try Again',
        icon: Icons.refresh,
        onPressed: notifier.retryCurrentStep,
      );
    }

    final showSubmitHint = evaluation == null && !isSummaryStep && !canSubmit;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showSubmitHint) ...[
          Text(
            _submitHint(step, session, preferences),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        LayoutBuilder(
          builder: (context, constraints) {
            final isCompactLayout =
                constraints.maxWidth < 360 ||
                MediaQuery.textScalerOf(context).scale(14) > 20;

            if (isCompactLayout) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  primary,
                  if (secondary != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    secondary,
                  ],
                ],
              );
            }

            if (secondary == null) {
              return primary;
            }

            return Row(
              children: [
                Expanded(child: secondary),
                const SizedBox(width: AppSpacing.md),
                Expanded(flex: 2, child: primary),
              ],
            );
          },
        ),
      ],
    );
  }
}

String _submitHint(
  LessonStep step,
  LessonSessionState session,
  LearnerPreferences preferences,
) {
  return switch (step.interactionType) {
    ExerciseInteractionType.singleChoice =>
      'Choose one option to check your answer.',
    ExerciseInteractionType.textInput => _textInputSubmitHint(
      session.currentDictationItem(step),
    ),
    ExerciseInteractionType.wordOrder =>
      'Build your sentence from the word bank first.',
    ExerciseInteractionType.speakingPrompt => _speakingSubmitHint(
      step,
      session,
      preferences,
    ),
    ExerciseInteractionType.summaryReview => 'Finish the lesson when ready.',
  };
}

String _speakingSubmitHint(
  LessonStep step,
  LessonSessionState session,
  LearnerPreferences preferences,
) {
  if (session.effectiveNonRecordingMode(preferences)) {
    return 'Choose the most natural response to check your answer.';
  }
  final stage = session.currentSpeakingStage(step);
  if (stage != null) {
    if (!session.isAtFinalSpeakingCheck(step)) {
      if (stage.kind == LessonSpeakingStageKind.chunkPractice &&
          session.hasMoreSpeakingChunks(step)) {
        return 'Say the highlighted chunk, then tick the box to continue.';
      }
      return 'Practise this stage, then tick the box to continue.';
    }
    return 'Tick the self-check box after practising to check your answer.';
  }
  return 'Tick "I said this aloud" after practising to check your answer.';
}

String _textInputSubmitHint(LessonDictationItem? item) {
  if (item == null) {
    return 'Type the missing phrase to check your answer.';
  }
  return item.kind == LessonDictationItemKind.gapFill
      ? 'Type the missing words to check your answer.'
      : 'Type the sentence you hear to check your answer.';
}
