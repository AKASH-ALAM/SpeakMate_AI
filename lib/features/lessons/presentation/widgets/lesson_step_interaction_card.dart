import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speakmate_ai/app/theme/app_spacing.dart';
import 'package:speakmate_ai/core/widgets/sm_selection_card.dart';
import 'package:speakmate_ai/core/widgets/sm_status_chip.dart';
import 'package:speakmate_ai/features/lessons/application/lesson_session_notifier.dart';
import 'package:speakmate_ai/features/lessons/domain/lesson_models.dart';
import 'package:speakmate_ai/features/lessons/presentation/widgets/lesson_voice_recorder_card.dart';
import 'package:speakmate_ai/features/onboarding/domain/learner_preferences.dart';

class LessonStepInteractionCard extends ConsumerWidget {
  const LessonStepInteractionCard({
    super.key,
    required this.step,
    required this.session,
    required this.preferences,
    required this.showBangla,
  });

  final LessonStep step;
  final LessonSessionState session;
  final LearnerPreferences preferences;
  final bool showBangla;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLocked = session.latestEvaluation?.isCorrect ?? false;
    final notifier = ref.read(lessonSessionProvider.notifier);

    return switch (step.interactionType) {
      ExerciseInteractionType.singleChoice => _buildSingleChoice(
        context,
        isLocked: isLocked,
        notifier: notifier,
      ),
      ExerciseInteractionType.textInput => _buildTextInput(
        context,
        isLocked: isLocked,
        notifier: notifier,
      ),
      ExerciseInteractionType.wordOrder => _buildWordOrder(
        context,
        isLocked: isLocked,
        notifier: notifier,
      ),
      ExerciseInteractionType.speakingPrompt => _buildSpeakingPrompt(
        context,
        ref,
        isLocked: isLocked,
        notifier: notifier,
      ),
      ExerciseInteractionType.summaryReview => _buildSummaryPlaceholder(
        context,
      ),
    };
  }

  Widget _buildSingleChoice(
    BuildContext context, {
    required bool isLocked,
    required LessonSessionNotifier notifier,
  }) {
    final theme = Theme.of(context);
    final pronunciationItem = session.currentPronunciationItem(step);
    if (step.hasPronunciationItems && pronunciationItem != null) {
      final isMinimalPair =
          pronunciationItem.kind == LessonPronunciationItemKind.minimalPair;
      final itemLabel = isMinimalPair ? 'Minimal pair' : 'Target sound';
      final options = pronunciationItem.options;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$itemLabel ${session.pronunciationItemIndex + 1} of '
            '${step.pronunciationItems.length}',
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            children: [
              SmStatusChip(
                label: 'Sound focus: ${pronunciationItem.soundFocusEn}',
                variant: SmStatusVariant.current,
                icon: Icons.hearing_outlined,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(pronunciationItem.promptEn, style: theme.textTheme.bodyLarge),
          const SizedBox(height: AppSpacing.sm),
          for (var i = 0; i < options.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.sm),
            SmSelectionCard(
              key: ValueKey<String>(
                'option_${step.id}_${pronunciationItem.id}_$i',
              ),
              title: options[i],
              isSelected: session.selectedOptionIndex == i,
              onTap: isLocked ? null : () => notifier.selectOption(i),
            ),
          ],
          if (pronunciationItem.meaningDifferenceEn != null) ...[
            const SizedBox(height: AppSpacing.md),
            _MeaningDifferenceCard(
              meaningDifferenceEn: pronunciationItem.meaningDifferenceEn!,
              meaningDifferenceBn: pronunciationItem.meaningDifferenceBn,
              showBangla: showBangla,
            ),
          ],
        ],
      );
    }

    final detailQuestion = session.currentDetailQuestion(step);
    final options = detailQuestion?.options ?? step.options;
    if (options.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (step.hasDetailQuestions) ...[
          Text(
            detailQuestion == null
                ? 'Question 1 of ${step.comprehensionQuestionCount} • Main idea'
                : 'Question ${session.listeningQuestionIndex + 1} of '
                      '${step.comprehensionQuestionCount} • Detail',
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          if (detailQuestion != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(detailQuestion.promptEn, style: theme.textTheme.bodyLarge),
          ],
          const SizedBox(height: AppSpacing.sm),
        ],
        for (var i = 0; i < options.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.sm),
          SmSelectionCard(
            key: ValueKey<String>('option_${step.id}_$i'),
            title: options[i],
            isSelected: session.selectedOptionIndex == i,
            onTap: isLocked ? null : () => notifier.selectOption(i),
          ),
        ],
      ],
    );
  }

  Widget _buildTextInput(
    BuildContext context, {
    required bool isLocked,
    required LessonSessionNotifier notifier,
  }) {
    final theme = Theme.of(context);
    final dictationItem = session.currentDictationItem(step);
    if (step.hasDictationItems && dictationItem != null) {
      final isGapFill = dictationItem.kind == LessonDictationItemKind.gapFill;
      final itemLabel = isGapFill ? 'Gap-fill' : 'Dictation';

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$itemLabel ${session.dictationItemIndex + 1} of '
            '${step.dictationItems.length}',
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(dictationItem.promptEn, style: theme.textTheme.bodyLarge),
          const SizedBox(height: AppSpacing.sm),
          TextFormField(
            key: ValueKey<String>('text_input_${step.id}_${dictationItem.id}'),
            initialValue: session.textInput,
            enabled: !isLocked,
            autocorrect: false,
            enableSuggestions: false,
            textInputAction: TextInputAction.done,
            onChanged: notifier.updateTextInput,
            minLines: 1,
            maxLines: 3,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              labelText: isGapFill
                  ? 'Type the missing English words'
                  : 'Type the sentence you hear',
              hintText: isGapFill
                  ? 'Fill in the blank from the clip.'
                  : 'Type all the words in the sentence.',
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Punctuation and capital letters are ignored. Straight or curly '
            'apostrophes are accepted, along with approved wording variants.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          key: ValueKey<String>('text_input_${step.id}'),
          initialValue: session.textInput,
          enabled: !isLocked,
          autocorrect: false,
          enableSuggestions: false,
          textInputAction: TextInputAction.done,
          onChanged: notifier.updateTextInput,
          minLines: 1,
          maxLines: 3,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            labelText: 'Type the missing English phrase',
            hintText: 'e.g. Nice to meet you.',
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Punctuation, capital letters, and straight or curly apostrophes are '
          'accepted as long as the words are correct.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildWordOrder(
    BuildContext context, {
    required bool isLocked,
    required LessonSessionNotifier notifier,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final selectedIndices = session.selectedWordBankIndices;
    final selectedWords = <String>[
      for (final index in selectedIndices)
        if (index >= 0 && index < step.wordBank.length) step.wordBank[index],
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your sentence',
          style: theme.textTheme.labelLarge?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        DecoratedBox(
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(color: colorScheme.outlineVariant),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: selectedWords.isEmpty
                ? Text(
                    'Tap the words below in the order you want to build the reply.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  )
                : Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final index in selectedIndices)
                        if (index >= 0 && index < step.wordBank.length)
                          InputChip(
                            key: ValueKey<String>(
                              'assembled_${step.id}_$index',
                            ),
                            label: Text(step.wordBank[index]),
                            onDeleted: isLocked
                                ? null
                                : () => notifier.toggleWordBankToken(index),
                            deleteButtonTooltipMessage:
                                'Remove ${step.wordBank[index]}',
                          ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Word bank',
          style: theme.textTheme.labelLarge?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            for (var i = 0; i < step.wordBank.length; i++)
              FilterChip(
                key: ValueKey<String>('word_bank_${step.id}_$i'),
                label: Text(step.wordBank[i]),
                selected: selectedIndices.contains(i),
                onSelected: isLocked
                    ? null
                    : (_) => notifier.toggleWordBankToken(i),
              ),
          ],
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: isLocked || selectedIndices.isEmpty
                ? null
                : notifier.clearAssembledWords,
            icon: const Icon(Icons.restart_alt, size: 18),
            label: const Text('Clear words'),
          ),
        ),
      ],
    );
  }

  Widget _buildSpeakingPrompt(
    BuildContext context,
    WidgetRef ref, {
    required bool isLocked,
    required LessonSessionNotifier notifier,
  }) {
    final fallback = step.nonRecordingFallback;
    final nonRecordingMode = session.effectiveNonRecordingMode(preferences);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (fallback != null) ...[
          Card(
            child: SwitchListTile.adaptive(
              value: nonRecordingMode,
              onChanged: isLocked
                  ? null
                  : (value) => notifier.setNonRecordingMode(value),
              title: const Text('Use the non-recording alternative'),
              subtitle: const Text(
                'Switch to a tap-based check if you cannot speak aloud right now. '
                'No microphone permission is needed.',
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (nonRecordingMode && fallback != null)
          _NonRecordingPractice(
            stepId: step.id,
            fallback: fallback,
            selectedOptionIndex: session.selectedOptionIndex,
            isLocked: isLocked,
            showBangla: showBangla,
            onSelected: notifier.selectOption,
          )
        else
          _SpeakingPractice(
            step: step,
            isLocked: isLocked,
            completedSpeakingAloud: session.completedSpeakingAloud,
            currentStage: session.currentSpeakingStage(step),
            stageIndex: session.speakingStageIndex,
            chunkIndex: session.speakingChunkIndex,
            showBangla: showBangla,
            recordVoiceConsent: preferences.recordVoiceConsent,
            onSpokeAloudChanged: notifier.markSpokeAloud,
          ),
      ],
    );
  }

  Widget _buildSummaryPlaceholder(BuildContext context) {
    final takeawayCount = step.keyTakeaways.length;
    return Text(
      takeawayCount == 0
          ? 'Review the lesson notes, then finish the lesson when you are ready.'
          : '$takeawayCount key takeaways are ready for your review.',
    );
  }
}

class _MeaningDifferenceCard extends StatelessWidget {
  const _MeaningDifferenceCard({
    required this.meaningDifferenceEn,
    required this.meaningDifferenceBn,
    required this.showBangla,
  });

  final String meaningDifferenceEn;
  final String? meaningDifferenceBn;
  final bool showBangla;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bn = meaningDifferenceBn;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Meaning difference',
              style: theme.textTheme.labelMedium?.copyWith(
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(meaningDifferenceEn, style: theme.textTheme.bodyMedium),
            if (showBangla && bn != null && bn.trim().isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                bn,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.primary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _NonRecordingPractice extends StatelessWidget {
  const _NonRecordingPractice({
    required this.stepId,
    required this.fallback,
    required this.selectedOptionIndex,
    required this.isLocked,
    required this.showBangla,
    required this.onSelected,
  });

  final String stepId;
  final NonRecordingFallback fallback;
  final int? selectedOptionIndex;
  final bool isLocked;
  final bool showBangla;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(fallback.promptEn, style: theme.textTheme.bodyLarge),
        if (showBangla) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            fallback.promptBn,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        for (var i = 0; i < fallback.options.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.sm),
          SmSelectionCard(
            key: ValueKey<String>('fallback_option_${stepId}_$i'),
            title: fallback.options[i],
            isSelected: selectedOptionIndex == i,
            onTap: isLocked ? null : () => onSelected(i),
          ),
        ],
      ],
    );
  }
}

class _SpeakingPractice extends StatelessWidget {
  const _SpeakingPractice({
    required this.step,
    required this.isLocked,
    required this.completedSpeakingAloud,
    required this.currentStage,
    required this.stageIndex,
    required this.chunkIndex,
    required this.showBangla,
    required this.recordVoiceConsent,
    required this.onSpokeAloudChanged,
  });

  final LessonStep step;
  final bool isLocked;
  final bool completedSpeakingAloud;
  final LessonSpeakingStage? currentStage;
  final int stageIndex;
  final int chunkIndex;
  final bool showBangla;
  final bool recordVoiceConsent;
  final ValueChanged<bool> onSpokeAloudChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final roleplay = step.roleplayScenario;
    final stage = currentStage;
    final isListenOnlyStage = stage?.kind == LessonSpeakingStageKind.listen;
    final showRecorder = recordVoiceConsent && !isListenOnlyStage && !isLocked;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (step.targetPhraseEn != null) ...[
          DecoratedBox(
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(color: colorScheme.outlineVariant),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Target phrase',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    step.targetPhraseEn!,
                    style: theme.textTheme.titleMedium,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (stage != null) ...[
          _GuidedSpeakingStageCard(
            step: step,
            stage: stage,
            stageIndex: stageIndex,
            chunkIndex: chunkIndex,
            showBangla: showBangla,
          ),
          const SizedBox(height: AppSpacing.md),
        ] else if (step.practiceChunks.isNotEmpty) ...[
          Text(
            'Chunk-by-chunk practice',
            style: theme.textTheme.labelLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              for (final chunk in step.practiceChunks)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs + 2,
                    ),
                    child: Text(chunk, style: theme.textTheme.bodyMedium),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (roleplay != null) ...[
          _RoleplayBrief(roleplay: roleplay, showBangla: showBangla),
          const SizedBox(height: AppSpacing.md),
        ],
        if (showRecorder) ...[
          LessonVoiceRecorderCard(
            key: ValueKey<String>(
              'voice_recorder_${step.id}_${stage?.id ?? 'legacy'}_'
              '${stageIndex}_$chunkIndex',
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        Card(
          child: CheckboxListTile.adaptive(
            key: ValueKey<String>('speaking_confirm_${step.id}'),
            value: completedSpeakingAloud,
            onChanged: isLocked
                ? null
                : (value) => onSpokeAloudChanged(value ?? false),
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              stage == null
                  ? 'I said this aloud'
                  : _speakingConfirmationLabel(stage.kind),
            ),
            subtitle: Text(
              showRecorder
                  ? 'Self-check only. The optional recording above stays on '
                        'this device and is never uploaded.'
                  : 'Self-check only. No voice recording is on for this '
                        'activity.',
            ),
          ),
        ),
      ],
    );
  }
}

String _speakingConfirmationLabel(LessonSpeakingStageKind kind) {
  return switch (kind) {
    LessonSpeakingStageKind.slowAndClear =>
      'I said the line slowly and clearly',
    LessonSpeakingStageKind.naturalSpeed =>
      'I said the line at a natural speed',
    LessonSpeakingStageKind.listen => 'I listened and understood the exchange',
    LessonSpeakingStageKind.chunkPractice => 'I said this chunk aloud',
    LessonSpeakingStageKind.shadowAlong => 'I shadowed the model',
  };
}

class _GuidedSpeakingStageCard extends StatelessWidget {
  const _GuidedSpeakingStageCard({
    required this.step,
    required this.stage,
    required this.stageIndex,
    required this.chunkIndex,
    required this.showBangla,
  });

  final LessonStep step;
  final LessonSpeakingStage stage;
  final int stageIndex;
  final int chunkIndex;
  final bool showBangla;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final stageCount = step.speakingStages.length;
    final isTwister = step.stepType == LessonStepType.tongueTwister;
    final progressLabel = isTwister
        ? 'Round ${stageIndex + 1} of $stageCount'
        : 'Stage ${stageIndex + 1} of $stageCount';
    final chunks = step.practiceChunks;
    final isChunkStage =
        stage.kind == LessonSpeakingStageKind.chunkPractice &&
        chunks.isNotEmpty;
    final safeChunkIndex = isChunkStage
        ? chunkIndex.clamp(0, chunks.length - 1)
        : 0;
    final focusEn = stage.focusEn;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              progressLabel,
              style: theme.textTheme.labelMedium?.copyWith(
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(stage.titleEn, style: theme.textTheme.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            Text(stage.instructionEn, style: theme.textTheme.bodyMedium),
            if (showBangla) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                stage.instructionBn,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.primary,
                ),
              ),
            ],
            if (focusEn != null && focusEn.trim().isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colorScheme.secondaryContainer.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ExcludeSemantics(
                        child: Icon(
                          Icons.lightbulb_outline,
                          size: 18,
                          color: colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(focusEn, style: theme.textTheme.bodySmall),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            if (isChunkStage) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Chunk ${safeChunkIndex + 1} of ${chunks.length}',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              for (var i = 0; i < chunks.length; i++) ...[
                if (i > 0) const SizedBox(height: AppSpacing.xs),
                _ShadowingChunkRow(
                  key: ValueKey<String>('speaking_chunk_${step.id}_$i'),
                  text: chunks[i],
                  isCurrent: i == safeChunkIndex,
                  isCompleted: i < safeChunkIndex,
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _ShadowingChunkRow extends StatelessWidget {
  const _ShadowingChunkRow({
    super.key,
    required this.text,
    required this.isCurrent,
    required this.isCompleted,
  });

  final String text;
  final bool isCurrent;
  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final backgroundColor = isCurrent
        ? colorScheme.primaryContainer
        : isCompleted
        ? colorScheme.surfaceContainerHighest
        : colorScheme.surface;
    final textColor = isCurrent
        ? colorScheme.onPrimaryContainer
        : colorScheme.onSurface;
    final icon = isCompleted
        ? Icons.check_circle
        : isCurrent
        ? Icons.play_circle_outline
        : Icons.circle_outlined;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(
          color: isCurrent ? colorScheme.primary : colorScheme.outlineVariant,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: Icon(
                icon,
                size: 18,
                color: isCurrent
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                text,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: textColor,
                  fontWeight: isCurrent ? FontWeight.w600 : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoleplayBrief extends StatelessWidget {
  const _RoleplayBrief({required this.roleplay, required this.showBangla});

  final RoleplayScenario roleplay;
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
                    Icons.group_outlined,
                    size: 20,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Roleplay brief',
                    style: theme.textTheme.titleSmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(roleplay.settingEn, style: theme.textTheme.bodyMedium),
            if (showBangla) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                roleplay.settingBn,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.primary,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Tutor role: ${roleplay.tutorRole}',
              style: theme.textTheme.labelMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(roleplay.learnerGoalEn, style: theme.textTheme.bodyMedium),
            if (showBangla) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                roleplay.learnerGoalBn,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.primary,
                ),
              ),
            ],
            if (roleplay.sampleTurns.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                'Sample turns',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              for (final turn in roleplay.sampleTurns) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        turn.speaker,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colorScheme.primary,
                        ),
                      ),
                      Text(
                        '"${turn.english}"',
                        style: theme.textTheme.bodyMedium,
                      ),
                      if (showBangla)
                        Text(
                          turn.banglaHint,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.primary,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
