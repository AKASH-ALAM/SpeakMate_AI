import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speakmate_ai/features/lessons/domain/lesson_answer_evaluator.dart';
import 'package:speakmate_ai/features/lessons/domain/lesson_models.dart';
import 'package:speakmate_ai/features/onboarding/domain/learner_preferences.dart';

const String kStarterLessonId = 'a1_w1_d1';

@immutable
class StepAttemptRecord {
  const StepAttemptRecord({
    required this.stepId,
    required this.stepTitleEn,
    required this.skill,
    required this.correctOnFirstAttempt,
    required this.attemptsCount,
    required this.completedViaNonRecording,
  });

  final String stepId;
  final String stepTitleEn;
  final LessonSkillCategory skill;
  final bool correctOnFirstAttempt;
  final int attemptsCount;
  final bool completedViaNonRecording;
}

@immutable
class LessonSessionState {
  const LessonSessionState({
    this.lessonId = kStarterLessonId,
    this.requestedPreviewNodeId,
    this.currentStepIndex = 0,
    this.selectedOptionIndex,
    this.textInput = '',
    this.selectedWordBankIndices = const <int>[],
    this.completedSpeakingAloud = false,
    this.nonRecordingOverride,
    this.latestEvaluation,
    this.transcriptRevealed = false,
    this.stepRecords = const <String, StepAttemptRecord>{},
    this.isLessonCompleted = false,
  });

  final String lessonId;
  final String? requestedPreviewNodeId;
  final int currentStepIndex;
  final int? selectedOptionIndex;
  final String textInput;
  final List<int> selectedWordBankIndices;
  final bool completedSpeakingAloud;
  final bool? nonRecordingOverride;
  final StepEvaluationResult? latestEvaluation;
  final bool transcriptRevealed;
  final Map<String, StepAttemptRecord> stepRecords;
  final bool isLessonCompleted;

  bool effectiveNonRecordingMode(LearnerPreferences preferences) =>
      nonRecordingOverride ?? preferences.preferNonRecordingMode;

  StepSubmission buildSubmission(
    LearnerPreferences preferences,
    LessonStep step,
  ) {
    final assembledWords = <String>[
      for (final index in selectedWordBankIndices)
        if (index >= 0 && index < step.wordBank.length) step.wordBank[index],
    ];
    return StepSubmission(
      selectedOptionIndex: selectedOptionIndex,
      textResponse: textInput,
      assembledWords: assembledWords,
      completedSpeakingAloud: completedSpeakingAloud,
      useNonRecordingFallback: effectiveNonRecordingMode(preferences),
    );
  }

  int get firstTryCorrectCount => stepRecords.values
      .where((record) => record.correctOnFirstAttempt)
      .length;

  List<StepAttemptRecord> get reviewRecommendedRecords => <StepAttemptRecord>[
    for (final record in stepRecords.values)
      if (!record.correctOnFirstAttempt) record,
  ];

  LessonSessionState copyWith({
    String? lessonId,
    String? requestedPreviewNodeId,
    bool clearRequestedPreviewNodeId = false,
    int? currentStepIndex,
    int? selectedOptionIndex,
    bool clearSelectedOptionIndex = false,
    String? textInput,
    List<int>? selectedWordBankIndices,
    bool? completedSpeakingAloud,
    bool? nonRecordingOverride,
    bool clearNonRecordingOverride = false,
    StepEvaluationResult? latestEvaluation,
    bool clearLatestEvaluation = false,
    bool? transcriptRevealed,
    Map<String, StepAttemptRecord>? stepRecords,
    bool? isLessonCompleted,
  }) {
    return LessonSessionState(
      lessonId: lessonId ?? this.lessonId,
      requestedPreviewNodeId: clearRequestedPreviewNodeId
          ? null
          : (requestedPreviewNodeId ?? this.requestedPreviewNodeId),
      currentStepIndex: currentStepIndex ?? this.currentStepIndex,
      selectedOptionIndex: clearSelectedOptionIndex
          ? null
          : (selectedOptionIndex ?? this.selectedOptionIndex),
      textInput: textInput ?? this.textInput,
      selectedWordBankIndices:
          selectedWordBankIndices ?? this.selectedWordBankIndices,
      completedSpeakingAloud:
          completedSpeakingAloud ?? this.completedSpeakingAloud,
      nonRecordingOverride: clearNonRecordingOverride
          ? null
          : (nonRecordingOverride ?? this.nonRecordingOverride),
      latestEvaluation: clearLatestEvaluation
          ? null
          : (latestEvaluation ?? this.latestEvaluation),
      transcriptRevealed: transcriptRevealed ?? this.transcriptRevealed,
      stepRecords: stepRecords ?? this.stepRecords,
      isLessonCompleted: isLessonCompleted ?? this.isLessonCompleted,
    );
  }
}

class LessonSessionNotifier extends Notifier<LessonSessionState> {
  @override
  LessonSessionState build() => const LessonSessionState();

  void openLessonFromCourseNode(String nodeId) {
    if (nodeId == kStarterLessonId) {
      state = state.copyWith(
        lessonId: kStarterLessonId,
        clearRequestedPreviewNodeId: true,
      );
      return;
    }
    state = state.copyWith(
      lessonId: kStarterLessonId,
      requestedPreviewNodeId: nodeId,
    );
  }

