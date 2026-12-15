import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:speakmate_ai/features/lessons/application/lesson_providers.dart';
import 'package:speakmate_ai/features/lessons/data/local_asset_lesson_repository.dart';
import 'package:speakmate_ai/features/lessons/domain/lesson_models.dart';
import 'package:speakmate_ai/features/lessons/domain/lesson_repository.dart';
import 'package:speakmate_ai/features/lessons/domain/lesson_schema_validator.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late LessonPack day1Pack;

  setUpAll(() async {
    final repo = LocalAssetLessonRepository();
    day1Pack = await repo.loadPublishedLesson('a1_w1_d1');
  });

  group('A1 Day 1 bundled lesson pack (a1_w1_d1.json)', () {
    test(
      'loads through LocalAssetLessonRepository and publishedLessonProvider with valid 11-step structure',
      () async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        final loaded = await container.read(
          publishedLessonProvider('a1_w1_d1').future,
        );

        expect(loaded.id, 'a1_w1_d1');
        expect(loaded.level, CefrInspiredLevel.a1);
        expect(loaded.version, 5);
        expect(loaded.weekNumber, 1);
        expect(loaded.dayNumber, 1);
        expect(loaded.targetVocabulary.length, 8);
        expect(loaded.steps.length, 11);
        expect(
          loaded.steps.map((step) => step.stepType).toList(),
          LessonStepType.values,
        );

        // Verify listening comprehension steps enforce hidden transcript before attempt
        final listeningSteps = loaded.steps.where(
          (step) => step.stepType.isListeningComprehension,
        );
        expect(listeningSteps.length, 2);
        for (final step in listeningSteps) {
          expect(step.hideTranscriptUntilAnswered, isTrue);
          expect(loaded.findAudioAsset(step.audioAssetId), isNotNull);
        }

        final gistStep = loaded.steps.firstWhere(
          (step) => step.stepType == LessonStepType.listenForMeaning,
        );
        expect(gistStep.detailQuestions.length, 2);
        expect(gistStep.comprehensionQuestionCount, 3);
        expect(gistStep.detailQuestions.first.correctOptionText, isNotEmpty);

        final dictationStep = loaded.steps.firstWhere(
          (step) => step.stepType == LessonStepType.activeListeningDictation,
        );
        expect(dictationStep.hasDictationItems, isTrue);
        expect(dictationStep.dictationItems.length, 2);
        expect(
          dictationStep.dictationItems.map((item) => item.kind).toList(),
          <LessonDictationItemKind>[
            LessonDictationItemKind.dictation,
            LessonDictationItemKind.gapFill,
          ],
        );
        expect(dictationStep.dictationItems.first.canonicalAnswer, isNotEmpty);
        expect(dictationStep.dictationItems.last.promptEn, contains('____'));

        final pronunciationStep = loaded.steps.firstWhere(
          (step) => step.stepType == LessonStepType.pronunciationLab,
        );
        expect(pronunciationStep.hasPronunciationItems, isTrue);
        expect(pronunciationStep.pronunciationItems.length, 3);
        expect(
          pronunciationStep.pronunciationItems
              .map((item) => item.kind)
              .toList(),
          <LessonPronunciationItemKind>[
            LessonPronunciationItemKind.targetSound,
            LessonPronunciationItemKind.minimalPair,
            LessonPronunciationItemKind.targetSound,
          ],
        );
        expect(pronunciationStep.hideTranscriptUntilAnswered, isTrue);
        final minimalPair = pronunciationStep.pronunciationItems[1];
        expect(minimalPair.options, hasLength(2));
        expect(minimalPair.meaningDifferenceEn, isNotEmpty);
        expect(minimalPair.meaningDifferenceBn, isNotEmpty);

        final tongueTwisterStep = loaded.steps.firstWhere(
          (step) => step.stepType == LessonStepType.tongueTwister,
        );
        expect(
          tongueTwisterStep.speakingStages.map((stage) => stage.kind).toList(),
          <LessonSpeakingStageKind>[
            LessonSpeakingStageKind.slowAndClear,
            LessonSpeakingStageKind.naturalSpeed,
          ],
        );
        expect(tongueTwisterStep.speakingStages.first.focusEn, isNotEmpty);

        final shadowingStep = loaded.steps.firstWhere(
          (step) => step.stepType == LessonStepType.shadowing,
        );
        expect(
          shadowingStep.speakingStages.map((stage) => stage.kind).toList(),
          <LessonSpeakingStageKind>[
            LessonSpeakingStageKind.listen,
            LessonSpeakingStageKind.chunkPractice,
            LessonSpeakingStageKind.shadowAlong,
          ],
        );
        expect(shadowingStep.practiceChunks.length, greaterThanOrEqualTo(2));

        // Verify all speaking steps provide a non-recording accessibility fallback
        final speakingSteps = loaded.steps.where(
          (step) => step.stepType.isSpeakingActivity,
        );
        expect(speakingSteps.length, 4);
        for (final step in speakingSteps) {
          expect(step.nonRecordingFallback, isNotNull);
        }

        final validation = LessonSchemaValidator.validate(
          loaded,
          requireLearnerPublishable: true,
        );
        expect(
          validation.isValid,
          isTrue,
          reason: validation.issues.join('; '),
        );
      },
    );

    test('round-trips losslessly through JSON serialization', () {
      final encoded = jsonEncode(day1Pack.toJson());
      final decoded = jsonDecode(encoded) as Map<String, Object?>;
      final reparsed = LessonPack.fromJson(decoded);

      expect(reparsed.toJson(), day1Pack.toJson());
      expect(
        LessonSchemaValidator.validate(
          reparsed,
          requireLearnerPublishable: true,
        ).isValid,
        isTrue,
      );
    });
  });

  group('LessonSchemaValidator curriculum & prerequisite rules', () {
    test('rejects A1 lesson with fewer than 6 or more than 10 vocab items', () {
      final tooFew = day1Pack.copyWith(
        targetVocabulary: day1Pack.targetVocabulary.take(5).toList(),
      );
      final fewResult = LessonSchemaValidator.validate(tooFew);
      expect(fewResult.isValid, isFalse);
      expect(fewResult.hasCode('invalid_vocabulary_count'), isTrue);

      final extraEntries = <VocabularyEntry>[
        ...day1Pack.targetVocabulary,
        day1Pack.targetVocabulary[0].copyWith(id: 'v9', termEn: 'Extra Nine'),
        day1Pack.targetVocabulary[1].copyWith(id: 'v10', termEn: 'Extra Ten'),
        day1Pack.targetVocabulary[2].copyWith(
          id: 'v11',
          termEn: 'Extra Eleven',
        ),
      ];
      final tooMany = day1Pack.copyWith(targetVocabulary: extraEntries);
      final manyResult = LessonSchemaValidator.validate(tooMany);
      expect(manyResult.isValid, isFalse);
      expect(manyResult.hasCode('invalid_vocabulary_count'), isTrue);
    });

    test('rejects duplicate case-insensitive vocabulary terms', () {
      final mutatedVocab = List<VocabularyEntry>.from(
        day1Pack.targetVocabulary,
      );
      mutatedVocab[1] = mutatedVocab[1].copyWith(termEn: '  good morning  ');

      final result = LessonSchemaValidator.validate(
        day1Pack.copyWith(targetVocabulary: mutatedVocab),
      );
      expect(result.isValid, isFalse);
      expect(result.hasCode('duplicate_vocabulary_term'), isTrue);
    });

    test(
      'rejects self-prerequisites, duplicates, and Day 2+ lessons without prerequisites',
      () {
        final selfRef = day1Pack.copyWith(
          prerequisiteIds: const <String>['a1_w1_d1', 'a1_w1_d1'],
        );
        final selfResult = LessonSchemaValidator.validate(selfRef);
        expect(selfResult.hasCode('self_prerequisite'), isTrue);
        expect(selfResult.hasCode('duplicate_prerequisite'), isTrue);

        final day2WithoutPrereq = day1Pack.copyWith(
          id: 'a1_w1_d2',
          dayNumber: 2,
          prerequisiteIds: const <String>[],
        );
        final day2Result = LessonSchemaValidator.validate(day2WithoutPrereq);
        expect(
          day2Result.hasCode('missing_prerequisite_for_non_initial_day'),
          isTrue,
        );
      },
    );
  });

  group('LessonSchemaValidator pedagogy & accessibility rules', () {
    test(
      'rejects listening comprehension step without hidden transcript or audio',
      () {
        final mutatedSteps = List<LessonStep>.from(day1Pack.steps);
        final listenIndex = mutatedSteps.indexWhere(
          (step) => step.stepType == LessonStepType.listenForMeaning,
        );
        mutatedSteps[listenIndex] = mutatedSteps[listenIndex].copyWith(
          hideTranscriptUntilAnswered: false,
          clearAudioAssetId: true,
        );

        final result = LessonSchemaValidator.validate(
          day1Pack.copyWith(steps: mutatedSteps),
        );
        expect(result.hasCode('listening_requires_audio'), isTrue);
        expect(
          result.hasCode('listening_transcript_must_be_hidden_initially'),
          isTrue,
        );
      },
    );

    test(
      'rejects invalid detail-question options and detail questions on non-listening steps',
      () {
        final invalidOptionsSteps = List<LessonStep>.from(day1Pack.steps);
        final listenIndex = invalidOptionsSteps.indexWhere(
          (step) => step.stepType == LessonStepType.listenForMeaning,
        );
        invalidOptionsSteps[listenIndex] = invalidOptionsSteps[listenIndex]
            .copyWith(
              detailQuestions: <LessonListeningQuestion>[
                invalidOptionsSteps[listenIndex].detailQuestions.first.copyWith(
                  options: const <String>['Only one option'],
                  correctOptionIndex: 0,
                ),
              ],
            );
        final invalidOptionsResult = LessonSchemaValidator.validate(
          day1Pack.copyWith(steps: invalidOptionsSteps),
        );
        expect(invalidOptionsResult.hasCode('invalid_choice_options'), isTrue);

        final misplacedSteps = List<LessonStep>.from(day1Pack.steps);
        final warmUpIndex = misplacedSteps.indexWhere(
          (step) => step.stepType == LessonStepType.quickRevision,
        );
        misplacedSteps[warmUpIndex] = misplacedSteps[warmUpIndex].copyWith(
          detailQuestions: day1Pack.steps[listenIndex].detailQuestions,
        );
        final misplacedResult = LessonSchemaValidator.validate(
          day1Pack.copyWith(steps: misplacedSteps),
        );
        expect(
          misplacedResult.hasCode('detail_questions_require_listening_choice'),
          isTrue,
        );
      },
    );

    test(
      'rejects invalid dictation/gap-fill items and misplaced dictation items',
      () {
        final dictationIndex = day1Pack.steps.indexWhere(
          (step) => step.stepType == LessonStepType.activeListeningDictation,
        );
        final dictationStep = day1Pack.steps[dictationIndex];

        final invalidItemsSteps = List<LessonStep>.from(day1Pack.steps);
        invalidItemsSteps[dictationIndex] = dictationStep.copyWith(
          dictationItems: <LessonDictationItem>[
            dictationStep.dictationItems.first.copyWith(canonicalAnswer: '   '),
            dictationStep.dictationItems.last.copyWith(
              promptEn: 'Missing blank here.',
            ),
          ],
        );
        final invalidItemsResult = LessonSchemaValidator.validate(
          day1Pack.copyWith(steps: invalidItemsSteps),
        );
        expect(invalidItemsResult.hasCode('missing_dictation_answer'), isTrue);
        expect(
          invalidItemsResult.hasCode('gap_fill_prompt_missing_blank'),
          isTrue,
        );

        final misplacedSteps = List<LessonStep>.from(day1Pack.steps);
        final warmUpIndex = misplacedSteps.indexWhere(
          (step) => step.stepType == LessonStepType.quickRevision,
        );
        misplacedSteps[warmUpIndex] = misplacedSteps[warmUpIndex].copyWith(
          dictationItems: dictationStep.dictationItems,
        );
        final misplacedResult = LessonSchemaValidator.validate(
          day1Pack.copyWith(steps: misplacedSteps),
        );
        expect(
          misplacedResult.hasCode(
            'dictation_items_require_listening_text_input',
          ),
          isTrue,
        );

        final mixedSteps = List<LessonStep>.from(day1Pack.steps);
        mixedSteps[dictationIndex] = dictationStep.copyWith(
          detailQuestions: day1Pack.steps[1].detailQuestions,
        );
        final mixedResult = LessonSchemaValidator.validate(
          day1Pack.copyWith(steps: mixedSteps),
        );
        expect(mixedResult.hasCode('mixed_detail_and_dictation_items'), isTrue);
      },
    );

    test(
      'rejects invalid pronunciation items, missing meaning differences, and misplaced labs',
      () {
        final pronunciationIndex = day1Pack.steps.indexWhere(
          (step) => step.stepType == LessonStepType.pronunciationLab,
        );
        final pronunciationStep = day1Pack.steps[pronunciationIndex];
        final targetSound = pronunciationStep.pronunciationItems[0];
        final minimalPair = pronunciationStep.pronunciationItems[1];

        final invalidItemsSteps = List<LessonStep>.from(day1Pack.steps);
        invalidItemsSteps[pronunciationIndex] = pronunciationStep.copyWith(
          pronunciationItems: <LessonPronunciationItem>[
            targetSound.copyWith(id: minimalPair.id),
            minimalPair.copyWith(
              options: const <String>['fine', 'pine', 'vine'],
              meaningDifferenceEn: '   ',
              meaningDifferenceBn: '   ',
            ),
          ],
        );
        final invalidItemsResult = LessonSchemaValidator.validate(
          day1Pack.copyWith(steps: invalidItemsSteps),
        );
        expect(
          invalidItemsResult.hasCode('duplicate_pronunciation_item_id'),
          isTrue,
        );
        expect(
          invalidItemsResult.hasCode('minimal_pair_requires_two_options'),
          isTrue,
        );
        expect(
          invalidItemsResult.hasCode(
            'minimal_pair_requires_meaning_difference',
          ),
          isTrue,
        );

        final incompleteMeaningSteps = List<LessonStep>.from(day1Pack.steps);
        incompleteMeaningSteps[pronunciationIndex] = pronunciationStep.copyWith(
          pronunciationItems: <LessonPronunciationItem>[
            targetSound.copyWith(meaningDifferenceEn: 'Only English text'),
            minimalPair,
          ],
        );
        final incompleteMeaningResult = LessonSchemaValidator.validate(
          day1Pack.copyWith(steps: incompleteMeaningSteps),
        );
        expect(
          incompleteMeaningResult.hasCode(
            'incomplete_pronunciation_meaning_difference',
          ),
          isTrue,
        );

        final hiddenTranscriptSteps = List<LessonStep>.from(day1Pack.steps);
        hiddenTranscriptSteps[pronunciationIndex] = pronunciationStep.copyWith(
          hideTranscriptUntilAnswered: false,
        );
        final hiddenTranscriptResult = LessonSchemaValidator.validate(
          day1Pack.copyWith(steps: hiddenTranscriptSteps),
        );
        expect(
          hiddenTranscriptResult.hasCode(
            'pronunciation_transcript_must_be_hidden',
          ),
          isTrue,
        );

        final replacedOptionsSteps = List<LessonStep>.from(day1Pack.steps);
        replacedOptionsSteps[pronunciationIndex] = pronunciationStep.copyWith(
          options: const <String>['fine', 'pine'],
          correctOptionIndex: 0,
        );
        final replacedOptionsResult = LessonSchemaValidator.validate(
          day1Pack.copyWith(steps: replacedOptionsSteps),
        );
        expect(
          replacedOptionsResult.hasCode(
            'pronunciation_items_replace_step_options',
          ),
          isTrue,
        );

        final misplacedSteps = List<LessonStep>.from(day1Pack.steps);
        final warmUpIndex = misplacedSteps.indexWhere(
          (step) => step.stepType == LessonStepType.quickRevision,
        );
        misplacedSteps[warmUpIndex] = misplacedSteps[warmUpIndex].copyWith(
          pronunciationItems: pronunciationStep.pronunciationItems,
        );
        final misplacedResult = LessonSchemaValidator.validate(
          day1Pack.copyWith(steps: misplacedSteps),
        );
        expect(
          misplacedResult.hasCode(
            'pronunciation_items_require_pronunciation_lab',
          ),
          isTrue,
        );
      },
    );

    test('requires a canonical answer on legacy text-input steps', () {
      final dictationIndex = day1Pack.steps.indexWhere(
        (step) => step.stepType == LessonStepType.activeListeningDictation,
      );
      final mutatedSteps = List<LessonStep>.from(day1Pack.steps);
      mutatedSteps[dictationIndex] = mutatedSteps[dictationIndex].copyWith(
        dictationItems: const <LessonDictationItem>[],
        clearCanonicalAnswer: true,
      );
      final result = LessonSchemaValidator.validate(
        day1Pack.copyWith(steps: mutatedSteps),
      );
      expect(result.hasCode('missing_canonical_answer'), isTrue);
    });

    test(
      'rejects speaking step without non-recording fallback and shadowing without chunks',
      () {
        final mutatedSteps = List<LessonStep>.from(day1Pack.steps);
        final shadowIndex = mutatedSteps.indexWhere(
          (step) => step.stepType == LessonStepType.shadowing,
        );
        mutatedSteps[shadowIndex] = mutatedSteps[shadowIndex].copyWith(
          clearNonRecordingFallback: true,
          practiceChunks: const <String>['Only one chunk'],
        );

        final result = LessonSchemaValidator.validate(
          day1Pack.copyWith(steps: mutatedSteps),
        );
        expect(
          result.hasCode('speaking_requires_non_recording_fallback'),
          isTrue,
        );
        expect(result.hasCode('shadowing_requires_chunks'), isTrue);
      },
    );

    test(
      'rejects invalid guided speaking stages and misplaced stage fields',
      () {
        final mutatedSteps = List<LessonStep>.from(day1Pack.steps);
        final twisterIndex = mutatedSteps.indexWhere(
          (step) => step.stepType == LessonStepType.tongueTwister,
        );
        final twister = mutatedSteps[twisterIndex];
        mutatedSteps[twisterIndex] = twister.copyWith(
          speakingStages: <LessonSpeakingStage>[
            twister.speakingStages[1].copyWith(
              id: twister.speakingStages[0].id,
            ),
            twister.speakingStages[0],
          ],
        );

        final shadowIndex = mutatedSteps.indexWhere(
          (step) => step.stepType == LessonStepType.shadowing,
        );
        final shadowing = mutatedSteps[shadowIndex];
        mutatedSteps[shadowIndex] = shadowing.copyWith(
          speakingStages: shadowing.speakingStages.sublist(0, 2),
        );

        final warmUpIndex = mutatedSteps.indexWhere(
          (step) => step.stepType == LessonStepType.quickRevision,
        );
        mutatedSteps[warmUpIndex] = mutatedSteps[warmUpIndex].copyWith(
          speakingStages: twister.speakingStages,
        );

        final result = LessonSchemaValidator.validate(
          day1Pack.copyWith(steps: mutatedSteps),
        );
        expect(result.hasCode('duplicate_speaking_stage_id'), isTrue);
        expect(result.hasCode('tongue_twister_stages_invalid'), isTrue);
        expect(result.hasCode('shadowing_stages_invalid'), isTrue);
        expect(
          result.hasCode('speaking_stages_require_twister_or_shadowing'),
          isTrue,
        );
      },
    );

    test(
      'rejects word-order step missing tokens, duplicate prompts, and invalid choice indices',
      () {
        final mutatedSteps = List<LessonStep>.from(day1Pack.steps);

        final wordOrderIndex = mutatedSteps.indexWhere(
          (step) => step.interactionType == ExerciseInteractionType.wordOrder,
        );
        mutatedSteps[wordOrderIndex] = mutatedSteps[wordOrderIndex].copyWith(
          wordBank: const <String>['Nice', 'to', 'meet'],
        );

        final choiceIndex = mutatedSteps.indexWhere(
          (step) =>
              step.interactionType == ExerciseInteractionType.singleChoice,
        );
        mutatedSteps[choiceIndex] = mutatedSteps[choiceIndex].copyWith(
          correctOptionIndex: 99,
        );
        mutatedSteps[choiceIndex + 1] = mutatedSteps[choiceIndex + 1].copyWith(
          promptEn: mutatedSteps[choiceIndex].promptEn,
        );

        final result = LessonSchemaValidator.validate(
          day1Pack.copyWith(steps: mutatedSteps),
        );
        expect(result.hasCode('word_bank_missing_answer_tokens'), isTrue);
        expect(result.hasCode('choice_answer_out_of_range'), isTrue);
        expect(result.hasCode('duplicate_step_prompt'), isTrue);
      },
    );
  });

  group('Content review publication gate & repository errors', () {
    test(
      'allows internal draft when publish gate is off, but blocks unapproved content for learners',
      () async {
        final draftPack = day1Pack.copyWith(
          reviewMetadata: day1Pack.reviewMetadata.copyWith(
            publicationStatus: PublicationStatus.draft,
            banglaReviewStatus: ReviewDecision.pending,
            clearBanglaReviewer: true,
          ),
        );

        expect(
          LessonSchemaValidator.validate(
            draftPack,
            requireLearnerPublishable: false,
          ).isValid,
          isTrue,
        );
        expect(
          LessonSchemaValidator.validate(
            draftPack,
            requireLearnerPublishable: true,
          ).hasCode('unapproved_content_not_publishable'),
          isTrue,
        );

        // Marking published with pending Bangla review or pending audio must fail even without flag
        final prematurelyPublished = draftPack.copyWith(
          reviewMetadata: draftPack.reviewMetadata.copyWith(
            publicationStatus: PublicationStatus.published,
          ),
          audioAssets: <AudioAssetRef>[
            day1Pack.audioAssets.first.copyWith(
              reviewStatus: ReviewDecision.pending,
            ),
            ...day1Pack.audioAssets.skip(1),
          ],
        );
        final prematureResult = LessonSchemaValidator.validate(
          prematurelyPublished,
        );
        expect(
          prematureResult.hasCode('unapproved_content_not_publishable'),
          isTrue,
        );
        expect(
          prematureResult.hasCode('unapproved_audio_not_publishable'),
          isTrue,
        );

        // Repository refuses to serve unapproved drafts to learners
        final memoryRepo = InMemoryLessonRepository(<String, LessonPack>{
          draftPack.id: draftPack,
        });
        await expectLater(
          memoryRepo.loadPublishedLesson(draftPack.id),
          throwsA(isA<LessonLoadException>()),
        );

        // Missing asset throws LessonLoadException
        final assetRepo = LocalAssetLessonRepository();
        await expectLater(
          assetRepo.loadPublishedLesson('nonexistent_lesson_id'),
          throwsA(isA<LessonLoadException>()),
        );
      },
    );

    test('throws LessonFormatException on malformed JSON or unknown enum', () {
      final badJson = Map<String, Object?>.from(day1Pack.toJson())
        ..['level'] = 'unknown_cefr_level';
      expect(
        () => LessonPack.fromJson(badJson),
        throwsA(isA<LessonFormatException>()),
      );

      final wrongTypeJson = Map<String, Object?>.from(day1Pack.toJson())
        ..['dayNumber'] = 'one';
      expect(
        () => LessonPack.fromJson(wrongTypeJson),
        throwsA(isA<LessonFormatException>()),
      );
    });
  });
}
