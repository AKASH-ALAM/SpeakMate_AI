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
    this.listeningQuestionIndex = 0,
    this.dictationItemIndex = 0,
    this.pronunciationItemIndex = 0,
    this.speakingStageIndex = 0,
    this.speakingChunkIndex = 0,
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
  final int listeningQuestionIndex;
  final int dictationItemIndex;
  final int pronunciationItemIndex;
  final int speakingStageIndex;
  final int speakingChunkIndex;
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

  /// The detail question currently being asked, or null while the main-idea
  /// question is active.
  LessonListeningQuestion? currentDetailQuestion(LessonStep step) =>
      step.detailQuestionAt(listeningQuestionIndex);

  bool hasMoreComprehensionQuestions(LessonStep step) =>
      step.hasDetailQuestions &&
      listeningQuestionIndex + 1 < step.comprehensionQuestionCount;

  /// The dictation or gap-fill item currently being asked, or null when the
  /// step has no dictation items or the index is out of range.
  LessonDictationItem? currentDictationItem(LessonStep step) =>
      step.dictationItemAt(dictationItemIndex);

  bool hasMoreDictationItems(LessonStep step) =>
      step.hasDictationItems &&
      dictationItemIndex + 1 < step.dictationItems.length;

  /// The target-sound or minimal-pair check currently being asked, or null
  /// when the step has no pronunciation items or the index is out of range.
  LessonPronunciationItem? currentPronunciationItem(LessonStep step) =>
      step.pronunciationItemAt(pronunciationItemIndex);

  bool hasMorePronunciationItems(LessonStep step) =>
      step.hasPronunciationItems &&
      pronunciationItemIndex + 1 < step.pronunciationItems.length;

  /// The guided tongue twister or shadowing stage currently in progress, or
  /// null for legacy speaking steps without stages.
  LessonSpeakingStage? currentSpeakingStage(LessonStep step) =>
      step.speakingStageAt(speakingStageIndex);

  bool hasMoreSpeakingStages(LessonStep step) =>
      step.hasSpeakingStages &&
      speakingStageIndex + 1 < step.speakingStages.length;

  bool hasMoreSpeakingChunks(LessonStep step) {
    final stage = currentSpeakingStage(step);
    if (stage == null || stage.kind != LessonSpeakingStageKind.chunkPractice) {
      return false;
    }
    return speakingChunkIndex + 1 < step.practiceChunks.length;
  }

  /// True when there is no guided stage left to practice or confirm, so the
  /// learner is ready for the final speaking check on this step.
  bool isAtFinalSpeakingCheck(LessonStep step) {
    if (currentSpeakingStage(step) == null) {
      return true;
    }
    return !hasMoreSpeakingStages(step) && !hasMoreSpeakingChunks(step);
  }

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

  int get firstTryCorrectCount =>
      stepRecords.values.where((record) => record.correctOnFirstAttempt).length;

  List<StepAttemptRecord> get reviewRecommendedRecords => <StepAttemptRecord>[
    for (final record in stepRecords.values)
      if (!record.correctOnFirstAttempt) record,
  ];

  LessonSessionState copyWith({
    String? lessonId,
    String? requestedPreviewNodeId,
    bool clearRequestedPreviewNodeId = false,
    int? currentStepIndex,
    int? listeningQuestionIndex,
    int? dictationItemIndex,
    int? pronunciationItemIndex,
    int? speakingStageIndex,
    int? speakingChunkIndex,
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
      listeningQuestionIndex:
          listeningQuestionIndex ?? this.listeningQuestionIndex,
      dictationItemIndex: dictationItemIndex ?? this.dictationItemIndex,
      pronunciationItemIndex:
          pronunciationItemIndex ?? this.pronunciationItemIndex,
      speakingStageIndex: speakingStageIndex ?? this.speakingStageIndex,
      speakingChunkIndex: speakingChunkIndex ?? this.speakingChunkIndex,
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
    if (step.hasSpeakingStages &&
        !state.effectiveNonRecordingMode(preferences) &&
        (state.currentSpeakingStage(step) == null ||
            !state.isAtFinalSpeakingCheck(step))) {
      return;
    }

    final detailQuestion = state.currentDetailQuestion(step);
    final dictationItem = state.currentDictationItem(step);
    final pronunciationItem = state.currentPronunciationItem(step);
    final evaluation = detailQuestion != null
        ? LessonAnswerEvaluator.evaluateListeningDetailQuestion(
            detailQuestion,
            submission.selectedOptionIndex,
          )
        : dictationItem != null
        ? LessonAnswerEvaluator.evaluateDictationItem(
            dictationItem,
            submission.textResponse,
          )
        : pronunciationItem != null
        ? LessonAnswerEvaluator.evaluatePronunciationItem(
            pronunciationItem,
            submission.selectedOptionIndex,
          )
        : LessonAnswerEvaluator.evaluate(step, submission);
    // The transcript stays hidden while more listening or pronunciation checks
    // remain so learners practice discriminating sounds, not reading the script.
    final finishedDetailQuestions =
        !step.hasDetailQuestions ||
        state.listeningQuestionIndex + 1 >= step.comprehensionQuestionCount;
    final finishedDictationItems =
        !step.hasDictationItems ||
        state.dictationItemIndex + 1 >= step.dictationItems.length;
    final finishedPronunciationItems =
        !step.hasPronunciationItems ||
        state.pronunciationItemIndex + 1 >= step.pronunciationItems.length;
    final hasHiddenTranscriptFlow =
        step.stepType.isListeningComprehension ||
        step.hideTranscriptUntilAnswered;
    final revealsTranscript =
        !hasHiddenTranscriptFlow ||
        (finishedDetailQuestions &&
            finishedDictationItems &&
            finishedPronunciationItems);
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
        // A miss on any comprehension question flags the step for review even
        // if the learner answered the main question right the first time.
        correctOnFirstAttempt:
            existing.correctOnFirstAttempt && evaluation.isCorrect,
        attemptsCount: existing.attemptsCount + 1,
        completedViaNonRecording:
            step.stepType.isSpeakingActivity &&
            submission.useNonRecordingFallback,
      );
    }

    state = state.copyWith(
      latestEvaluation: evaluation,
      transcriptRevealed: state.transcriptRevealed || revealsTranscript,
      stepRecords: Map<String, StepAttemptRecord>.unmodifiable(updatedRecords),
    );
  }

  /// Moves to the next detail question without leaving the current step.
  void advanceToNextListeningQuestion(LessonStep step) {
    if (!state.hasMoreComprehensionQuestions(step) ||
        state.latestEvaluation?.isCorrect != true) {
      return;
    }
    state = state.copyWith(
      listeningQuestionIndex: state.listeningQuestionIndex + 1,
      clearSelectedOptionIndex: true,
      clearLatestEvaluation: true,
    );
  }

  /// Moves to the next dictation or gap-fill item without leaving the step.
  void advanceToNextDictationItem(LessonStep step) {
    if (!state.hasMoreDictationItems(step) ||
        state.latestEvaluation?.isCorrect != true) {
      return;
    }
    state = state.copyWith(
      dictationItemIndex: state.dictationItemIndex + 1,
      textInput: '',
      clearLatestEvaluation: true,
    );
  }

  /// Moves to the next target-sound or minimal-pair check without leaving
  /// the pronunciation lab.
  void advanceToNextPronunciationItem(LessonStep step) {
    if (!state.hasMorePronunciationItems(step) ||
        state.latestEvaluation?.isCorrect != true) {
      return;
    }
    state = state.copyWith(
      pronunciationItemIndex: state.pronunciationItemIndex + 1,
      clearSelectedOptionIndex: true,
      clearLatestEvaluation: true,
    );
  }

  /// Moves to the next guided speaking stage after the current stage (or its
  /// last chunk) has been confirmed.
  void advanceToNextSpeakingStage(LessonStep step) {
    final stage = state.currentSpeakingStage(step);
    if (stage == null ||
        !state.completedSpeakingAloud ||
        !state.hasMoreSpeakingStages(step) ||
        (stage.kind == LessonSpeakingStageKind.chunkPractice &&
            state.hasMoreSpeakingChunks(step))) {
      return;
    }
    state = state.copyWith(
      speakingStageIndex: state.speakingStageIndex + 1,
      speakingChunkIndex: 0,
      completedSpeakingAloud: false,
      clearLatestEvaluation: true,
    );
  }

  /// Moves to the next shadowing chunk after the current chunk has been
  /// confirmed.
  void advanceToNextSpeakingChunk(LessonStep step) {
    final stage = state.currentSpeakingStage(step);
    if (stage == null ||
        stage.kind != LessonSpeakingStageKind.chunkPractice ||
        !state.completedSpeakingAloud ||
        !state.hasMoreSpeakingChunks(step)) {
      return;
    }
    state = state.copyWith(
      speakingChunkIndex: state.speakingChunkIndex + 1,
      completedSpeakingAloud: false,
      clearLatestEvaluation: true,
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
        listeningQuestionIndex: 0,
        dictationItemIndex: 0,
        pronunciationItemIndex: 0,
        speakingStageIndex: 0,
        speakingChunkIndex: 0,
        clearLatestEvaluation: true,
      );
      return;
    }

    state = state.copyWith(
      currentStepIndex: safeIndex + 1,
      listeningQuestionIndex: 0,
      dictationItemIndex: 0,
      pronunciationItemIndex: 0,
      speakingStageIndex: 0,
      speakingChunkIndex: 0,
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
      listeningQuestionIndex: 0,
      dictationItemIndex: 0,
      pronunciationItemIndex: 0,
      speakingStageIndex: 0,
      speakingChunkIndex: 0,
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
