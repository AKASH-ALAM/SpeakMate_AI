import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:speakmate_ai/features/lessons/application/lesson_session_notifier.dart';
import 'package:speakmate_ai/features/lessons/data/local_asset_lesson_repository.dart';
import 'package:speakmate_ai/features/lessons/domain/lesson_answer_evaluator.dart';
import 'package:speakmate_ai/features/lessons/domain/lesson_models.dart';
import 'package:speakmate_ai/features/onboarding/domain/learner_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const preferences = LearnerPreferences(onboardingCompleted: true);
  late LessonPack pack;

  setUpAll(() async {
    pack = await LocalAssetLessonRepository().loadPublishedLesson(
      kStarterLessonId,
    );
  });

  LessonStep stepOf(LessonStepType type) =>
      pack.steps.firstWhere((step) => step.stepType == type);

  group('LessonAnswerEvaluator normalization and submit guards', () {
    test(
      'normalizes case, spacing, curly apostrophes, and edge punctuation',
      () {
        expect(
          LessonAnswerEvaluator.normalizeText(
            '  I\u2019m   FINE ,  thank you!  ',
          ),
          "i'm fine , thank you",
        );
        expect(
          LessonAnswerEvaluator.normalizeText(' GOOD MORNING!!! '),
          'good morning',
        );
        expect(
          LessonAnswerEvaluator.normalizeText('Nice to meet you.'),
          'nice to meet you',
        );
      },
    );

    test('canSubmit requires the right input for each interaction type', () {
      final warmUp = stepOf(LessonStepType.quickRevision);
      expect(
        LessonAnswerEvaluator.canSubmit(warmUp, const StepSubmission()),
        isFalse,
      );
      expect(
        LessonAnswerEvaluator.canSubmit(
          warmUp,
          const StepSubmission(selectedOptionIndex: 0),
        ),
        isTrue,
      );

      final dictation = stepOf(LessonStepType.activeListeningDictation);
      expect(
        LessonAnswerEvaluator.canSubmit(
          dictation,
          const StepSubmission(textResponse: '   '),
        ),
        isFalse,
      );
      expect(
        LessonAnswerEvaluator.canSubmit(
          dictation,
          const StepSubmission(textResponse: 'Nice to meet you'),
        ),
        isTrue,
      );

      final sentence = stepOf(LessonStepType.sentenceBuilding);
      expect(
        LessonAnswerEvaluator.canSubmit(
          sentence,
          const StepSubmission(assembledWords: <String>[]),
        ),
        isFalse,
      );
      expect(
        LessonAnswerEvaluator.canSubmit(
          sentence,
          const StepSubmission(assembledWords: <String>['Nice']),
        ),
        isTrue,
      );

      final throatTwister = stepOf(LessonStepType.tongueTwister);
      expect(
        LessonAnswerEvaluator.canSubmit(throatTwister, const StepSubmission()),
        isFalse,
      );
      expect(
        LessonAnswerEvaluator.canSubmit(
          throatTwister,
          const StepSubmission(completedSpeakingAloud: true),
        ),
        isTrue,
      );
      expect(
        LessonAnswerEvaluator.canSubmit(
          throatTwister,
          const StepSubmission(useNonRecordingFallback: true),
        ),
        isFalse,
      );
      expect(
        LessonAnswerEvaluator.canSubmit(
          throatTwister,
          const StepSubmission(
            useNonRecordingFallback: true,
            selectedOptionIndex: 1,
          ),
        ),
        isTrue,
      );

      final summary = stepOf(LessonStepType.feedbackAndReview);
      expect(
        LessonAnswerEvaluator.canSubmit(summary, const StepSubmission()),
        isTrue,
      );
    });
  });

  group('LessonAnswerEvaluator per-interaction feedback', () {
    test('single choice distinguishes correct and incorrect replies', () {
      final warmUp = stepOf(LessonStepType.quickRevision);

      final correct = LessonAnswerEvaluator.evaluate(
        warmUp,
        const StepSubmission(selectedOptionIndex: 0),
      );
      expect(correct.isCorrect, isTrue);
      expect(correct.feedbackEn, contains('Good morning'));
      expect(correct.expectedAnswerDisplay, isNull);

      final wrong = LessonAnswerEvaluator.evaluate(
        warmUp,
        const StepSubmission(selectedOptionIndex: 1),
      );
      expect(wrong.isCorrect, isFalse);
      expect(wrong.expectedAnswerDisplay, 'Good morning!');
      expect(wrong.feedbackBn, isNotEmpty);
    });

    test('detail questions check the chosen detail option', () {
      final listening = stepOf(LessonStepType.listenForMeaning);
      expect(listening.detailQuestions, hasLength(2));
      final question = listening.detailQuestions.first;

      final correct = LessonAnswerEvaluator.evaluateListeningDetailQuestion(
        question,
        question.correctOptionIndex,
      );
      expect(correct.isCorrect, isTrue);
      expect(correct.feedbackEn, contains('Good morning'));
      expect(correct.expectedAnswerDisplay, isNull);

      final wrongOptionIndex =
          (question.correctOptionIndex + 1) % question.options.length;
      final wrong = LessonAnswerEvaluator.evaluateListeningDetailQuestion(
        question,
        wrongOptionIndex,
      );
      expect(wrong.isCorrect, isFalse);
      expect(wrong.expectedAnswerDisplay, question.correctOptionText);
      expect(wrong.feedbackBn, question.explanationBn);
    });

    test(
      'dictation items ignore punctuation/case and accept wording variants',
      () {
        final dictation = stepOf(LessonStepType.activeListeningDictation);
        expect(dictation.dictationItems, hasLength(2));
        final firstItem = dictation.dictationItems[0];
        expect(firstItem.kind, LessonDictationItemKind.dictation);

        final correct = LessonAnswerEvaluator.evaluateDictationItem(
          firstItem,
          '  i\u2019m fine thank you! ',
        );
        expect(correct.isCorrect, isTrue);
        expect(correct.feedbackEn, contains("I'm fine"));
        expect(correct.expectedAnswerDisplay, isNull);

        final variant = LessonAnswerEvaluator.evaluateDictationItem(
          firstItem,
          'I am fine thank you',
        );
        expect(variant.isCorrect, isTrue);

        final wrong = LessonAnswerEvaluator.evaluateDictationItem(
          firstItem,
          'I am fine',
        );
        expect(wrong.isCorrect, isFalse);
        expect(wrong.expectedAnswerDisplay, firstItem.canonicalAnswer);
        expect(wrong.feedbackBn, firstItem.explanationBn);

        final gapFill = dictation.dictationItems[1];
        expect(gapFill.kind, LessonDictationItemKind.gapFill);
        final gapCorrect = LessonAnswerEvaluator.evaluateDictationItem(
          gapFill,
          'nice to meet you.',
        );
        expect(gapCorrect.isCorrect, isTrue);
        final gapWrong = LessonAnswerEvaluator.evaluateDictationItem(
          gapFill,
          'nice to see you',
        );
        expect(gapWrong.isCorrect, isFalse);
        expect(gapWrong.expectedAnswerDisplay, 'Nice to meet you');
      },
    );

    test(
      'legacy single-answer text input still evaluates canonical answer',
      () {
        final dictation = stepOf(LessonStepType.activeListeningDictation);
        final legacy = dictation.copyWith(
          dictationItems: const <LessonDictationItem>[],
          canonicalAnswer: 'Nice to meet you',
          acceptedVariants: const <String>[],
        );

        final correct = LessonAnswerEvaluator.evaluate(
          legacy,
          const StepSubmission(textResponse: 'nice to meet you.'),
        );
        expect(correct.isCorrect, isTrue);

        final wrong = LessonAnswerEvaluator.evaluate(
          legacy,
          const StepSubmission(textResponse: 'Nice to see you'),
        );
        expect(wrong.isCorrect, isFalse);
        expect(wrong.expectedAnswerDisplay, 'Nice to meet you');
      },
    );

    test('pronunciation items check target sound and minimal pair replies', () {
      final pronunciation = stepOf(LessonStepType.pronunciationLab);
      expect(pronunciation.hasPronunciationItems, isTrue);
      expect(pronunciation.pronunciationItems, hasLength(3));
      expect(
        pronunciation.pronunciationItems[1].kind,
        LessonPronunciationItemKind.minimalPair,
      );

      final targetSound = pronunciation.pronunciationItems.first;
      final targetCorrect = LessonAnswerEvaluator.evaluatePronunciationItem(
        targetSound,
        targetSound.correctOptionIndex,
      );
      expect(targetCorrect.isCorrect, isTrue);
      expect(targetCorrect.feedbackEn, contains('/f/'));
      expect(targetCorrect.expectedAnswerDisplay, isNull);

      final targetWrongIndex =
          (targetSound.correctOptionIndex + 1) % targetSound.options.length;
      final targetWrong = LessonAnswerEvaluator.evaluatePronunciationItem(
        targetSound,
        targetWrongIndex,
      );
      expect(targetWrong.isCorrect, isFalse);
      expect(
        targetWrong.headlineEn,
        'Not quite — listen for the sound contrast',
      );
      expect(targetWrong.expectedAnswerDisplay, targetSound.correctOptionText);
      expect(targetWrong.feedbackBn, targetSound.explanationBn);

      final minimalPair = pronunciation.pronunciationItems[1];
      final pairCorrect = LessonAnswerEvaluator.evaluatePronunciationItem(
        minimalPair,
        minimalPair.correctOptionIndex,
      );
      expect(pairCorrect.isCorrect, isTrue);
      expect(pairCorrect.feedbackEn, contains('fine'));

      final pairWrongIndex =
          (minimalPair.correctOptionIndex + 1) % minimalPair.options.length;
      final pairWrong = LessonAnswerEvaluator.evaluatePronunciationItem(
        minimalPair,
        pairWrongIndex,
      );
      expect(pairWrong.isCorrect, isFalse);
      expect(pairWrong.expectedAnswerDisplay, minimalPair.correctOptionText);
      expect(pairWrong.feedbackBn, minimalPair.explanationBn);
    });

    test('word order matches the assembled sentence, not the bank order', () {
      final sentence = stepOf(LessonStepType.sentenceBuilding);

      final correct = LessonAnswerEvaluator.evaluate(
        sentence,
        const StepSubmission(
          assembledWords: <String>['Nice', 'to', 'meet', 'you', 'too'],
        ),
      );
      expect(correct.isCorrect, isTrue);

      final wrong = LessonAnswerEvaluator.evaluate(
        sentence,
        const StepSubmission(
          assembledWords: <String>['you', 'Nice', 'too', 'to', 'meet'],
        ),
      );
      expect(wrong.isCorrect, isFalse);
    });

    test('speaking prompt checks the non-recording fallback choice', () {
      final twister = stepOf(LessonStepType.tongueTwister);

      final correct = LessonAnswerEvaluator.evaluate(
        twister,
        const StepSubmission(
          useNonRecordingFallback: true,
          selectedOptionIndex: 1,
        ),
      );
      expect(correct.isCorrect, isTrue);
      expect(correct.feedbackBn, contains('on'));

      final wrong = LessonAnswerEvaluator.evaluate(
        twister,
        const StepSubmission(
          useNonRecordingFallback: true,
          selectedOptionIndex: 0,
        ),
      );
      expect(wrong.isCorrect, isFalse);
      expect(wrong.expectedAnswerDisplay, 'on');
    });

    test('self-reported speaking practice is accepted with a clear note', () {
      final twister = stepOf(LessonStepType.tongueTwister);

      final result = LessonAnswerEvaluator.evaluate(
        twister,
        const StepSubmission(completedSpeakingAloud: true),
      );
      expect(result.isCorrect, isTrue);
      expect(result.headlineEn, 'Speaking practice logged');
      expect(result.feedbackEn, contains('Self-practice check'));
    });
  });

  group('LessonSessionNotifier progression', () {
    late ProviderContainer container;
    late LessonSessionNotifier notifier;
    late LessonSessionState state;

    setUp(() {
      container = ProviderContainer();
      addTearDown(container.dispose);
      notifier = container.read(lessonSessionProvider.notifier);
      state = container.read(lessonSessionProvider);
      container.listen<LessonSessionState>(lessonSessionProvider, (_, next) {
        state = next;
      });
    });

    test('starts on step 1 with an empty session', () {
      expect(state.lessonId, kStarterLessonId);
      expect(state.currentStepIndex, 0);
      expect(state.stepRecords, isEmpty);
      expect(state.isLessonCompleted, isFalse);
      expect(state.latestEvaluation, isNull);
    });

    test('opens the starter lesson and tracks other course-node previews', () {
      notifier.openLessonFromCourseNode('a1_w1_d3');
      expect(state.lessonId, kStarterLessonId);
      expect(state.requestedPreviewNodeId, 'a1_w1_d3');

      notifier.dismissPreviewNotice();
      expect(state.requestedPreviewNodeId, isNull);

      notifier.openLessonFromCourseNode('a1_w1_d1');
      expect(state.requestedPreviewNodeId, isNull);
    });

    test('records a first-try success and resets input on advance', () {
      final warmUp = stepOf(LessonStepType.quickRevision);
      notifier.selectOption(0);
      notifier.checkCurrentStep(warmUp, preferences: preferences);

      expect(state.latestEvaluation?.isCorrect, isTrue);
      expect(state.transcriptRevealed, isTrue);
      final record = state.stepRecords[warmUp.id];
      expect(record, isNotNull);
      expect(record!.correctOnFirstAttempt, isTrue);
      expect(record.attemptsCount, 1);

      notifier.advanceToNextStep(pack);
      expect(state.currentStepIndex, 1);
      expect(state.selectedOptionIndex, isNull);
      expect(state.latestEvaluation, isNull);
      expect(state.transcriptRevealed, isFalse);
    });

    test('keeps first-try failure when a retry succeeds', () {
      final warmUp = stepOf(LessonStepType.quickRevision);
      notifier.selectOption(1);
      notifier.checkCurrentStep(warmUp, preferences: preferences);
      expect(state.latestEvaluation?.isCorrect, isFalse);
      expect(state.stepRecords[warmUp.id]!.correctOnFirstAttempt, isFalse);

      notifier.retryCurrentStep();
      expect(state.latestEvaluation, isNull);
      // The previous selection stays selected so the learner can adjust it.
      expect(state.selectedOptionIndex, 1);

      notifier.selectOption(0);
      notifier.checkCurrentStep(warmUp, preferences: preferences);
      expect(state.latestEvaluation?.isCorrect, isTrue);
      expect(state.stepRecords[warmUp.id]!.attemptsCount, 2);
      expect(state.stepRecords[warmUp.id]!.correctOnFirstAttempt, isFalse);
      expect(state.reviewRecommendedRecords.single.stepId, warmUp.id);
    });

    test(
      'walks main-idea and detail questions before revealing the transcript',
      () {
        final listening = stepOf(LessonStepType.listenForMeaning);
        notifier.advanceToNextStep(pack);
        expect(state.currentStepIndex, 1);
        expect(state.listeningQuestionIndex, 0);
        expect(state.hasMoreComprehensionQuestions(listening), isTrue);
        expect(state.transcriptRevealed, isFalse);

        notifier.selectOption(listening.correctOptionIndex!);
        notifier.checkCurrentStep(listening, preferences: preferences);
        expect(state.latestEvaluation?.isCorrect, isTrue);
        expect(state.transcriptRevealed, isFalse);
        expect(state.currentDetailQuestion(listening), isNull);

        notifier.advanceToNextListeningQuestion(listening);
        expect(state.listeningQuestionIndex, 1);
        expect(state.selectedOptionIndex, isNull);
        expect(state.latestEvaluation, isNull);
        expect(
          state.currentDetailQuestion(listening)?.id,
          listening.detailQuestions[0].id,
        );
        expect(state.hasMoreComprehensionQuestions(listening), isTrue);

        final firstDetail = listening.detailQuestions[0];
        notifier.selectOption(firstDetail.correctOptionIndex);
        notifier.checkCurrentStep(listening, preferences: preferences);
        expect(state.latestEvaluation?.isCorrect, isTrue);
        expect(state.transcriptRevealed, isFalse);

        notifier.advanceToNextListeningQuestion(listening);
        expect(state.listeningQuestionIndex, 2);
        expect(state.hasMoreComprehensionQuestions(listening), isFalse);

        final secondDetail = listening.detailQuestions[1];
        notifier.selectOption(secondDetail.correctOptionIndex);
        notifier.checkCurrentStep(listening, preferences: preferences);
        expect(state.latestEvaluation?.isCorrect, isTrue);
        expect(state.transcriptRevealed, isTrue);
        expect(state.stepRecords[listening.id]!.correctOnFirstAttempt, isTrue);
        expect(state.stepRecords[listening.id]!.attemptsCount, 3);

        notifier.advanceToNextStep(pack);
        expect(state.currentStepIndex, 2);
        expect(state.listeningQuestionIndex, 0);
        expect(state.transcriptRevealed, isFalse);
      },
    );

    test(
      'a detail-question miss flags the whole listening step for review',
      () {
        final listening = stepOf(LessonStepType.listenForMeaning);
        notifier.advanceToNextStep(pack);
        notifier.selectOption(listening.correctOptionIndex!);
        notifier.checkCurrentStep(listening, preferences: preferences);
        notifier.advanceToNextListeningQuestion(listening);

        final firstDetail = listening.detailQuestions[0];
        final wrongIndex =
            (firstDetail.correctOptionIndex + 1) % firstDetail.options.length;
        notifier.selectOption(wrongIndex);
        notifier.checkCurrentStep(listening, preferences: preferences);

        final record = state.stepRecords[listening.id]!;
        expect(record.correctOnFirstAttempt, isFalse);
        expect(record.attemptsCount, 2);
        expect(
          state.reviewRecommendedRecords.map((item) => item.stepId),
          contains(listening.id),
        );

        // A wrong detail answer must not advance to the next detail question.
        notifier.advanceToNextListeningQuestion(listening);
        expect(state.listeningQuestionIndex, 1);
      },
    );

    test('walks dictation and gap-fill items before revealing transcript', () {
      final dictation = stepOf(LessonStepType.activeListeningDictation);
      notifier.advanceToNextStep(pack);
      notifier.advanceToNextStep(pack);
      expect(state.currentStepIndex, 2);
      expect(state.dictationItemIndex, 0);
      expect(state.transcriptRevealed, isFalse);
      expect(
        state.currentDictationItem(dictation)?.id,
        dictation.dictationItems[0].id,
      );
      expect(state.hasMoreDictationItems(dictation), isTrue);

      notifier.updateTextInput(dictation.dictationItems[0].canonicalAnswer);
      notifier.checkCurrentStep(dictation, preferences: preferences);
      expect(state.latestEvaluation?.isCorrect, isTrue);
      expect(state.transcriptRevealed, isFalse);
      expect(state.stepRecords[dictation.id]!.attemptsCount, 1);

      notifier.advanceToNextDictationItem(dictation);
      expect(state.dictationItemIndex, 1);
      expect(state.textInput, isEmpty);
      expect(state.latestEvaluation, isNull);
      expect(state.hasMoreDictationItems(dictation), isFalse);
      expect(
        state.currentDictationItem(dictation)?.id,
        dictation.dictationItems[1].id,
      );

      notifier.updateTextInput(dictation.dictationItems[1].canonicalAnswer);
      notifier.checkCurrentStep(dictation, preferences: preferences);
      expect(state.latestEvaluation?.isCorrect, isTrue);
      expect(state.transcriptRevealed, isTrue);
      expect(state.stepRecords[dictation.id]!.correctOnFirstAttempt, isTrue);
      expect(state.stepRecords[dictation.id]!.attemptsCount, 2);

      notifier.advanceToNextStep(pack);
      expect(state.currentStepIndex, 3);
      expect(state.dictationItemIndex, 0);
      expect(state.transcriptRevealed, isFalse);
    });

    test('a dictation miss flags the step and blocks advancing', () {
      final dictation = stepOf(LessonStepType.activeListeningDictation);
      notifier.advanceToNextStep(pack);
      notifier.advanceToNextStep(pack);

      notifier.updateTextInput('I am fine');
      notifier.checkCurrentStep(dictation, preferences: preferences);
      expect(state.latestEvaluation?.isCorrect, isFalse);
      expect(state.transcriptRevealed, isFalse);
      expect(state.stepRecords[dictation.id]!.correctOnFirstAttempt, isFalse);
      expect(state.stepRecords[dictation.id]!.attemptsCount, 1);
      expect(
        state.reviewRecommendedRecords.map((item) => item.stepId),
        contains(dictation.id),
      );

      // A wrong dictation answer must not advance to the next item.
      notifier.advanceToNextDictationItem(dictation);
      expect(state.dictationItemIndex, 0);

      notifier.retryCurrentStep();
      notifier.updateTextInput(dictation.dictationItems[0].canonicalAnswer);
      notifier.checkCurrentStep(dictation, preferences: preferences);
      expect(state.latestEvaluation?.isCorrect, isTrue);
      expect(state.transcriptRevealed, isFalse);
      expect(state.stepRecords[dictation.id]!.attemptsCount, 2);
      expect(state.stepRecords[dictation.id]!.correctOnFirstAttempt, isFalse);

      notifier.advanceToNextDictationItem(dictation);
      expect(state.dictationItemIndex, 1);
      expect(state.transcriptRevealed, isFalse);
    });

    test(
      'walks target-sound and minimal-pair items before revealing transcript',
      () {
        final pronunciation = stepOf(LessonStepType.pronunciationLab);
        for (var i = 0; i < 4; i++) {
          notifier.advanceToNextStep(pack);
        }
        expect(state.currentStepIndex, 4);
        expect(state.pronunciationItemIndex, 0);
        expect(state.transcriptRevealed, isFalse);
        expect(
          state.currentPronunciationItem(pronunciation)?.id,
          pronunciation.pronunciationItems[0].id,
        );
        expect(state.hasMorePronunciationItems(pronunciation), isTrue);

        final firstItem = pronunciation.pronunciationItems[0];
        notifier.selectOption(firstItem.correctOptionIndex);
        notifier.checkCurrentStep(pronunciation, preferences: preferences);
        expect(state.latestEvaluation?.isCorrect, isTrue);
        expect(state.transcriptRevealed, isFalse);
        expect(state.stepRecords[pronunciation.id]!.attemptsCount, 1);

        notifier.advanceToNextPronunciationItem(pronunciation);
        expect(state.pronunciationItemIndex, 1);
        expect(state.selectedOptionIndex, isNull);
        expect(state.latestEvaluation, isNull);
        expect(
          state.currentPronunciationItem(pronunciation)?.id,
          pronunciation.pronunciationItems[1].id,
        );

        final minimalPair = pronunciation.pronunciationItems[1];
        final wrongPairIndex =
            (minimalPair.correctOptionIndex + 1) % minimalPair.options.length;
        notifier.selectOption(wrongPairIndex);
        notifier.checkCurrentStep(pronunciation, preferences: preferences);
        expect(state.latestEvaluation?.isCorrect, isFalse);
        expect(state.transcriptRevealed, isFalse);
        expect(
          state.stepRecords[pronunciation.id]!.correctOnFirstAttempt,
          isFalse,
        );
        expect(state.stepRecords[pronunciation.id]!.attemptsCount, 2);
        expect(
          state.reviewRecommendedRecords.map((item) => item.stepId),
          contains(pronunciation.id),
        );

        // A wrong minimal-pair answer must not advance to the next check.
        notifier.advanceToNextPronunciationItem(pronunciation);
        expect(state.pronunciationItemIndex, 1);

        notifier.retryCurrentStep();
        notifier.selectOption(minimalPair.correctOptionIndex);
        notifier.checkCurrentStep(pronunciation, preferences: preferences);
        expect(state.latestEvaluation?.isCorrect, isTrue);
        expect(state.transcriptRevealed, isFalse);
        expect(state.stepRecords[pronunciation.id]!.attemptsCount, 3);

        notifier.advanceToNextPronunciationItem(pronunciation);
        expect(state.pronunciationItemIndex, 2);
        expect(state.selectedOptionIndex, isNull);
        expect(state.hasMorePronunciationItems(pronunciation), isFalse);
        expect(
          state.currentPronunciationItem(pronunciation)?.id,
          pronunciation.pronunciationItems[2].id,
        );

        final lastItem = pronunciation.pronunciationItems[2];
        notifier.selectOption(lastItem.correctOptionIndex);
        notifier.checkCurrentStep(pronunciation, preferences: preferences);
        expect(state.latestEvaluation?.isCorrect, isTrue);
        expect(state.transcriptRevealed, isTrue);
        expect(state.stepRecords[pronunciation.id]!.attemptsCount, 4);
        expect(
          state.stepRecords[pronunciation.id]!.correctOnFirstAttempt,
          isFalse,
        );

        notifier.advanceToNextStep(pack);
        expect(state.currentStepIndex, 5);
        expect(state.pronunciationItemIndex, 0);
        expect(state.transcriptRevealed, isFalse);
      },
    );

    test(
      'walks guided tongue twister rounds before logging speaking practice',
      () {
        for (var i = 0; i < 5; i++) {
          notifier.advanceToNextStep(pack);
        }
        final twister = stepOf(LessonStepType.tongueTwister);
        expect(state.currentStepIndex, 5);
        expect(
          state.currentSpeakingStage(twister)?.kind,
          LessonSpeakingStageKind.slowAndClear,
        );
        expect(state.hasMoreSpeakingStages(twister), isTrue);
        expect(state.isAtFinalSpeakingCheck(twister), isFalse);

        // Cannot advance before confirming the slow-and-clear round.
        notifier.advanceToNextSpeakingStage(twister);
        expect(state.speakingStageIndex, 0);

        notifier.markSpokeAloud(true);
        notifier.checkCurrentStep(twister, preferences: preferences);
        expect(state.latestEvaluation, isNull);
        expect(state.speakingStageIndex, 0);

        notifier.advanceToNextSpeakingStage(twister);
        expect(state.speakingStageIndex, 1);
        expect(state.completedSpeakingAloud, isFalse);
        expect(
          state.currentSpeakingStage(twister)?.kind,
          LessonSpeakingStageKind.naturalSpeed,
        );
        expect(state.hasMoreSpeakingStages(twister), isFalse);
        expect(state.isAtFinalSpeakingCheck(twister), isTrue);

        notifier.checkCurrentStep(twister, preferences: preferences);
        expect(state.latestEvaluation, isNull);
        notifier.markSpokeAloud(true);
        notifier.checkCurrentStep(twister, preferences: preferences);
        expect(state.latestEvaluation?.isCorrect, isTrue);
        expect(state.stepRecords[twister.id]!.attemptsCount, 1);
        expect(
          state.stepRecords[twister.id]!.completedViaNonRecording,
          isFalse,
        );

        notifier.advanceToNextStep(pack);
        expect(state.currentStepIndex, 6);
        expect(state.speakingStageIndex, 0);
        expect(state.speakingChunkIndex, 0);
        expect(state.completedSpeakingAloud, isFalse);

        notifier.goToPreviousStep();
        expect(state.currentStepIndex, 5);
        expect(state.speakingStageIndex, 0);
      },
    );

    test(
      'walks shadowing stages and chunks before logging speaking practice',
      () {
        for (var i = 0; i < 6; i++) {
          notifier.advanceToNextStep(pack);
        }
        final shadowing = stepOf(LessonStepType.shadowing);
        expect(state.currentStepIndex, 6);
        expect(shadowing.speakingStages, hasLength(3));
        expect(
          state.currentSpeakingStage(shadowing)?.kind,
          LessonSpeakingStageKind.listen,
        );
        expect(state.isAtFinalSpeakingCheck(shadowing), isFalse);

        notifier.markSpokeAloud(true);
        notifier.advanceToNextSpeakingStage(shadowing);
        expect(state.speakingStageIndex, 1);
        expect(state.speakingChunkIndex, 0);
        expect(state.completedSpeakingAloud, isFalse);
        expect(
          state.currentSpeakingStage(shadowing)?.kind,
          LessonSpeakingStageKind.chunkPractice,
        );
        expect(state.hasMoreSpeakingChunks(shadowing), isTrue);
        expect(state.isAtFinalSpeakingCheck(shadowing), isFalse);

        // Cannot jump to the shadow stage while chunks remain.
        notifier.advanceToNextSpeakingStage(shadowing);
        expect(state.speakingStageIndex, 1);
        // Cannot skip a chunk without confirming it.
        notifier.advanceToNextSpeakingChunk(shadowing);
        expect(state.speakingChunkIndex, 0);

        notifier.markSpokeAloud(true);
        notifier.advanceToNextSpeakingChunk(shadowing);
        expect(state.speakingChunkIndex, 1);
        expect(state.completedSpeakingAloud, isFalse);
        expect(state.hasMoreSpeakingChunks(shadowing), isTrue);

        notifier.markSpokeAloud(true);
        notifier.advanceToNextSpeakingChunk(shadowing);
        expect(state.speakingChunkIndex, 2);
        expect(state.completedSpeakingAloud, isFalse);
        expect(state.hasMoreSpeakingChunks(shadowing), isFalse);

        // Last chunk still needs confirmation before moving on.
        notifier.advanceToNextSpeakingStage(shadowing);
        expect(state.speakingStageIndex, 1);

        notifier.markSpokeAloud(true);
        notifier.advanceToNextSpeakingStage(shadowing);
        expect(state.speakingStageIndex, 2);
        expect(state.speakingChunkIndex, 0);
        expect(state.completedSpeakingAloud, isFalse);
        expect(
          state.currentSpeakingStage(shadowing)?.kind,
          LessonSpeakingStageKind.shadowAlong,
        );
        expect(state.isAtFinalSpeakingCheck(shadowing), isTrue);

        notifier.markSpokeAloud(true);
        notifier.checkCurrentStep(shadowing, preferences: preferences);
        expect(state.latestEvaluation?.isCorrect, isTrue);
        expect(state.stepRecords[shadowing.id]!.attemptsCount, 1);
        expect(
          state.stepRecords[shadowing.id]!.completedViaNonRecording,
          isFalse,
        );

        notifier.restartLesson();
        expect(state.speakingStageIndex, 0);
        expect(state.speakingChunkIndex, 0);
        expect(state.completedSpeakingAloud, isFalse);
      },
    );

    test('non-recording fallback is used and the override resets per step', () {
      for (var i = 0; i < 5; i++) {
        notifier.advanceToNextStep(pack);
      }
      final twister = stepOf(LessonStepType.tongueTwister);
      expect(pack.steps[state.currentStepIndex].id, twister.id);

      notifier.setNonRecordingMode(true);
      expect(state.nonRecordingOverride, isTrue);
      expect(state.effectiveNonRecordingMode(preferences), isTrue);

      notifier.selectOption(1);
      notifier.checkCurrentStep(twister, preferences: preferences);
      expect(state.latestEvaluation?.isCorrect, isTrue);
      expect(state.stepRecords[twister.id]!.completedViaNonRecording, isTrue);

      notifier.advanceToNextStep(pack);
      expect(state.nonRecordingOverride, isNull);
      expect(state.effectiveNonRecordingMode(preferences), isFalse);
    });

    test('goToPreviousStep rewinds input but preserves attempt records', () {
      final warmUp = stepOf(LessonStepType.quickRevision);
      notifier.selectOption(0);
      notifier.checkCurrentStep(warmUp, preferences: preferences);
      notifier.advanceToNextStep(pack);
      expect(state.currentStepIndex, 1);

      notifier.goToPreviousStep();
      expect(state.currentStepIndex, 0);
      expect(state.latestEvaluation, isNull);
      expect(state.selectedOptionIndex, isNull);
      expect(state.stepRecords[warmUp.id]!.attemptsCount, 1);
    });

    test('completes all 11 activities and reports a review-free summary', () {
      for (final step in pack.steps) {
        if (step.interactionType != ExerciseInteractionType.summaryReview) {
          _submitCorrectAnswer(notifier, step);
          expect(
            state.latestEvaluation?.isCorrect,
            isTrue,
            reason: 'Expected ${step.id} to accept the correct answer.',
          );
        }
        notifier.advanceToNextStep(pack);
      }

      expect(state.isLessonCompleted, isTrue);
      expect(state.stepRecords.length, pack.steps.length);
      expect(state.firstTryCorrectCount, pack.steps.length);
      expect(state.reviewRecommendedRecords, isEmpty);
      expect(
        state
            .stepRecords[stepOf(LessonStepType.aiRoleplay).id]!
            .completedViaNonRecording,
        isTrue,
      );
      expect(
        state
            .stepRecords[stepOf(LessonStepType.feedbackAndReview).id]!
            .correctOnFirstAttempt,
        isTrue,
      );
    });

    test('restartLesson clears progress but keeps the course preview note', () {
      notifier.openLessonFromCourseNode('a1_w1_d3');
      notifier.selectOption(0);
      notifier.advanceToNextStep(pack);

      notifier.restartLesson();
      expect(state.currentStepIndex, 0);
      expect(state.stepRecords, isEmpty);
      expect(state.isLessonCompleted, isFalse);
      expect(state.requestedPreviewNodeId, 'a1_w1_d3');
    });
  });
}

