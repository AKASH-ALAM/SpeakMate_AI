import 'package:flutter/foundation.dart';
import 'package:speakmate_ai/features/lessons/domain/lesson_models.dart';

@immutable
class StepSubmission {
  const StepSubmission({
    this.selectedOptionIndex,
    this.textResponse = '',
    this.assembledWords = const <String>[],
    this.completedSpeakingAloud = false,
    this.useNonRecordingFallback = false,
  });

  final int? selectedOptionIndex;
  final String textResponse;
  final List<String> assembledWords;
  final bool completedSpeakingAloud;
  final bool useNonRecordingFallback;
}

@immutable
class StepEvaluationResult {
  const StepEvaluationResult({
    required this.isCorrect,
    required this.headlineEn,
    required this.feedbackEn,
    required this.feedbackBn,
    this.expectedAnswerDisplay,
  });

  final bool isCorrect;
  final String headlineEn;
  final String feedbackEn;
  final String feedbackBn;
  final String? expectedAnswerDisplay;
}

abstract final class LessonAnswerEvaluator {
  static String normalizeText(String raw) {
    final normalizedQuotes = raw
        .replaceAll('\u2019', "'")
        .replaceAll('\u2018', "'")
        .replaceAll('\u201C', '"')
        .replaceAll('\u201D', '"');
    final collapsed = normalizedQuotes.trim().replaceAll(RegExp(r'\s+'), ' ');
    final stripped = collapsed.replaceAll(RegExp(r'^[.,!?;:]+|[.,!?;:]+$'), '');
    return stripped.trim().toLowerCase();
  }

  /// Punctuation-insensitive comparison for dictation and gap-fill answers.
  /// Case, spacing, commas/periods, and straight vs curly apostrophes are
  /// ignored so beginning learners can focus on hearing the words.
  static String normalizeDictationText(String raw) {
    final normalizedQuotes = raw
        .replaceAll('\u2019', "'")
        .replaceAll('\u2018', "'")
        .replaceAll('\u201C', '"')
        .replaceAll('\u201D', '"');
    final withoutPunctuation = normalizedQuotes.replaceAll(
      RegExp(r'[.,!?;:"]'),
      ' ',
    );
    return withoutPunctuation
        .trim()
        .replaceAll(RegExp(r'\s+'), ' ')
        .toLowerCase();
  }

  static bool canSubmit(LessonStep step, StepSubmission submission) {
    return switch (step.interactionType) {
      ExerciseInteractionType.singleChoice =>
        submission.selectedOptionIndex != null,
      ExerciseInteractionType.textInput =>
        submission.textResponse.trim().isNotEmpty,
      ExerciseInteractionType.wordOrder => submission.assembledWords.isNotEmpty,
      ExerciseInteractionType.speakingPrompt =>
        submission.useNonRecordingFallback
            ? submission.selectedOptionIndex != null
            : submission.completedSpeakingAloud,
      ExerciseInteractionType.summaryReview => true,
    };
  }

  static StepEvaluationResult evaluate(
    LessonStep step,
    StepSubmission submission,
  ) {
    return switch (step.interactionType) {
      ExerciseInteractionType.singleChoice => _evaluateSingleChoice(
        step,
        submission,
      ),
      ExerciseInteractionType.textInput => _evaluateTextAnswer(
        step,
        submission.textResponse,
      ),
      ExerciseInteractionType.wordOrder => _evaluateTextAnswer(
        step,
        submission.assembledWords.join(' '),
      ),
      ExerciseInteractionType.speakingPrompt => _evaluateSpeakingPrompt(
        step,
        submission,
      ),
      ExerciseInteractionType.summaryReview => StepEvaluationResult(
        isCorrect: true,
        headlineEn: 'Lesson complete!',
        feedbackEn: step.feedbackOnSuccessEn,
        feedbackBn: step.feedbackOnSuccessBn,
      ),
    };
  }

  /// Evaluates a detail question that follows the main-idea check.
  static StepEvaluationResult evaluateListeningDetailQuestion(
    LessonListeningQuestion question,
    int? selectedOptionIndex,
  ) {
    if (selectedOptionIndex == question.correctOptionIndex) {
      return StepEvaluationResult(
        isCorrect: true,
        headlineEn: 'Nicely done!',
        feedbackEn: question.feedbackOnSuccessEn,
        feedbackBn: question.feedbackOnSuccessBn,
      );
    }

    return StepEvaluationResult(
      isCorrect: false,
      headlineEn: 'Not quite — listen again',
      feedbackEn:
          'Replay the clip, compare the supporting details, and try again, or '
          'continue when ready.',
      feedbackBn: question.explanationBn,
      expectedAnswerDisplay: question.correctOptionText,
    );
  }

