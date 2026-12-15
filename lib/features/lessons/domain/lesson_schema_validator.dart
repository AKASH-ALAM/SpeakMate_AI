import 'package:flutter/foundation.dart';
import 'package:speakmate_ai/features/lessons/domain/lesson_models.dart';

@immutable
class LessonValidationIssue {
  const LessonValidationIssue({
    required this.code,
    required this.fieldPath,
    required this.message,
  });

  final String code;
  final String fieldPath;
  final String message;

  @override
  String toString() => '[$code] $fieldPath: $message';
}

@immutable
class LessonValidationResult {
  const LessonValidationResult(this.issues);

  final List<LessonValidationIssue> issues;

  bool get isValid => issues.isEmpty;

  bool hasCode(String code) => issues.any((issue) => issue.code == code);
}

abstract final class LessonSchemaValidator {
  static const int supportedSchemaVersion = 1;

  static LessonValidationResult validate(
    LessonPack pack, {
    bool requireLearnerPublishable = false,
  }) {
    final issues = <LessonValidationIssue>[];

    void addIssue(String code, String fieldPath, String message) {
      issues.add(
        LessonValidationIssue(
          code: code,
          fieldPath: fieldPath,
          message: message,
        ),
      );
    }

    void requireNonEmpty(String value, String fieldPath) {
      if (value.trim().isEmpty) {
        addIssue(
          'empty_required_field',
          fieldPath,
          'Required text field must not be empty.',
        );
      }
    }

    // 1. Core lesson fields & schedule
    if (pack.schemaVersion != supportedSchemaVersion) {
      addIssue(
        'unsupported_schema_version',
        'schemaVersion',
        'Expected schemaVersion $supportedSchemaVersion, got ${pack.schemaVersion}.',
      );
    }

    requireNonEmpty(pack.id, 'id');
    requireNonEmpty(pack.unitId, 'unitId');
    requireNonEmpty(pack.titleEn, 'titleEn');
    requireNonEmpty(pack.titleBn, 'titleBn');
    requireNonEmpty(pack.objectiveEn, 'objectiveEn');
    requireNonEmpty(pack.objectiveBn, 'objectiveBn');
    requireNonEmpty(pack.successCriterionEn, 'successCriterionEn');
    requireNonEmpty(pack.successCriterionBn, 'successCriterionBn');
    requireNonEmpty(pack.pronunciationTargetEn, 'pronunciationTargetEn');
    requireNonEmpty(pack.pronunciationTargetBn, 'pronunciationTargetBn');
    requireNonEmpty(pack.reviewMetadata.license, 'reviewMetadata.license');
    requireNonEmpty(
      pack.reviewMetadata.authorOrTool,
      'reviewMetadata.authorOrTool',
    );

    if (pack.version < 1) {
      addIssue(
        'invalid_version_or_schedule',
        'version',
        'Lesson version must be at least 1.',
      );
    }
    if (pack.weekNumber < 1) {
      addIssue(
        'invalid_version_or_schedule',
        'weekNumber',
        'weekNumber must be at least 1.',
      );
    }
    if (pack.dayNumber < 1) {
      addIssue(
        'invalid_version_or_schedule',
        'dayNumber',
        'dayNumber must be at least 1.',
      );
    }
    if (pack.estimatedMinutes < 10 || pack.estimatedMinutes > 60) {
      addIssue(
        'invalid_version_or_schedule',
        'estimatedMinutes',
        'estimatedMinutes must be between 10 and 60.',
      );
    }

    // 2. Prerequisites
    final seenPrerequisites = <String>{};
    for (var i = 0; i < pack.prerequisiteIds.length; i++) {
      final prereq = pack.prerequisiteIds[i].trim();
      final path = 'prerequisiteIds[$i]';
      if (prereq.isEmpty) {
        addIssue(
          'empty_required_field',
          path,
          'Prerequisite ID must not be empty.',
        );
        continue;
      }
      if (prereq == pack.id.trim()) {
        addIssue(
          'self_prerequisite',
          path,
          'Lesson cannot list itself as a prerequisite.',
        );
      }
      if (!seenPrerequisites.add(prereq)) {
        addIssue(
          'duplicate_prerequisite',
          path,
          'Duplicate prerequisite ID "$prereq".',
        );
      }
    }
    if (pack.dayNumber > 1 && pack.prerequisiteIds.isEmpty) {
      addIssue(
        'missing_prerequisite_for_non_initial_day',
        'prerequisiteIds',
        'Lessons after Day 1 must declare at least one prerequisite ID.',
      );
    }

    // 3. Audio assets
    final audioAssetIds = <String>{};
    final audioAssetKeys = <String>{};
    for (var i = 0; i < pack.audioAssets.length; i++) {
      final asset = pack.audioAssets[i];
      final path = 'audioAssets[$i]';
      final normalizedId = asset.id.trim();
      final normalizedKey = asset.assetKey.trim();

      if (normalizedId.isEmpty) {
        addIssue(
          'empty_required_field',
          '$path.id',
          'Audio asset ID must not be empty.',
        );
      } else if (!audioAssetIds.add(normalizedId)) {
        addIssue(
          'duplicate_audio_asset_id',
          '$path.id',
          'Duplicate audio asset ID "$normalizedId".',
        );
      }

      if (normalizedKey.isEmpty) {
        addIssue(
          'empty_required_field',
          '$path.assetKey',
          'Audio asset key must not be empty.',
        );
      } else if (!audioAssetKeys.add(normalizedKey)) {
        addIssue(
          'duplicate_audio_asset_key',
          '$path.assetKey',
          'Duplicate audio asset key "$normalizedKey".',
        );
      }

      if (asset.language.trim().isEmpty ||
          asset.locale.trim().isEmpty ||
          asset.transcriptEn.trim().isEmpty ||
          asset.translationBn.trim().isEmpty ||
          asset.license.trim().isEmpty ||
          asset.scriptVersion < 1 ||
          asset.durationMs <= 0) {
        addIssue(
          'invalid_audio_metadata',
          path,
          'Audio asset must include valid language, locale, transcript, translation, license, scriptVersion >= 1, and durationMs > 0.',
        );
      }
    }

    // 4. Vocabulary load & uniqueness
    final isEarlyLevel =
        pack.level == CefrInspiredLevel.preA1 ||
        pack.level == CefrInspiredLevel.a1;
    if (isEarlyLevel) {
      if (pack.targetVocabulary.length < 6 ||
          pack.targetVocabulary.length > 10) {
        addIssue(
          'invalid_vocabulary_count',
          'targetVocabulary',
          'Pre-A1 and A1 lessons must include between 6 and 10 target vocabulary items.',
        );
      }
    } else if (pack.targetVocabulary.isEmpty) {
      addIssue(
        'invalid_vocabulary_count',
        'targetVocabulary',
        'Lesson must include at least 1 target vocabulary item.',
      );
    }

    final vocabIds = <String>{};
    final vocabTerms = <String>{};
    for (var i = 0; i < pack.targetVocabulary.length; i++) {
      final entry = pack.targetVocabulary[i];
      final path = 'targetVocabulary[$i]';
      final normalizedId = entry.id.trim();
      final normalizedTerm = entry.termEn.trim().toLowerCase();

      if (normalizedId.isEmpty) {
        addIssue(
          'empty_required_field',
          '$path.id',
          'Vocabulary ID must not be empty.',
        );
      } else if (!vocabIds.add(normalizedId)) {
        addIssue(
          'duplicate_vocabulary_id',
          '$path.id',
          'Duplicate vocabulary ID "$normalizedId".',
        );
      }

      requireNonEmpty(entry.termEn, '$path.termEn');
      if (normalizedTerm.isNotEmpty && !vocabTerms.add(normalizedTerm)) {
        addIssue(
          'duplicate_vocabulary_term',
          '$path.termEn',
          'Duplicate vocabulary term "${entry.termEn}".',
        );
      }

      requireNonEmpty(entry.meaningBn, '$path.meaningBn');
      requireNonEmpty(entry.phoneticHint, '$path.phoneticHint');
      requireNonEmpty(entry.registerNote, '$path.registerNote');
      requireNonEmpty(entry.exampleEn, '$path.exampleEn');
      requireNonEmpty(entry.exampleBn, '$path.exampleBn');

      if (entry.audioAssetId != null &&
          !audioAssetIds.contains(entry.audioAssetId)) {
        addIssue(
          'missing_audio_asset_reference',
          '$path.audioAssetId',
          'Referenced audio asset "${entry.audioAssetId}" does not exist in audioAssets.',
        );
      }
    }

    // 5. Grammar focus
    requireNonEmpty(pack.grammarFocus.id, 'grammarFocus.id');
    requireNonEmpty(pack.grammarFocus.titleEn, 'grammarFocus.titleEn');
    requireNonEmpty(
      pack.grammarFocus.explanationEn,
      'grammarFocus.explanationEn',
    );
    requireNonEmpty(
      pack.grammarFocus.explanationBn,
      'grammarFocus.explanationBn',
    );
    requireNonEmpty(
      pack.grammarFocus.patternTemplate,
      'grammarFocus.patternTemplate',
    );

    if (pack.grammarFocus.examples.length < 2) {
      addIssue(
        'invalid_grammar_examples',
        'grammarFocus.examples',
        'Grammar focus must include at least 2 bilingual examples.',
      );
    } else {
      for (var i = 0; i < pack.grammarFocus.examples.length; i++) {
        final example = pack.grammarFocus.examples[i];
        if (example.english.trim().isEmpty || example.bangla.trim().isEmpty) {
          addIssue(
            'invalid_grammar_examples',
            'grammarFocus.examples[$i]',
            'Grammar examples must include non-empty English and Bangla text.',
          );
        }
      }
    }

    // 6. Steps & exercise rules
    if (pack.steps.isEmpty) {
      addIssue(
        'empty_lesson_steps',
        'steps',
        'Lesson must include at least one activity step.',
      );
    }

    final seenStepIds = <String>{};
    final seenStepPrompts = <String>{};
    for (var i = 0; i < pack.steps.length; i++) {
      final step = pack.steps[i];
      final path = 'steps[$i]';
      final normalizedId = step.id.trim();

      if (normalizedId.isEmpty) {
        addIssue(
          'empty_required_field',
          '$path.id',
          'Step ID must not be empty.',
        );
      } else if (!seenStepIds.add(normalizedId)) {
        addIssue(
          'duplicate_step_id',
          '$path.id',
          'Duplicate step ID "$normalizedId".',
        );
      }

      if (step.stepOrder != i + 1) {
        addIssue(
          'non_sequential_step_order',
          '$path.stepOrder',
          'Expected stepOrder ${i + 1}, got ${step.stepOrder}.',
        );
      }

      if (step.targetMinutes < 1) {
        addIssue(
          'invalid_version_or_schedule',
          '$path.targetMinutes',
          'targetMinutes must be at least 1.',
        );
      }
      if (step.difficulty < 1 || step.difficulty > 5) {
        addIssue(
          'invalid_version_or_schedule',
          '$path.difficulty',
          'difficulty must be between 1 and 5.',
        );
      }

      requireNonEmpty(step.titleEn, '$path.titleEn');
      requireNonEmpty(step.promptEn, '$path.promptEn');
      requireNonEmpty(step.explanationBn, '$path.explanationBn');
      requireNonEmpty(step.subskill, '$path.subskill');
      requireNonEmpty(step.feedbackOnSuccessEn, '$path.feedbackOnSuccessEn');
      requireNonEmpty(step.feedbackOnSuccessBn, '$path.feedbackOnSuccessBn');

      final normalizedPrompt = step.promptEn.trim().toLowerCase();
      if (normalizedPrompt.isNotEmpty &&
          !seenStepPrompts.add(normalizedPrompt)) {
        addIssue(
          'duplicate_step_prompt',
          '$path.promptEn',
          'Duplicate exercise prompt found within lesson.',
        );
      }

      if (step.audioAssetId != null &&
          !audioAssetIds.contains(step.audioAssetId)) {
        addIssue(
          'missing_audio_asset_reference',
          '$path.audioAssetId',
          'Referenced audio asset "${step.audioAssetId}" does not exist in audioAssets.',
        );
      }

      for (var v = 0; v < step.targetVocabIds.length; v++) {
        final vocabId = step.targetVocabIds[v];
        if (!vocabIds.contains(vocabId)) {
          addIssue(
            'missing_vocabulary_reference',
            '$path.targetVocabIds[$v]',
            'Referenced vocabulary ID "$vocabId" does not exist in targetVocabulary.',
          );
        }
      }

      // Listening comprehension rules
      if (step.stepType.isListeningComprehension) {
        if (step.audioAssetId == null || step.audioAssetId!.trim().isEmpty) {
          addIssue(
            'listening_requires_audio',
            '$path.audioAssetId',
            'Listening comprehension steps must reference an audio asset.',
          );
        }
        if (!step.hideTranscriptUntilAnswered) {
          addIssue(
            'listening_transcript_must_be_hidden_initially',
            '$path.hideTranscriptUntilAnswered',
            'Listening steps must hide the transcript until after the learner attempts an answer.',
          );
        }
      }

      // Detail questions follow the main-idea check on a listening step.
      if (step.detailQuestions.isNotEmpty) {
        if (!step.stepType.isListeningComprehension ||
            step.interactionType != ExerciseInteractionType.singleChoice ||
            step.audioAssetId == null ||
            step.audioAssetId!.trim().isEmpty) {
          addIssue(
            'detail_questions_require_listening_choice',
            '$path.detailQuestions',
            'Detail questions require a single-choice listening step with an audio asset.',
          );
        }

        final detailQuestionIds = <String>{};
        for (var d = 0; d < step.detailQuestions.length; d++) {
          final question = step.detailQuestions[d];
          final questionPath = '$path.detailQuestions[$d]';
          final normalizedQuestionId = question.id.trim();
          if (normalizedQuestionId.isEmpty) {
            addIssue(
              'empty_required_field',
              '$questionPath.id',
              'Detail question ID must not be empty.',
            );
          } else if (!detailQuestionIds.add(normalizedQuestionId)) {
            addIssue(
              'duplicate_detail_question_id',
              '$questionPath.id',
              'Duplicate detail question ID "$normalizedQuestionId".',
            );
          }
          requireNonEmpty(question.promptEn, '$questionPath.promptEn');
          requireNonEmpty(
            question.feedbackOnSuccessEn,
            '$questionPath.feedbackOnSuccessEn',
          );
          requireNonEmpty(
            question.feedbackOnSuccessBn,
            '$questionPath.feedbackOnSuccessBn',
          );
          requireNonEmpty(
            question.explanationBn,
            '$questionPath.explanationBn',
          );
          _validateOptions(
            options: question.options,
            correctIndex: question.correctOptionIndex,
            minCount: 2,
            maxCount: 4,
            fieldPath: questionPath,
            addIssue: addIssue,
          );
        }
      }

      // Dictation and gap-fill items belong to a listening text-input step.
      if (step.dictationItems.isNotEmpty) {
        if (!step.stepType.isListeningComprehension ||
            step.interactionType != ExerciseInteractionType.textInput ||
            step.audioAssetId == null ||
            step.audioAssetId!.trim().isEmpty) {
          addIssue(
            'dictation_items_require_listening_text_input',
            '$path.dictationItems',
            'Dictation and gap-fill items require a text-input listening step with an audio asset.',
          );
        }
        if (step.detailQuestions.isNotEmpty) {
          addIssue(
            'mixed_detail_and_dictation_items',
            '$path.dictationItems',
            'A listening step cannot mix detailQuestions and dictationItems.',
          );
        }

        final dictationItemIds = <String>{};
        for (var d = 0; d < step.dictationItems.length; d++) {
          final item = step.dictationItems[d];
          final itemPath = '$path.dictationItems[$d]';
          final normalizedItemId = item.id.trim();
          if (normalizedItemId.isEmpty) {
            addIssue(
              'empty_required_field',
              '$itemPath.id',
              'Dictation item ID must not be empty.',
            );
          } else if (!dictationItemIds.add(normalizedItemId)) {
            addIssue(
              'duplicate_dictation_item_id',
              '$itemPath.id',
              'Duplicate dictation item ID "$normalizedItemId".',
            );
          }
          requireNonEmpty(item.promptEn, '$itemPath.promptEn');
          if (item.kind == LessonDictationItemKind.gapFill &&
              '____'.allMatches(item.promptEn).length != 1) {
            addIssue(
              'gap_fill_prompt_missing_blank',
              '$itemPath.promptEn',
              'Gap-fill prompts must include exactly one "____" blank.',
            );
          }
          if (item.canonicalAnswer.trim().isEmpty) {
            addIssue(
              'missing_dictation_answer',
              '$itemPath.canonicalAnswer',
              'Dictation and gap-fill items must provide a non-empty canonicalAnswer.',
            );
          }
          for (var a = 0; a < item.acceptedVariants.length; a++) {
            if (item.acceptedVariants[a].trim().isEmpty) {
              addIssue(
                'empty_accepted_variant',
                '$itemPath.acceptedVariants[$a]',
                'Accepted answer variants must not contain empty strings.',
              );
            }
          }
          requireNonEmpty(
            item.feedbackOnSuccessEn,
            '$itemPath.feedbackOnSuccessEn',
          );
          requireNonEmpty(
            item.feedbackOnSuccessBn,
            '$itemPath.feedbackOnSuccessBn',
          );
          requireNonEmpty(item.explanationBn, '$itemPath.explanationBn');
        }
      }

      // Target-sound and minimal-pair checks belong to a pronunciation lab
      // single-choice step with an audio example and hidden transcript.
      if (step.pronunciationItems.isNotEmpty) {
        if (step.stepType != LessonStepType.pronunciationLab ||
            step.interactionType != ExerciseInteractionType.singleChoice ||
            step.audioAssetId == null ||
            step.audioAssetId!.trim().isEmpty) {
          addIssue(
            'pronunciation_items_require_pronunciation_lab',
            '$path.pronunciationItems',
            'Pronunciation items require a single-choice pronunciation_lab step with an audio asset.',
          );
        }
        if (!step.hideTranscriptUntilAnswered) {
          addIssue(
            'pronunciation_transcript_must_be_hidden',
            '$path.hideTranscriptUntilAnswered',
            'Pronunciation lab items must hide the transcript until all checks are completed.',
          );
        }

        final pronunciationItemIds = <String>{};
        for (var p = 0; p < step.pronunciationItems.length; p++) {
          final item = step.pronunciationItems[p];
          final itemPath = '$path.pronunciationItems[$p]';
          final normalizedItemId = item.id.trim();
          if (normalizedItemId.isEmpty) {
            addIssue(
              'empty_required_field',
              '$itemPath.id',
              'Pronunciation item ID must not be empty.',
            );
          } else if (!pronunciationItemIds.add(normalizedItemId)) {
            addIssue(
              'duplicate_pronunciation_item_id',
              '$itemPath.id',
              'Duplicate pronunciation item ID "$normalizedItemId".',
            );
          }
          requireNonEmpty(item.soundFocusEn, '$itemPath.soundFocusEn');
          requireNonEmpty(item.promptEn, '$itemPath.promptEn');
          requireNonEmpty(
            item.feedbackOnSuccessEn,
            '$itemPath.feedbackOnSuccessEn',
          );
          requireNonEmpty(
            item.feedbackOnSuccessBn,
            '$itemPath.feedbackOnSuccessBn',
          );
          requireNonEmpty(item.explanationBn, '$itemPath.explanationBn');

          if (item.kind == LessonPronunciationItemKind.minimalPair) {
            if (item.options.length != 2) {
              addIssue(
                'minimal_pair_requires_two_options',
                '$itemPath.options',
                'Minimal-pair checks must provide exactly 2 contrasting word options.',
              );
            }
            if ((item.meaningDifferenceEn?.trim().isEmpty ?? true) ||
                (item.meaningDifferenceBn?.trim().isEmpty ?? true)) {
              addIssue(
                'minimal_pair_requires_meaning_difference',
                itemPath,
                'Minimal-pair checks must include both English and Bangla meaning differences.',
              );
            }
          } else {
            final hasMeaningEn =
                item.meaningDifferenceEn?.trim().isNotEmpty ?? false;
            final hasMeaningBn =
                item.meaningDifferenceBn?.trim().isNotEmpty ?? false;
            if (hasMeaningEn != hasMeaningBn) {
              addIssue(
                'incomplete_pronunciation_meaning_difference',
                itemPath,
                'Pronunciation meaning differences must provide both English and Bangla text or neither.',
              );
            }
          }

          _validateOptions(
            options: item.options,
            correctIndex: item.correctOptionIndex,
            minCount: 2,
            maxCount: 4,
            fieldPath: itemPath,
            addIssue: addIssue,
          );
        }
      }

      // Guided tongue twister and shadowing flows. Stages are optional so
      // legacy speaking steps keep working, but when present they must match
      // the pedagogy order for the activity type.
      if (step.speakingStages.isNotEmpty) {
        if (step.interactionType != ExerciseInteractionType.speakingPrompt ||
            (step.stepType != LessonStepType.tongueTwister &&
                step.stepType != LessonStepType.shadowing)) {
          addIssue(
            'speaking_stages_require_twister_or_shadowing',
            '$path.speakingStages',
            'Guided speaking stages are only valid on tongue twister or shadowing speaking prompt steps.',
          );
        }

        final stageIds = <String>{};
        for (var s = 0; s < step.speakingStages.length; s++) {
          final stage = step.speakingStages[s];
          final stagePath = '$path.speakingStages[$s]';
          final normalizedStageId = stage.id.trim();
          if (normalizedStageId.isEmpty) {
            addIssue(
              'empty_required_field',
              '$stagePath.id',
              'Speaking stage ID must not be empty.',
            );
          } else if (!stageIds.add(normalizedStageId)) {
            addIssue(
              'duplicate_speaking_stage_id',
              '$stagePath.id',
              'Duplicate speaking stage ID "$normalizedStageId".',
            );
          }
          requireNonEmpty(stage.titleEn, '$stagePath.titleEn');
          requireNonEmpty(stage.instructionEn, '$stagePath.instructionEn');
          requireNonEmpty(stage.instructionBn, '$stagePath.instructionBn');
          final focusEn = stage.focusEn;
          if (focusEn != null) {
            requireNonEmpty(focusEn, '$stagePath.focusEn');
          }
        }

        if (step.stepType == LessonStepType.tongueTwister) {
          final kinds = step.speakingStages.map((stage) => stage.kind).toList();
          final matchesPedagogy =
              kinds.length == 2 &&
              kinds[0] == LessonSpeakingStageKind.slowAndClear &&
              kinds[1] == LessonSpeakingStageKind.naturalSpeed;
          if (!matchesPedagogy) {
            addIssue(
              'tongue_twister_stages_invalid',
              '$path.speakingStages',
              'Tongue twister guided stages must be slow_and_clear followed by natural_speed.',
            );
          }
        } else if (step.stepType == LessonStepType.shadowing) {
          final kinds = step.speakingStages.map((stage) => stage.kind).toList();
          final matchesPedagogy =
              kinds.length == 3 &&
              kinds[0] == LessonSpeakingStageKind.listen &&
              kinds[1] == LessonSpeakingStageKind.chunkPractice &&
              kinds[2] == LessonSpeakingStageKind.shadowAlong;
          if (!matchesPedagogy) {
            addIssue(
              'shadowing_stages_invalid',
              '$path.speakingStages',
              'Shadowing guided stages must be listen, chunk_practice, then shadow_along.',
            );
          }
        }
      }

      // Interaction type rules
      switch (step.interactionType) {
        case ExerciseInteractionType.singleChoice:
          if (step.pronunciationItems.isEmpty) {
            _validateOptions(
              options: step.options,
              correctIndex: step.correctOptionIndex,
              minCount: 2,
              maxCount: 5,
              fieldPath: path,
              addIssue: addIssue,
            );
          } else if (step.options.isNotEmpty ||
              step.correctOptionIndex != null) {
            addIssue(
              'pronunciation_items_replace_step_options',
              '$path.options',
              'A pronunciation lab with pronunciationItems must leave step options empty and correctOptionIndex null.',
            );
          }
        case ExerciseInteractionType.textInput:
          if (step.dictationItems.isEmpty &&
              (step.canonicalAnswer == null ||
                  step.canonicalAnswer!.trim().isEmpty)) {
            addIssue(
              'missing_canonical_answer',
              '$path.canonicalAnswer',
              'Text input step must provide a non-empty canonicalAnswer.',
            );
          }
          for (var a = 0; a < step.acceptedVariants.length; a++) {
            if (step.acceptedVariants[a].trim().isEmpty) {
              addIssue(
                'empty_accepted_variant',
                '$path.acceptedVariants[$a]',
                'Accepted answer variants must not contain empty strings.',
              );
            }
          }
        case ExerciseInteractionType.wordOrder:
          final answer = step.canonicalAnswer?.trim() ?? '';
          if (answer.isEmpty) {
            addIssue(
              'missing_canonical_answer',
              '$path.canonicalAnswer',
              'Word-order step must provide a non-empty canonicalAnswer.',
            );
          } else {
            if (step.wordBank.length < 2) {
              addIssue(
                'word_bank_missing_answer_tokens',
                '$path.wordBank',
                'Word-order step must provide at least 2 tokens in wordBank.',
              );
            } else {
              final requiredTokens = _tokenizeCounts(answer);
              final availableTokens = _tokenizeCounts(step.wordBank.join(' '));
              for (final entry in requiredTokens.entries) {
                final available = availableTokens[entry.key] ?? 0;
                if (available < entry.value) {
                  addIssue(
                    'word_bank_missing_answer_tokens',
                    '$path.wordBank',
                    'wordBank is missing token "${entry.key}" required by canonicalAnswer.',
                  );
                }
              }
            }
          }
          for (var a = 0; a < step.acceptedVariants.length; a++) {
            if (step.acceptedVariants[a].trim().isEmpty) {
              addIssue(
                'empty_accepted_variant',
                '$path.acceptedVariants[$a]',
                'Accepted answer variants must not contain empty strings.',
              );
            }
          }
        case ExerciseInteractionType.summaryReview:
          if (step.keyTakeaways.length < 2 ||
              step.keyTakeaways.any((item) => item.trim().isEmpty)) {
            addIssue(
              'empty_required_field',
              '$path.keyTakeaways',
              'Summary review step must include at least 2 non-empty key takeaways.',
            );
          }
        case ExerciseInteractionType.speakingPrompt:
          break;
      }

      // Speaking & non-recording accessibility rules
      if (step.stepType.isSpeakingActivity) {
        final fallback = step.nonRecordingFallback;
        if (fallback == null) {
          addIssue(
            'speaking_requires_non_recording_fallback',
            '$path.nonRecordingFallback',
            'Every speaking activity must include a non-recording accessibility fallback.',
          );
        } else {
          final fallbackValid = _isValidNonRecordingFallback(fallback);
          if (!fallbackValid) {
            addIssue(
              'invalid_non_recording_fallback',
              '$path.nonRecordingFallback',
              'Non-recording fallback must have non-empty prompts, explanation, 2–4 distinct options, and a valid correctOptionIndex.',
            );
          }
        }

        if (step.stepType == LessonStepType.tongueTwister ||
            step.stepType == LessonStepType.shadowing) {
          if (step.audioAssetId == null ||
              step.audioAssetId!.trim().isEmpty ||
              step.targetPhraseEn == null ||
              step.targetPhraseEn!.trim().isEmpty) {
            addIssue(
              'speaking_requires_audio_and_phrase',
              path,
              'Tongue twister and shadowing steps must define both audioAssetId and targetPhraseEn.',
            );
          }
        }

        if (step.stepType == LessonStepType.shadowing) {
          if (step.practiceChunks.length < 2 ||
              step.practiceChunks.any((chunk) => chunk.trim().isEmpty)) {
            addIssue(
              'shadowing_requires_chunks',
              '$path.practiceChunks',
              'Shadowing step must include at least 2 non-empty practiceChunks for chunk-by-chunk imitation.',
            );
          }
        }

        if (step.stepType == LessonStepType.aiRoleplay) {
          final scenario = step.roleplayScenario;
          final hasValidScenario =
              scenario != null &&
              scenario.settingEn.trim().isNotEmpty &&
              scenario.settingBn.trim().isNotEmpty &&
              scenario.tutorRole.trim().isNotEmpty &&
              scenario.learnerGoalEn.trim().isNotEmpty &&
              scenario.learnerGoalBn.trim().isNotEmpty &&
              scenario.sampleTurns.length >= 2 &&
              scenario.sampleTurns.every(
                (turn) =>
                    turn.speaker.trim().isNotEmpty &&
                    turn.english.trim().isNotEmpty &&
                    turn.banglaHint.trim().isNotEmpty,
              );
          if (!hasValidScenario) {
            addIssue(
              'roleplay_requires_scenario',
              '$path.roleplayScenario',
              'AI roleplay step must include a complete roleplayScenario with at least 2 guided sampleTurns.',
            );
          }
        }
      }
    }

    // 7. Content review & learner publication gate
    final review = pack.reviewMetadata;
    if (requireLearnerPublishable || review.isLearnerVisible) {
      final hasAllReviewsApproved =
          review.isLearnerVisible &&
          review.englishReviewStatus == ReviewDecision.approved &&
          review.banglaReviewStatus == ReviewDecision.approved &&
          review.audioReviewStatus == ReviewDecision.approved &&
          (review.englishReviewer?.trim().isNotEmpty ?? false) &&
          (review.banglaReviewer?.trim().isNotEmpty ?? false) &&
          (review.audioReviewer?.trim().isNotEmpty ?? false);

      if (!hasAllReviewsApproved) {
        addIssue(
          'unapproved_content_not_publishable',
          'reviewMetadata',
          'Only lessons with approved English, Bangla, and audio reviews (and named reviewers) may be approved or published for learners.',
        );
      }

      for (var i = 0; i < pack.audioAssets.length; i++) {
        if (pack.audioAssets[i].reviewStatus != ReviewDecision.approved) {
          addIssue(
            'unapproved_audio_not_publishable',
            'audioAssets[$i].reviewStatus',
            'All audio assets in a learner-visible lesson must have reviewStatus == approved.',
          );
        }
      }
    }

    return LessonValidationResult(
      List<LessonValidationIssue>.unmodifiable(issues),
    );
  }