void _submitCorrectAnswer(LessonSessionNotifier notifier, LessonStep step) {
  if (step.hasPronunciationItems) {
    for (var i = 0; i < step.pronunciationItems.length; i++) {
      if (i > 0) {
        notifier.advanceToNextPronunciationItem(step);
      }
      notifier.selectOption(step.pronunciationItems[i].correctOptionIndex);
      notifier.checkCurrentStep(
        step,
        preferences: const LearnerPreferences(onboardingCompleted: true),
      );
    }
    return;
  }

  if (step.hasDictationItems) {
    for (var i = 0; i < step.dictationItems.length; i++) {
      if (i > 0) {
        notifier.advanceToNextDictationItem(step);
      }
      notifier.updateTextInput(step.dictationItems[i].canonicalAnswer);
      notifier.checkCurrentStep(
        step,
        preferences: const LearnerPreferences(onboardingCompleted: true),
      );
    }
    return;
  }

  switch (step.interactionType) {
    case ExerciseInteractionType.singleChoice:
      notifier.selectOption(step.correctOptionIndex!);
    case ExerciseInteractionType.textInput:
      notifier.updateTextInput(step.canonicalAnswer!);
    case ExerciseInteractionType.wordOrder:
      final remaining = <int>[for (var i = 0; i < step.wordBank.length; i++) i];
      for (final word in step.canonicalAnswer!.split(' ')) {
        final index = remaining.firstWhere(
          (candidate) => step.wordBank[candidate] == word,
          orElse: () => throw StateError(
            'Word "$word" is missing from word bank for ${step.id}.',
          ),
        );
        remaining.remove(index);
        notifier.toggleWordBankToken(index);
      }
    case ExerciseInteractionType.speakingPrompt:
      notifier.setNonRecordingMode(true);
      notifier.selectOption(step.nonRecordingFallback!.correctOptionIndex);
    case ExerciseInteractionType.summaryReview:
      return;
  }
  notifier.checkCurrentStep(
    step,
    preferences: const LearnerPreferences(onboardingCompleted: true),
  );
  for (final detailQuestion in step.detailQuestions) {
    notifier.advanceToNextListeningQuestion(step);
    notifier.selectOption(detailQuestion.correctOptionIndex);
    notifier.checkCurrentStep(
      step,
      preferences: const LearnerPreferences(onboardingCompleted: true),
    );
  }
}