  /// Evaluates a full-sentence dictation or gap-fill item.
  static StepEvaluationResult evaluateDictationItem(
    LessonDictationItem item,
    String learnerResponse,
  ) {
    final normalizedLearner = normalizeDictationText(learnerResponse);
    final acceptedNormalized = <String>{
      normalizeDictationText(item.canonicalAnswer),
      for (final variant in item.acceptedVariants)
        normalizeDictationText(variant),
    };

    if (normalizedLearner.isNotEmpty &&
        acceptedNormalized.contains(normalizedLearner)) {
      return StepEvaluationResult(
        isCorrect: true,
        headlineEn: 'Nicely done!',
        feedbackEn: item.feedbackOnSuccessEn,
        feedbackBn: item.feedbackOnSuccessBn,
      );
    }

    return StepEvaluationResult(
      isCorrect: false,
      headlineEn: 'Almost there — check the exact wording',
      feedbackEn:
          'Listen to the clip again, check the missing words, and try once more.',
      feedbackBn: item.explanationBn,
      expectedAnswerDisplay: item.canonicalAnswer,
    );
  }

  /// Evaluates a target-sound or minimal-pair check inside a pronunciation lab.
  static StepEvaluationResult evaluatePronunciationItem(
    LessonPronunciationItem item,
    int? selectedOptionIndex,
  ) {
    if (selectedOptionIndex == item.correctOptionIndex) {
      return StepEvaluationResult(
        isCorrect: true,
        headlineEn: 'Nicely done!',
        feedbackEn: item.feedbackOnSuccessEn,
        feedbackBn: item.feedbackOnSuccessBn,
      );
    }

    return StepEvaluationResult(
      isCorrect: false,
      headlineEn: 'Not quite — listen for the sound contrast',
      feedbackEn:
          'Replay the clip, focus on the target sound, and try once more.',
      feedbackBn: item.explanationBn,
      expectedAnswerDisplay: item.correctOptionText,
    );
  }

  static StepEvaluationResult _evaluateSingleChoice(
    LessonStep step,
    StepSubmission submission,
  ) {
    final expectedIndex = step.correctOptionIndex;
    final isCorrect =
        expectedIndex != null &&
        submission.selectedOptionIndex == expectedIndex;
    if (isCorrect) {
      return StepEvaluationResult(
        isCorrect: true,
        headlineEn: 'Nicely done!',
        feedbackEn: step.feedbackOnSuccessEn,
        feedbackBn: step.feedbackOnSuccessBn,
      );
    }

    final expectedDisplay =
        (expectedIndex != null &&
            expectedIndex >= 0 &&
            expectedIndex < step.options.length)
        ? step.options[expectedIndex]
        : null;

    return StepEvaluationResult(
      isCorrect: false,
      headlineEn: 'Not quite — review the clue',
      feedbackEn:
          'Compare the situation carefully and try again, or continue when ready.',
      feedbackBn: step.explanationBn,
      expectedAnswerDisplay: expectedDisplay,
    );
  }

  static StepEvaluationResult _evaluateTextAnswer(
    LessonStep step,
    String learnerResponse,
  ) {
    final normalizedLearner = normalizeText(learnerResponse);
    final acceptedNormalized = <String>{
      if (step.canonicalAnswer != null) normalizeText(step.canonicalAnswer!),
      for (final variant in step.acceptedVariants) normalizeText(variant),
    };

    if (normalizedLearner.isNotEmpty &&
        acceptedNormalized.contains(normalizedLearner)) {
      return StepEvaluationResult(
        isCorrect: true,
        headlineEn: 'Nicely done!',
        feedbackEn: step.feedbackOnSuccessEn,
        feedbackBn: step.feedbackOnSuccessBn,
      );
    }

    return StepEvaluationResult(
      isCorrect: false,
      headlineEn: 'Almost there — check the exact wording',
      feedbackEn:
          'Check the suggested phrase below and try once more to lock in the pattern.',
      feedbackBn: step.explanationBn,
      expectedAnswerDisplay: step.canonicalAnswer,
    );
  }

  static StepEvaluationResult _evaluateSpeakingPrompt(
    LessonStep step,
    StepSubmission submission,
  ) {
    if (submission.useNonRecordingFallback) {
      final fallback = step.nonRecordingFallback;
      if (fallback == null) {
        return StepEvaluationResult(
          isCorrect: true,
          headlineEn: 'Practice completed',
          feedbackEn: step.feedbackOnSuccessEn,
          feedbackBn: step.feedbackOnSuccessBn,
        );
      }

      final isCorrect =
          submission.selectedOptionIndex == fallback.correctOptionIndex;
      if (isCorrect) {
        return StepEvaluationResult(
          isCorrect: true,
          headlineEn: 'Nicely done!',
          feedbackEn: step.feedbackOnSuccessEn,
          feedbackBn: fallback.explanationBn,
        );
      }

      return StepEvaluationResult(
        isCorrect: false,
        headlineEn: 'Not quite — check the tap tip',
        feedbackEn:
            'Review the explanation below and try again, or continue when ready.',
        feedbackBn: fallback.explanationBn,
        expectedAnswerDisplay: fallback.options[fallback.correctOptionIndex],
      );
    }

    return StepEvaluationResult(
      isCorrect: true,
      headlineEn: 'Speaking practice logged',
      feedbackEn:
          '${step.feedbackOnSuccessEn} (Self-practice check — live audio & speech estimates remain opt-in.)',
      feedbackBn: step.feedbackOnSuccessBn,
    );
  }
}