  void dismissPreviewNotice() {
    state = state.copyWith(clearRequestedPreviewNodeId: true);
  }

  void selectOption(int index) {
    state = state.copyWith(
      selectedOptionIndex: index,
      clearLatestEvaluation: true,
    );
  }

  void updateTextInput(String value) {
    state = state.copyWith(textInput: value, clearLatestEvaluation: true);
  }

  void toggleWordBankToken(int bankIndex) {
    final nextIndices = List<int>.from(state.selectedWordBankIndices);
    if (nextIndices.contains(bankIndex)) {
      nextIndices.remove(bankIndex);
    } else {
      nextIndices.add(bankIndex);
    }
    state = state.copyWith(
      selectedWordBankIndices: List<int>.unmodifiable(nextIndices),
      clearLatestEvaluation: true,
    );
  }

  void clearAssembledWords() {
    state = state.copyWith(
      selectedWordBankIndices: const <int>[],
      clearLatestEvaluation: true,
    );
  }

  void markSpokeAloud(bool value) {
    state = state.copyWith(
      completedSpeakingAloud: value,
      clearLatestEvaluation: true,
    );
  }

  void setNonRecordingMode(bool enabled) {
    state = state.copyWith(
      nonRecordingOverride: enabled,
      clearSelectedOptionIndex: true,
      completedSpeakingAloud: false,
      clearLatestEvaluation: true,
    );
  }

  void checkCurrentStep(
    LessonStep step, {
    required LearnerPreferences preferences,
  }) {
    final submission = state.buildSubmission(preferences, step);
    if (!LessonAnswerEvaluator.canSubmit(step, submission)) {
      return;
    }

    final evaluation = LessonAnswerEvaluator.evaluate(step, submission);
    final updatedRecords = Map<String, StepAttemptRecord>.from(
      state.stepRecords,
    );
    final existing = updatedRecords[step.id];

    if (existing == null) {
      updatedRecords[step.id] = StepAttemptRecord(
        stepId: step.id,
        stepTitleEn: step.titleEn,
        skill: step.skill,
        correctOnFirstAttempt: evaluation.isCorrect,
        attemptsCount: 1,
        completedViaNonRecording:
            step.stepType.isSpeakingActivity &&
            submission.useNonRecordingFallback,
      );
    } else {
      updatedRecords[step.id] = StepAttemptRecord(
        stepId: existing.stepId,
        stepTitleEn: existing.stepTitleEn,
        skill: existing.skill,
        correctOnFirstAttempt: existing.correctOnFirstAttempt,
        attemptsCount: existing.attemptsCount + 1,
        completedViaNonRecording:
            step.stepType.isSpeakingActivity &&
            submission.useNonRecordingFallback,
      );
    }

    state = state.copyWith(
      latestEvaluation: evaluation,
      transcriptRevealed: true,
      stepRecords: Map<String, StepAttemptRecord>.unmodifiable(updatedRecords),
    );
  }

  void retryCurrentStep() {
    state = state.copyWith(clearLatestEvaluation: true);
  }

  void advanceToNextStep(LessonPack pack) {
    if (pack.steps.isEmpty) {
      return;
    }

    final safeIndex = state.currentStepIndex.clamp(0, pack.steps.length - 1);
    final currentStep = pack.steps[safeIndex];
    final updatedRecords = Map<String, StepAttemptRecord>.from(
      state.stepRecords,
    );

    if (currentStep.interactionType == ExerciseInteractionType.summaryReview &&
        !updatedRecords.containsKey(currentStep.id)) {
      updatedRecords[currentStep.id] = StepAttemptRecord(
        stepId: currentStep.id,
        stepTitleEn: currentStep.titleEn,
        skill: currentStep.skill,
        correctOnFirstAttempt: true,
        attemptsCount: 1,
        completedViaNonRecording: false,
      );
    }

    if (safeIndex + 1 >= pack.steps.length) {
      state = state.copyWith(
        stepRecords: Map<String, StepAttemptRecord>.unmodifiable(
          updatedRecords,
        ),
        isLessonCompleted: true,
        clearLatestEvaluation: true,
      );
      return;
    }

    state = state.copyWith(
      currentStepIndex: safeIndex + 1,
      stepRecords: Map<String, StepAttemptRecord>.unmodifiable(updatedRecords),
      clearSelectedOptionIndex: true,
      textInput: '',
      selectedWordBankIndices: const <int>[],
      completedSpeakingAloud: false,
      clearNonRecordingOverride: true,
      clearLatestEvaluation: true,
      transcriptRevealed: false,
    );
  }

  void goToPreviousStep() {
    if (state.currentStepIndex <= 0 || state.isLessonCompleted) {
      return;
    }
    state = state.copyWith(
      currentStepIndex: state.currentStepIndex - 1,
      clearSelectedOptionIndex: true,
      textInput: '',
      selectedWordBankIndices: const <int>[],
      completedSpeakingAloud: false,
      clearNonRecordingOverride: true,
      clearLatestEvaluation: true,
      transcriptRevealed: false,
    );
  }

  void restartLesson() {
    state = LessonSessionState(
      lessonId: state.lessonId,
      requestedPreviewNodeId: state.requestedPreviewNodeId,
    );
  }
}

final lessonSessionProvider =
    NotifierProvider<LessonSessionNotifier, LessonSessionState>(
      LessonSessionNotifier.new,
    );