  static void _validateOptions({
    required List<String> options,
    required int? correctIndex,
    required int minCount,
    required int maxCount,
    required String fieldPath,
    required void Function(String code, String path, String message) addIssue,
  }) {
    if (options.length < minCount ||
        options.length > maxCount ||
        options.any((option) => option.trim().isEmpty)) {
      addIssue(
        'invalid_choice_options',
        '$fieldPath.options',
        'Choice step must provide $minCount to $maxCount non-empty options.',
      );
    }

    final seenOptions = <String>{};
    for (var i = 0; i < options.length; i++) {
      final normalized = options[i].trim().toLowerCase();
      if (normalized.isNotEmpty && !seenOptions.add(normalized)) {
        addIssue(
          'duplicate_choice_option',
          '$fieldPath.options[$i]',
          'Duplicate choice option "${options[i]}".',
        );
      }
    }

    if (correctIndex == null ||
        correctIndex < 0 ||
        correctIndex >= options.length) {
      addIssue(
        'choice_answer_out_of_range',
        '$fieldPath.correctOptionIndex',
        'correctOptionIndex must point to a valid option index.',
      );
    }
  }

  static bool _isValidNonRecordingFallback(NonRecordingFallback fallback) {
    if (fallback.promptEn.trim().isEmpty ||
        fallback.promptBn.trim().isEmpty ||
        fallback.explanationBn.trim().isEmpty) {
      return false;
    }
    if (fallback.options.length < 2 ||
        fallback.options.length > 4 ||
        fallback.options.any((option) => option.trim().isEmpty)) {
      return false;
    }
    final normalizedOptions = fallback.options
        .map((option) => option.trim().toLowerCase())
        .toSet();
    if (normalizedOptions.length != fallback.options.length) {
      return false;
    }
    return fallback.correctOptionIndex >= 0 &&
        fallback.correctOptionIndex < fallback.options.length;
  }

  static Map<String, int> _tokenizeCounts(String input) {
    final counts = <String, int>{};
    final tokens = input.trim().split(RegExp(r'\s+'));
    for (final rawToken in tokens) {
      final normalized = rawToken
          .replaceAll(RegExp(r'^[.,!?;:"()]+|[.,!?;:"()]+$'), '')
          .toLowerCase();
      if (normalized.isEmpty) {
        continue;
      }
      counts[normalized] = (counts[normalized] ?? 0) + 1;
    }
    return counts;
  }
}
