import 'package:flutter/foundation.dart';

class LessonFormatException implements Exception {
  const LessonFormatException(this.message);

  final String message;

  @override
  String toString() => 'LessonFormatException: $message';
}

enum CefrInspiredLevel {
  preA1('pre_a1'),
  a1('a1'),
  a2('a2'),
  b1('b1'),
  b2('b2'),
  c1('c1');

  const CefrInspiredLevel(this.wireName);

  final String wireName;

  static CefrInspiredLevel parse(Object? raw, String fieldPath) {
    final value = _requireString(raw, fieldPath);
    for (final item in CefrInspiredLevel.values) {
      if (item.wireName == value) {
        return item;
      }
    }
    throw LessonFormatException(
      'Unknown CefrInspiredLevel "$value" at $fieldPath.',
    );
  }
}

enum LessonSkillCategory {
  listening('listening'),
  speaking('speaking'),
  pronunciation('pronunciation'),
  fluency('fluency'),
  vocabulary('vocabulary'),
  grammar('grammar'),
  reading('reading'),
  writing('writing');

  const LessonSkillCategory(this.wireName);

  final String wireName;

  static LessonSkillCategory parse(Object? raw, String fieldPath) {
    final value = _requireString(raw, fieldPath);
    for (final item in LessonSkillCategory.values) {
      if (item.wireName == value) {
        return item;
      }
    }
    throw LessonFormatException(
      'Unknown LessonSkillCategory "$value" at $fieldPath.',
    );
  }
}

enum LessonStepType {
  quickRevision('quick_revision'),
  listenForMeaning('listen_for_meaning'),
  activeListeningDictation('active_listening_dictation'),
  connectedSpeech('connected_speech'),
  pronunciationLab('pronunciation_lab'),
  tongueTwister('tongue_twister'),
  shadowing('shadowing'),
  sentenceBuilding('sentence_building'),
  aiRoleplay('ai_roleplay'),
  speakWithoutScript('speak_without_script'),
  feedbackAndReview('feedback_and_review');

  const LessonStepType(this.wireName);

  final String wireName;

  bool get isSpeakingActivity =>
      this == LessonStepType.tongueTwister ||
      this == LessonStepType.shadowing ||
      this == LessonStepType.aiRoleplay ||
      this == LessonStepType.speakWithoutScript;

  bool get isListeningComprehension =>
      this == LessonStepType.listenForMeaning ||
      this == LessonStepType.activeListeningDictation;

  static LessonStepType parse(Object? raw, String fieldPath) {
    final value = _requireString(raw, fieldPath);
    for (final item in LessonStepType.values) {
      if (item.wireName == value) {
        return item;
      }
    }
    throw LessonFormatException(
      'Unknown LessonStepType "$value" at $fieldPath.',
    );
  }
}

enum ExerciseInteractionType {
  singleChoice('single_choice'),
  textInput('text_input'),
  wordOrder('word_order'),
  speakingPrompt('speaking_prompt'),
  summaryReview('summary_review');

  const ExerciseInteractionType(this.wireName);

  final String wireName;

  static ExerciseInteractionType parse(Object? raw, String fieldPath) {
    final value = _requireString(raw, fieldPath);
    for (final item in ExerciseInteractionType.values) {
      if (item.wireName == value) {
        return item;
      }
    }
    throw LessonFormatException(
      'Unknown ExerciseInteractionType "$value" at $fieldPath.',
    );
  }
}

enum LessonDictationItemKind {
  gapFill('gap_fill'),
  dictation('dictation');

  const LessonDictationItemKind(this.wireName);

  final String wireName;

  static LessonDictationItemKind parse(Object? raw, String fieldPath) {
    final value = _requireString(raw, fieldPath);
    for (final item in LessonDictationItemKind.values) {
      if (item.wireName == value) {
        return item;
      }
    }
    throw LessonFormatException(
      'Unknown LessonDictationItemKind "$value" at $fieldPath.',
    );
  }
}

enum LessonPronunciationItemKind {
  targetSound('target_sound'),
  minimalPair('minimal_pair');

  const LessonPronunciationItemKind(this.wireName);

  final String wireName;

  static LessonPronunciationItemKind parse(Object? raw, String fieldPath) {
    final value = _requireString(raw, fieldPath);
    for (final item in LessonPronunciationItemKind.values) {
      if (item.wireName == value) {
        return item;
      }
    }
    throw LessonFormatException(
      'Unknown LessonPronunciationItemKind "$value" at $fieldPath.',
    );
  }
}

enum ReviewDecision {
  pending('pending'),
  approved('approved'),
  rejected('rejected');

  const ReviewDecision(this.wireName);

  final String wireName;

  static ReviewDecision parse(Object? raw, String fieldPath) {
    final value = _requireString(raw, fieldPath);
    for (final item in ReviewDecision.values) {
      if (item.wireName == value) {
        return item;
      }
    }
    throw LessonFormatException(
      'Unknown ReviewDecision "$value" at $fieldPath.',
    );
  }
}

enum PublicationStatus {
  draft('draft'),
  inReview('in_review'),
  approved('approved'),
  published('published'),
  retired('retired');

  const PublicationStatus(this.wireName);

  final String wireName;

  static PublicationStatus parse(Object? raw, String fieldPath) {
    final value = _requireString(raw, fieldPath);
    for (final item in PublicationStatus.values) {
      if (item.wireName == value) {
        return item;
      }
    }
    throw LessonFormatException(
      'Unknown PublicationStatus "$value" at $fieldPath.',
    );
  }
}

enum ContentSourceType {
  originalAuthored('original_authored'),
  aiAssistedHumanReviewed('ai_assisted_human_reviewed'),
  licensedThirdParty('licensed_third_party');

  const ContentSourceType(this.wireName);

  final String wireName;

  static ContentSourceType parse(Object? raw, String fieldPath) {
    final value = _requireString(raw, fieldPath);
    for (final item in ContentSourceType.values) {
      if (item.wireName == value) {
        return item;
      }
    }
    throw LessonFormatException(
      'Unknown ContentSourceType "$value" at $fieldPath.',
    );
  }
}

@immutable
class ContentReviewMetadata {
  const ContentReviewMetadata({
    required this.sourceType,
    required this.license,
    required this.authorOrTool,
    this.englishReviewer,
    this.englishReviewStatus = ReviewDecision.pending,
    this.englishReviewedAtIso,
    this.banglaReviewer,
    this.banglaReviewStatus = ReviewDecision.pending,
    this.banglaReviewedAtIso,
    this.audioReviewer,
    this.audioReviewStatus = ReviewDecision.pending,
    this.audioReviewedAtIso,
    this.publicationStatus = PublicationStatus.draft,
  });

  factory ContentReviewMetadata.fromJson(
    Map<String, Object?> json, {
    String path = 'reviewMetadata',
  }) {
    return ContentReviewMetadata(
      sourceType: ContentSourceType.parse(
        json['sourceType'],
        '$path.sourceType',
      ),
      license: _requireString(json['license'], '$path.license'),
      authorOrTool: _requireString(json['authorOrTool'], '$path.authorOrTool'),
      englishReviewer: _optionalString(
        json['englishReviewer'],
        '$path.englishReviewer',
      ),
      englishReviewStatus: ReviewDecision.parse(
        json['englishReviewStatus'],
        '$path.englishReviewStatus',
      ),
      englishReviewedAtIso: _optionalString(
        json['englishReviewedAtIso'],
        '$path.englishReviewedAtIso',
      ),
      banglaReviewer: _optionalString(
        json['banglaReviewer'],
        '$path.banglaReviewer',
      ),
      banglaReviewStatus: ReviewDecision.parse(
        json['banglaReviewStatus'],
        '$path.banglaReviewStatus',
      ),
      banglaReviewedAtIso: _optionalString(
        json['banglaReviewedAtIso'],
        '$path.banglaReviewedAtIso',
      ),
      audioReviewer: _optionalString(
        json['audioReviewer'],
        '$path.audioReviewer',
      ),
      audioReviewStatus: ReviewDecision.parse(
        json['audioReviewStatus'],
        '$path.audioReviewStatus',
      ),
      audioReviewedAtIso: _optionalString(
        json['audioReviewedAtIso'],
        '$path.audioReviewedAtIso',
      ),
      publicationStatus: PublicationStatus.parse(
        json['publicationStatus'],
        '$path.publicationStatus',
      ),
    );
  }

  final ContentSourceType sourceType;
  final String license;
  final String authorOrTool;
  final String? englishReviewer;
  final ReviewDecision englishReviewStatus;
  final String? englishReviewedAtIso;
  final String? banglaReviewer;
  final ReviewDecision banglaReviewStatus;
  final String? banglaReviewedAtIso;
  final String? audioReviewer;
  final ReviewDecision audioReviewStatus;
  final String? audioReviewedAtIso;
  final PublicationStatus publicationStatus;

  bool get isLearnerVisible =>
      publicationStatus == PublicationStatus.approved ||
      publicationStatus == PublicationStatus.published;

  ContentReviewMetadata copyWith({
    ContentSourceType? sourceType,
    String? license,
    String? authorOrTool,
    String? englishReviewer,
    bool clearEnglishReviewer = false,
    ReviewDecision? englishReviewStatus,
    String? englishReviewedAtIso,
    String? banglaReviewer,
    bool clearBanglaReviewer = false,
    ReviewDecision? banglaReviewStatus,
    String? banglaReviewedAtIso,
    String? audioReviewer,
    bool clearAudioReviewer = false,
    ReviewDecision? audioReviewStatus,
    String? audioReviewedAtIso,
    PublicationStatus? publicationStatus,
  }) {
    return ContentReviewMetadata(
      sourceType: sourceType ?? this.sourceType,
      license: license ?? this.license,
      authorOrTool: authorOrTool ?? this.authorOrTool,
      englishReviewer: clearEnglishReviewer
          ? null
          : (englishReviewer ?? this.englishReviewer),
      englishReviewStatus: englishReviewStatus ?? this.englishReviewStatus,
      englishReviewedAtIso: englishReviewedAtIso ?? this.englishReviewedAtIso,
      banglaReviewer: clearBanglaReviewer
          ? null
          : (banglaReviewer ?? this.banglaReviewer),
      banglaReviewStatus: banglaReviewStatus ?? this.banglaReviewStatus,
      banglaReviewedAtIso: banglaReviewedAtIso ?? this.banglaReviewedAtIso,
      audioReviewer: clearAudioReviewer
          ? null
          : (audioReviewer ?? this.audioReviewer),
      audioReviewStatus: audioReviewStatus ?? this.audioReviewStatus,
      audioReviewedAtIso: audioReviewedAtIso ?? this.audioReviewedAtIso,
      publicationStatus: publicationStatus ?? this.publicationStatus,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'sourceType': sourceType.wireName,
    'license': license,
    'authorOrTool': authorOrTool,
    'englishReviewer': englishReviewer,
    'englishReviewStatus': englishReviewStatus.wireName,
    'englishReviewedAtIso': englishReviewedAtIso,
    'banglaReviewer': banglaReviewer,
    'banglaReviewStatus': banglaReviewStatus.wireName,
    'banglaReviewedAtIso': banglaReviewedAtIso,
    'audioReviewer': audioReviewer,
    'audioReviewStatus': audioReviewStatus.wireName,
    'audioReviewedAtIso': audioReviewedAtIso,
    'publicationStatus': publicationStatus.wireName,
  };
}

@immutable
class AudioAssetRef {
  const AudioAssetRef({
    required this.id,
    required this.assetKey,
    required this.language,
    required this.locale,
    required this.transcriptEn,
    required this.translationBn,
    required this.scriptVersion,
    required this.durationMs,
    this.supportsSlowPlayback = true,
    required this.license,
    required this.reviewStatus,
  });

  factory AudioAssetRef.fromJson(
    Map<String, Object?> json, {
    required String path,
  }) {
    return AudioAssetRef(
      id: _requireString(json['id'], '$path.id'),
      assetKey: _requireString(json['assetKey'], '$path.assetKey'),
      language: _requireString(json['language'], '$path.language'),
      locale: _requireString(json['locale'], '$path.locale'),
      transcriptEn: _requireString(json['transcriptEn'], '$path.transcriptEn'),
      translationBn: _requireString(
        json['translationBn'],
        '$path.translationBn',
      ),
      scriptVersion: _requireInt(json['scriptVersion'], '$path.scriptVersion'),
      durationMs: _requireInt(json['durationMs'], '$path.durationMs'),
      supportsSlowPlayback: _optionalBool(
        json['supportsSlowPlayback'],
        '$path.supportsSlowPlayback',
        defaultValue: true,
      ),
      license: _requireString(json['license'], '$path.license'),
      reviewStatus: ReviewDecision.parse(
        json['reviewStatus'],
        '$path.reviewStatus',
      ),
    );
  }

  final String id;
  final String assetKey;
  final String language;
  final String locale;
  final String transcriptEn;
  final String translationBn;
  final int scriptVersion;
  final int durationMs;
  final bool supportsSlowPlayback;
  final String license;
  final ReviewDecision reviewStatus;

  AudioAssetRef copyWith({
    String? id,
    String? assetKey,
    String? language,
    String? locale,
    String? transcriptEn,
    String? translationBn,
    int? scriptVersion,
    int? durationMs,
    bool? supportsSlowPlayback,
    String? license,
    ReviewDecision? reviewStatus,
  }) {
    return AudioAssetRef(
      id: id ?? this.id,
      assetKey: assetKey ?? this.assetKey,
      language: language ?? this.language,
      locale: locale ?? this.locale,
      transcriptEn: transcriptEn ?? this.transcriptEn,
      translationBn: translationBn ?? this.translationBn,
      scriptVersion: scriptVersion ?? this.scriptVersion,
      durationMs: durationMs ?? this.durationMs,
      supportsSlowPlayback: supportsSlowPlayback ?? this.supportsSlowPlayback,
      license: license ?? this.license,
      reviewStatus: reviewStatus ?? this.reviewStatus,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'assetKey': assetKey,
    'language': language,
    'locale': locale,
    'transcriptEn': transcriptEn,
    'translationBn': translationBn,
    'scriptVersion': scriptVersion,
    'durationMs': durationMs,
    'supportsSlowPlayback': supportsSlowPlayback,
    'license': license,
    'reviewStatus': reviewStatus.wireName,
  };
}

@immutable
class VocabularyEntry {
  const VocabularyEntry({
    required this.id,
    required this.termEn,
    required this.meaningBn,
    required this.phoneticHint,
    required this.registerNote,
    required this.exampleEn,
    required this.exampleBn,
    this.usageNoteBn,
    this.audioAssetId,
  });

  factory VocabularyEntry.fromJson(
    Map<String, Object?> json, {
    required String path,
  }) {
    return VocabularyEntry(
      id: _requireString(json['id'], '$path.id'),
      termEn: _requireString(json['termEn'], '$path.termEn'),
      meaningBn: _requireString(json['meaningBn'], '$path.meaningBn'),
      phoneticHint: _requireString(json['phoneticHint'], '$path.phoneticHint'),
      registerNote: _requireString(json['registerNote'], '$path.registerNote'),
      exampleEn: _requireString(json['exampleEn'], '$path.exampleEn'),
      exampleBn: _requireString(json['exampleBn'], '$path.exampleBn'),
      usageNoteBn: _optionalString(json['usageNoteBn'], '$path.usageNoteBn'),
      audioAssetId: _optionalString(json['audioAssetId'], '$path.audioAssetId'),
    );
  }

  final String id;
  final String termEn;
  final String meaningBn;
  final String phoneticHint;
  final String registerNote;
  final String exampleEn;
  final String exampleBn;
  final String? usageNoteBn;
  final String? audioAssetId;

  VocabularyEntry copyWith({
    String? id,
    String? termEn,
    String? meaningBn,
    String? phoneticHint,
    String? registerNote,
    String? exampleEn,
    String? exampleBn,
    String? usageNoteBn,
    String? audioAssetId,
    bool clearAudioAssetId = false,
  }) {
    return VocabularyEntry(
      id: id ?? this.id,
      termEn: termEn ?? this.termEn,
      meaningBn: meaningBn ?? this.meaningBn,
      phoneticHint: phoneticHint ?? this.phoneticHint,
      registerNote: registerNote ?? this.registerNote,
      exampleEn: exampleEn ?? this.exampleEn,
      exampleBn: exampleBn ?? this.exampleBn,
      usageNoteBn: usageNoteBn ?? this.usageNoteBn,
      audioAssetId: clearAudioAssetId
          ? null
          : (audioAssetId ?? this.audioAssetId),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'termEn': termEn,
    'meaningBn': meaningBn,
    'phoneticHint': phoneticHint,
    'registerNote': registerNote,
    'exampleEn': exampleEn,
    'exampleBn': exampleBn,
    'usageNoteBn': usageNoteBn,
    'audioAssetId': audioAssetId,
  };
}

@immutable
class BilingualExample {
  const BilingualExample({required this.english, required this.bangla});

  factory BilingualExample.fromJson(
    Map<String, Object?> json, {
    required String path,
  }) {
    return BilingualExample(
      english: _requireString(json['english'], '$path.english'),
      bangla: _requireString(json['bangla'], '$path.bangla'),
    );
  }

  final String english;
  final String bangla;

  Map<String, Object?> toJson() => <String, Object?>{
    'english': english,
    'bangla': bangla,
  };
}

@immutable
class GrammarNote {
  const GrammarNote({
    required this.id,
    required this.titleEn,
    required this.explanationEn,
    required this.explanationBn,
    required this.patternTemplate,
    required this.examples,
  });

  factory GrammarNote.fromJson(
    Map<String, Object?> json, {
    String path = 'grammarFocus',
  }) {
    final rawExamples = _requireList(json['examples'], '$path.examples');
    final parsedExamples = <BilingualExample>[
      for (var i = 0; i < rawExamples.length; i++)
        BilingualExample.fromJson(
          _requireMap(rawExamples[i], '$path.examples[$i]'),
          path: '$path.examples[$i]',
        ),
    ];

    return GrammarNote(
      id: _requireString(json['id'], '$path.id'),
      titleEn: _requireString(json['titleEn'], '$path.titleEn'),
      explanationEn: _requireString(
        json['explanationEn'],
        '$path.explanationEn',
      ),
      explanationBn: _requireString(
        json['explanationBn'],
        '$path.explanationBn',
      ),
      patternTemplate: _requireString(
        json['patternTemplate'],
        '$path.patternTemplate',
      ),
      examples: List<BilingualExample>.unmodifiable(parsedExamples),
    );
  }

  final String id;
  final String titleEn;
  final String explanationEn;
  final String explanationBn;
  final String patternTemplate;
  final List<BilingualExample> examples;

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'titleEn': titleEn,
    'explanationEn': explanationEn,
    'explanationBn': explanationBn,
    'patternTemplate': patternTemplate,
    'examples': [for (final example in examples) example.toJson()],
  };
}

@immutable
class NonRecordingFallback {
  const NonRecordingFallback({
    required this.promptEn,
    required this.promptBn,
    required this.options,
    required this.correctOptionIndex,
    required this.explanationBn,
  });

  factory NonRecordingFallback.fromJson(
    Map<String, Object?> json, {
    required String path,
  }) {
    return NonRecordingFallback(
      promptEn: _requireString(json['promptEn'], '$path.promptEn'),
      promptBn: _requireString(json['promptBn'], '$path.promptBn'),
      options: List<String>.unmodifiable(
        _requireStringList(json['options'], '$path.options'),
      ),
      correctOptionIndex: _requireInt(
        json['correctOptionIndex'],
        '$path.correctOptionIndex',
      ),
      explanationBn: _requireString(
        json['explanationBn'],
        '$path.explanationBn',
      ),
    );
  }

  final String promptEn;
  final String promptBn;
  final List<String> options;
  final int correctOptionIndex;
  final String explanationBn;

  Map<String, Object?> toJson() => <String, Object?>{
    'promptEn': promptEn,
    'promptBn': promptBn,
    'options': options,
    'correctOptionIndex': correctOptionIndex,
    'explanationBn': explanationBn,
  };
}

@immutable
class RoleplayTurn {
  const RoleplayTurn({
    required this.speaker,
    required this.english,
    required this.banglaHint,
  });

  factory RoleplayTurn.fromJson(
    Map<String, Object?> json, {
    required String path,
  }) {
    return RoleplayTurn(
      speaker: _requireString(json['speaker'], '$path.speaker'),
      english: _requireString(json['english'], '$path.english'),
      banglaHint: _requireString(json['banglaHint'], '$path.banglaHint'),
    );
  }

  final String speaker;
  final String english;
  final String banglaHint;

  Map<String, Object?> toJson() => <String, Object?>{
    'speaker': speaker,
    'english': english,
    'banglaHint': banglaHint,
  };
}

@immutable
class RoleplayScenario {
  const RoleplayScenario({
    required this.settingEn,
    required this.settingBn,
    required this.tutorRole,
    required this.learnerGoalEn,
    required this.learnerGoalBn,
    required this.sampleTurns,
  });

  factory RoleplayScenario.fromJson(
    Map<String, Object?> json, {
    required String path,
  }) {
    final rawTurns = _requireList(json['sampleTurns'], '$path.sampleTurns');
    final parsedTurns = <RoleplayTurn>[
      for (var i = 0; i < rawTurns.length; i++)
        RoleplayTurn.fromJson(
          _requireMap(rawTurns[i], '$path.sampleTurns[$i]'),
          path: '$path.sampleTurns[$i]',
        ),
    ];

    return RoleplayScenario(
      settingEn: _requireString(json['settingEn'], '$path.settingEn'),
      settingBn: _requireString(json['settingBn'], '$path.settingBn'),
      tutorRole: _requireString(json['tutorRole'], '$path.tutorRole'),
      learnerGoalEn: _requireString(
        json['learnerGoalEn'],
        '$path.learnerGoalEn',
      ),
      learnerGoalBn: _requireString(
        json['learnerGoalBn'],
        '$path.learnerGoalBn',
      ),
      sampleTurns: List<RoleplayTurn>.unmodifiable(parsedTurns),
    );
  }

  final String settingEn;
  final String settingBn;
  final String tutorRole;
  final String learnerGoalEn;
  final String learnerGoalBn;
  final List<RoleplayTurn> sampleTurns;

  Map<String, Object?> toJson() => <String, Object?>{
    'settingEn': settingEn,
    'settingBn': settingBn,
    'tutorRole': tutorRole,
    'learnerGoalEn': learnerGoalEn,
    'learnerGoalBn': learnerGoalBn,
    'sampleTurns': [for (final turn in sampleTurns) turn.toJson()],
  };
}

/// A follow-up detail question asked after the main-idea check of a listening
/// step. Detail questions keep the transcript hidden until all are answered.
@immutable
class LessonListeningQuestion {
  const LessonListeningQuestion({
    required this.id,
    required this.promptEn,
    required this.options,
    required this.correctOptionIndex,
    required this.feedbackOnSuccessEn,
    required this.feedbackOnSuccessBn,
    required this.explanationBn,
  });

  factory LessonListeningQuestion.fromJson(
    Map<String, Object?> json, {
    required String path,
  }) {
    return LessonListeningQuestion(
      id: _requireString(json['id'], '$path.id'),
      promptEn: _requireString(json['promptEn'], '$path.promptEn'),
      options: List<String>.unmodifiable(
        _requireStringList(json['options'], '$path.options'),
      ),
      correctOptionIndex: _requireInt(
        json['correctOptionIndex'],
        '$path.correctOptionIndex',
      ),
      feedbackOnSuccessEn: _requireString(
        json['feedbackOnSuccessEn'],
        '$path.feedbackOnSuccessEn',
      ),
      feedbackOnSuccessBn: _requireString(
        json['feedbackOnSuccessBn'],
        '$path.feedbackOnSuccessBn',
      ),
      explanationBn: _requireString(
        json['explanationBn'],
        '$path.explanationBn',
      ),
    );
  }

  final String id;
  final String promptEn;
  final List<String> options;
  final int correctOptionIndex;
  final String feedbackOnSuccessEn;
  final String feedbackOnSuccessBn;
  final String explanationBn;

  String get correctOptionText =>
      correctOptionIndex >= 0 && correctOptionIndex < options.length
      ? options[correctOptionIndex]
      : '';

  LessonListeningQuestion copyWith({
    String? id,
    String? promptEn,
    List<String>? options,
    int? correctOptionIndex,
    String? feedbackOnSuccessEn,
    String? feedbackOnSuccessBn,
    String? explanationBn,
  }) {
    return LessonListeningQuestion(
      id: id ?? this.id,
      promptEn: promptEn ?? this.promptEn,
      options: options ?? this.options,
      correctOptionIndex: correctOptionIndex ?? this.correctOptionIndex,
      feedbackOnSuccessEn: feedbackOnSuccessEn ?? this.feedbackOnSuccessEn,
      feedbackOnSuccessBn: feedbackOnSuccessBn ?? this.feedbackOnSuccessBn,
      explanationBn: explanationBn ?? this.explanationBn,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'promptEn': promptEn,
    'options': options,
    'correctOptionIndex': correctOptionIndex,
    'feedbackOnSuccessEn': feedbackOnSuccessEn,
    'feedbackOnSuccessBn': feedbackOnSuccessBn,
    'explanationBn': explanationBn,
  };
}

/// A single dictation or gap-fill check inside an active-listening step.
/// Gap-fill prompts must contain exactly one `____` blank; dictation prompts
/// ask the learner to type a whole sentence or phrase they hear.
@immutable
class LessonDictationItem {
  const LessonDictationItem({
    required this.id,
    required this.kind,
    required this.promptEn,
    required this.canonicalAnswer,
    this.acceptedVariants = const <String>[],
    required this.feedbackOnSuccessEn,
    required this.feedbackOnSuccessBn,
    required this.explanationBn,
  });

  factory LessonDictationItem.fromJson(
    Map<String, Object?> json, {
    required String path,
  }) {
    return LessonDictationItem(
      id: _requireString(json['id'], '$path.id'),
      kind: LessonDictationItemKind.parse(json['kind'], '$path.kind'),
      promptEn: _requireString(json['promptEn'], '$path.promptEn'),
      canonicalAnswer: _requireString(
        json['canonicalAnswer'],
        '$path.canonicalAnswer',
      ),
      acceptedVariants: List<String>.unmodifiable(
        _optionalStringList(json['acceptedVariants'], '$path.acceptedVariants'),
      ),
      feedbackOnSuccessEn: _requireString(
        json['feedbackOnSuccessEn'],
        '$path.feedbackOnSuccessEn',
      ),
      feedbackOnSuccessBn: _requireString(
        json['feedbackOnSuccessBn'],
        '$path.feedbackOnSuccessBn',
      ),
      explanationBn: _requireString(
        json['explanationBn'],
        '$path.explanationBn',
      ),
    );
  }

  final String id;
  final LessonDictationItemKind kind;
  final String promptEn;
  final String canonicalAnswer;
  final List<String> acceptedVariants;
  final String feedbackOnSuccessEn;
  final String feedbackOnSuccessBn;
  final String explanationBn;

  LessonDictationItem copyWith({
    String? id,
    LessonDictationItemKind? kind,
    String? promptEn,
    String? canonicalAnswer,
    List<String>? acceptedVariants,
    String? feedbackOnSuccessEn,
    String? feedbackOnSuccessBn,
    String? explanationBn,
  }) {
    return LessonDictationItem(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      promptEn: promptEn ?? this.promptEn,
      canonicalAnswer: canonicalAnswer ?? this.canonicalAnswer,
      acceptedVariants: acceptedVariants ?? this.acceptedVariants,
      feedbackOnSuccessEn: feedbackOnSuccessEn ?? this.feedbackOnSuccessEn,
      feedbackOnSuccessBn: feedbackOnSuccessBn ?? this.feedbackOnSuccessBn,
      explanationBn: explanationBn ?? this.explanationBn,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'kind': kind.wireName,
    'promptEn': promptEn,
    'canonicalAnswer': canonicalAnswer,
    'acceptedVariants': acceptedVariants,
    'feedbackOnSuccessEn': feedbackOnSuccessEn,
    'feedbackOnSuccessBn': feedbackOnSuccessBn,
    'explanationBn': explanationBn,
  };
}

/// A single target-sound or minimal-pair check inside a pronunciation lab.
/// Minimal-pair items must supply both meaning differences so learners see
/// why the sound contrast changes the word's meaning.
@immutable
class LessonPronunciationItem {
  const LessonPronunciationItem({
    required this.id,
    required this.kind,
    required this.soundFocusEn,
    required this.promptEn,
    required this.options,
    required this.correctOptionIndex,
    this.meaningDifferenceEn,
    this.meaningDifferenceBn,
    required this.feedbackOnSuccessEn,
    required this.feedbackOnSuccessBn,
    required this.explanationBn,
  });

  factory LessonPronunciationItem.fromJson(
    Map<String, Object?> json, {
    required String path,
  }) {
    return LessonPronunciationItem(
      id: _requireString(json['id'], '$path.id'),
      kind: LessonPronunciationItemKind.parse(json['kind'], '$path.kind'),
      soundFocusEn: _requireString(json['soundFocusEn'], '$path.soundFocusEn'),
      promptEn: _requireString(json['promptEn'], '$path.promptEn'),
      options: List<String>.unmodifiable(
        _requireStringList(json['options'], '$path.options'),
      ),
      correctOptionIndex: _requireInt(
        json['correctOptionIndex'],
        '$path.correctOptionIndex',
      ),
      meaningDifferenceEn: _optionalString(
        json['meaningDifferenceEn'],
        '$path.meaningDifferenceEn',
      ),
      meaningDifferenceBn: _optionalString(
        json['meaningDifferenceBn'],
        '$path.meaningDifferenceBn',
      ),
      feedbackOnSuccessEn: _requireString(
        json['feedbackOnSuccessEn'],
        '$path.feedbackOnSuccessEn',
      ),
      feedbackOnSuccessBn: _requireString(
        json['feedbackOnSuccessBn'],
        '$path.feedbackOnSuccessBn',
      ),
      explanationBn: _requireString(
        json['explanationBn'],
        '$path.explanationBn',
      ),
    );
  }

  final String id;
  final LessonPronunciationItemKind kind;
  final String soundFocusEn;
  final String promptEn;
  final List<String> options;
  final int correctOptionIndex;
  final String? meaningDifferenceEn;
  final String? meaningDifferenceBn;
  final String feedbackOnSuccessEn;
  final String feedbackOnSuccessBn;
  final String explanationBn;

  String get correctOptionText =>
      correctOptionIndex >= 0 && correctOptionIndex < options.length
      ? options[correctOptionIndex]
      : '';

  LessonPronunciationItem copyWith({
    String? id,
    LessonPronunciationItemKind? kind,
    String? soundFocusEn,
    String? promptEn,
    List<String>? options,
    int? correctOptionIndex,
    String? meaningDifferenceEn,
    bool clearMeaningDifferenceEn = false,
    String? meaningDifferenceBn,
    bool clearMeaningDifferenceBn = false,
    String? feedbackOnSuccessEn,
    String? feedbackOnSuccessBn,
    String? explanationBn,
  }) {
    return LessonPronunciationItem(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      soundFocusEn: soundFocusEn ?? this.soundFocusEn,
      promptEn: promptEn ?? this.promptEn,
      options: options ?? this.options,
      correctOptionIndex: correctOptionIndex ?? this.correctOptionIndex,
      meaningDifferenceEn: clearMeaningDifferenceEn
          ? null
          : (meaningDifferenceEn ?? this.meaningDifferenceEn),
      meaningDifferenceBn: clearMeaningDifferenceBn
          ? null
          : (meaningDifferenceBn ?? this.meaningDifferenceBn),
      feedbackOnSuccessEn: feedbackOnSuccessEn ?? this.feedbackOnSuccessEn,
      feedbackOnSuccessBn: feedbackOnSuccessBn ?? this.feedbackOnSuccessBn,
      explanationBn: explanationBn ?? this.explanationBn,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'kind': kind.wireName,
    'soundFocusEn': soundFocusEn,
    'promptEn': promptEn,
    'options': options,
    'correctOptionIndex': correctOptionIndex,
    'meaningDifferenceEn': meaningDifferenceEn,
    'meaningDifferenceBn': meaningDifferenceBn,
    'feedbackOnSuccessEn': feedbackOnSuccessEn,
    'feedbackOnSuccessBn': feedbackOnSuccessBn,
    'explanationBn': explanationBn,
  };
}

enum LessonSpeakingStageKind {
  slowAndClear('slow_and_clear'),
  naturalSpeed('natural_speed'),
  listen('listen'),
  chunkPractice('chunk_practice'),
  shadowAlong('shadow_along');

  const LessonSpeakingStageKind(this.wireName);

  final String wireName;

  static LessonSpeakingStageKind parse(Object? raw, String fieldPath) {
    final value = _requireString(raw, fieldPath);
    for (final item in LessonSpeakingStageKind.values) {
      if (item.wireName == value) {
        return item;
      }
    }
    throw LessonFormatException(
      'Unknown LessonSpeakingStageKind "$value" at $fieldPath.',
    );
  }
}

/// A guided stage inside a tongue twister or shadowing speaking activity.
@immutable
class LessonSpeakingStage {
  const LessonSpeakingStage({
    required this.id,
    required this.kind,
    required this.titleEn,
    required this.instructionEn,
    required this.instructionBn,
    this.focusEn,
  });

  factory LessonSpeakingStage.fromJson(
    Map<String, Object?> json, {
    required String path,
  }) {
    return LessonSpeakingStage(
      id: _requireString(json['id'], '$path.id'),
      kind: LessonSpeakingStageKind.parse(json['kind'], '$path.kind'),
      titleEn: _requireString(json['titleEn'], '$path.titleEn'),
      instructionEn: _requireString(
        json['instructionEn'],
        '$path.instructionEn',
      ),
      instructionBn: _requireString(
        json['instructionBn'],
        '$path.instructionBn',
      ),
      focusEn: _optionalString(json['focusEn'], '$path.focusEn'),
    );
  }

  final String id;
  final LessonSpeakingStageKind kind;
  final String titleEn;
  final String instructionEn;
  final String instructionBn;
  final String? focusEn;

  LessonSpeakingStage copyWith({
    String? id,
    LessonSpeakingStageKind? kind,
    String? titleEn,
    String? instructionEn,
    String? instructionBn,
    String? focusEn,
    bool clearFocusEn = false,
  }) {
    return LessonSpeakingStage(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      titleEn: titleEn ?? this.titleEn,
      instructionEn: instructionEn ?? this.instructionEn,
      instructionBn: instructionBn ?? this.instructionBn,
      focusEn: clearFocusEn ? null : (focusEn ?? this.focusEn),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'kind': kind.wireName,
    'titleEn': titleEn,
    'instructionEn': instructionEn,
    'instructionBn': instructionBn,
    'focusEn': focusEn,
  };
}

@immutable
class LessonStep {
  const LessonStep({
    required this.id,
    required this.stepOrder,
    required this.stepType,
    required this.interactionType,
    required this.skill,
    required this.subskill,
    required this.targetMinutes,
    required this.difficulty,
    required this.titleEn,
    required this.promptEn,
    required this.explanationBn,
    this.audioAssetId,
    this.hideTranscriptUntilAnswered = false,
    this.options = const <String>[],
    this.correctOptionIndex,
    this.detailQuestions = const <LessonListeningQuestion>[],
    this.dictationItems = const <LessonDictationItem>[],
    this.pronunciationItems = const <LessonPronunciationItem>[],
    this.canonicalAnswer,
    this.acceptedVariants = const <String>[],
    this.wordBank = const <String>[],
    this.targetPhraseEn,
    this.practiceChunks = const <String>[],
    this.speakingStages = const <LessonSpeakingStage>[],
    this.roleplayScenario,
    this.nonRecordingFallback,
    this.keyTakeaways = const <String>[],
    required this.feedbackOnSuccessEn,
    required this.feedbackOnSuccessBn,
    this.targetVocabIds = const <String>[],
    this.reviewEligible = true,
    this.examEligible = true,
  });

  factory LessonStep.fromJson(
    Map<String, Object?> json, {
    required String path,
  }) {
    final rawRoleplay = json['roleplayScenario'];
    final rawFallback = json['nonRecordingFallback'];
    final rawDetailQuestions = json['detailQuestions'] == null
        ? const <Object?>[]
        : _requireList(json['detailQuestions'], '$path.detailQuestions');
    final parsedDetailQuestions = <LessonListeningQuestion>[
      for (var i = 0; i < rawDetailQuestions.length; i++)
        LessonListeningQuestion.fromJson(
          _requireMap(rawDetailQuestions[i], '$path.detailQuestions[$i]'),
          path: '$path.detailQuestions[$i]',
        ),
    ];
    final rawDictationItems = json['dictationItems'] == null
        ? const <Object?>[]
        : _requireList(json['dictationItems'], '$path.dictationItems');
    final parsedDictationItems = <LessonDictationItem>[
      for (var i = 0; i < rawDictationItems.length; i++)
        LessonDictationItem.fromJson(
          _requireMap(rawDictationItems[i], '$path.dictationItems[$i]'),
          path: '$path.dictationItems[$i]',
        ),
    ];
    final rawPronunciationItems = json['pronunciationItems'] == null
        ? const <Object?>[]
        : _requireList(json['pronunciationItems'], '$path.pronunciationItems');
    final parsedPronunciationItems = <LessonPronunciationItem>[
      for (var i = 0; i < rawPronunciationItems.length; i++)
        LessonPronunciationItem.fromJson(
          _requireMap(rawPronunciationItems[i], '$path.pronunciationItems[$i]'),
          path: '$path.pronunciationItems[$i]',
        ),
    ];
    final rawSpeakingStages = json['speakingStages'] == null
        ? const <Object?>[]
        : _requireList(json['speakingStages'], '$path.speakingStages');
    final parsedSpeakingStages = <LessonSpeakingStage>[
      for (var i = 0; i < rawSpeakingStages.length; i++)
        LessonSpeakingStage.fromJson(
          _requireMap(rawSpeakingStages[i], '$path.speakingStages[$i]'),
          path: '$path.speakingStages[$i]',
        ),
    ];

    return LessonStep(
      id: _requireString(json['id'], '$path.id'),
      stepOrder: _requireInt(json['stepOrder'], '$path.stepOrder'),
      stepType: LessonStepType.parse(json['stepType'], '$path.stepType'),
      interactionType: ExerciseInteractionType.parse(
        json['interactionType'],
        '$path.interactionType',
      ),
      skill: LessonSkillCategory.parse(json['skill'], '$path.skill'),
      subskill: _requireString(json['subskill'], '$path.subskill'),
      targetMinutes: _requireInt(json['targetMinutes'], '$path.targetMinutes'),
      difficulty: _requireInt(json['difficulty'], '$path.difficulty'),
      titleEn: _requireString(json['titleEn'], '$path.titleEn'),
      promptEn: _requireString(json['promptEn'], '$path.promptEn'),
      explanationBn: _requireString(
        json['explanationBn'],
        '$path.explanationBn',
      ),
      audioAssetId: _optionalString(json['audioAssetId'], '$path.audioAssetId'),
      hideTranscriptUntilAnswered: _optionalBool(
        json['hideTranscriptUntilAnswered'],
        '$path.hideTranscriptUntilAnswered',
        defaultValue: false,
      ),
      options: List<String>.unmodifiable(
        _optionalStringList(json['options'], '$path.options'),
      ),
      correctOptionIndex: _optionalInt(
        json['correctOptionIndex'],
        '$path.correctOptionIndex',
      ),
      detailQuestions: List<LessonListeningQuestion>.unmodifiable(
        parsedDetailQuestions,
      ),
      dictationItems: List<LessonDictationItem>.unmodifiable(
        parsedDictationItems,
      ),
      pronunciationItems: List<LessonPronunciationItem>.unmodifiable(
        parsedPronunciationItems,
      ),
      canonicalAnswer: _optionalString(
        json['canonicalAnswer'],
        '$path.canonicalAnswer',
      ),
      acceptedVariants: List<String>.unmodifiable(
        _optionalStringList(json['acceptedVariants'], '$path.acceptedVariants'),
      ),
      wordBank: List<String>.unmodifiable(
        _optionalStringList(json['wordBank'], '$path.wordBank'),
      ),
      targetPhraseEn: _optionalString(
        json['targetPhraseEn'],
        '$path.targetPhraseEn',
      ),
      practiceChunks: List<String>.unmodifiable(
        _optionalStringList(json['practiceChunks'], '$path.practiceChunks'),
      ),
      speakingStages: List<LessonSpeakingStage>.unmodifiable(
        parsedSpeakingStages,
      ),
      roleplayScenario: rawRoleplay == null
          ? null
          : RoleplayScenario.fromJson(
              _requireMap(rawRoleplay, '$path.roleplayScenario'),
              path: '$path.roleplayScenario',
            ),
      nonRecordingFallback: rawFallback == null
          ? null
          : NonRecordingFallback.fromJson(
              _requireMap(rawFallback, '$path.nonRecordingFallback'),
              path: '$path.nonRecordingFallback',
            ),
      keyTakeaways: List<String>.unmodifiable(
        _optionalStringList(json['keyTakeaways'], '$path.keyTakeaways'),
      ),
      feedbackOnSuccessEn: _requireString(
        json['feedbackOnSuccessEn'],
        '$path.feedbackOnSuccessEn',
      ),
      feedbackOnSuccessBn: _requireString(
        json['feedbackOnSuccessBn'],
        '$path.feedbackOnSuccessBn',
      ),
      targetVocabIds: List<String>.unmodifiable(
        _optionalStringList(json['targetVocabIds'], '$path.targetVocabIds'),
      ),
      reviewEligible: _optionalBool(
        json['reviewEligible'],
        '$path.reviewEligible',
        defaultValue: true,
      ),
      examEligible: _optionalBool(
        json['examEligible'],
        '$path.examEligible',
        defaultValue: true,
      ),
    );
  }

  final String id;
  final int stepOrder;
  final LessonStepType stepType;
  final ExerciseInteractionType interactionType;
  final LessonSkillCategory skill;
  final String subskill;
  final int targetMinutes;
  final int difficulty;
  final String titleEn;
  final String promptEn;
  final String explanationBn;
  final String? audioAssetId;
  final bool hideTranscriptUntilAnswered;
  final List<String> options;
  final int? correctOptionIndex;
  final List<LessonListeningQuestion> detailQuestions;
  final List<LessonDictationItem> dictationItems;
  final List<LessonPronunciationItem> pronunciationItems;
  final String? canonicalAnswer;
  final List<String> acceptedVariants;
  final List<String> wordBank;
  final String? targetPhraseEn;
  final List<String> practiceChunks;
  final List<LessonSpeakingStage> speakingStages;
  final RoleplayScenario? roleplayScenario;
  final NonRecordingFallback? nonRecordingFallback;
  final List<String> keyTakeaways;
  final String feedbackOnSuccessEn;
  final String feedbackOnSuccessBn;
  final List<String> targetVocabIds;
  final bool reviewEligible;
  final bool examEligible;

  bool get hasDetailQuestions => detailQuestions.isNotEmpty;

  bool get hasDictationItems => dictationItems.isNotEmpty;

  bool get hasPronunciationItems => pronunciationItems.isNotEmpty;

  bool get hasSpeakingStages => speakingStages.isNotEmpty;

  /// The main-idea question plus any detail questions. Always at least 1.
  int get comprehensionQuestionCount => 1 + detailQuestions.length;

  /// Returns the detail question for a 0-based question index where index 0 is
  /// the main-idea question. Returns null for the main question or out of range.
  LessonListeningQuestion? detailQuestionAt(int questionIndex) {
    if (questionIndex < 1 || questionIndex > detailQuestions.length) {
      return null;
    }
    return detailQuestions[questionIndex - 1];
  }

  /// Returns the dictation or gap-fill item for a 0-based item index, or null
  /// when out of range.
  LessonDictationItem? dictationItemAt(int itemIndex) {
    if (itemIndex < 0 || itemIndex >= dictationItems.length) {
      return null;
    }
    return dictationItems[itemIndex];
  }

  /// Returns the pronunciation check for a 0-based item index, or null when
  /// out of range.
  LessonPronunciationItem? pronunciationItemAt(int itemIndex) {
    if (itemIndex < 0 || itemIndex >= pronunciationItems.length) {
      return null;
    }
    return pronunciationItems[itemIndex];
  }

  /// Returns the guided speaking stage for a 0-based stage index, or null when
  /// out of range.
  LessonSpeakingStage? speakingStageAt(int stageIndex) {
    if (stageIndex < 0 || stageIndex >= speakingStages.length) {
      return null;
    }
    return speakingStages[stageIndex];
  }

  LessonStep copyWith({
    String? id,
    int? stepOrder,
    LessonStepType? stepType,
    ExerciseInteractionType? interactionType,
    LessonSkillCategory? skill,
    String? subskill,
    int? targetMinutes,
    int? difficulty,
    String? titleEn,
    String? promptEn,
    String? explanationBn,
    String? audioAssetId,
    bool clearAudioAssetId = false,
    bool? hideTranscriptUntilAnswered,
    List<String>? options,
    int? correctOptionIndex,
    bool clearCorrectOptionIndex = false,
    List<LessonListeningQuestion>? detailQuestions,
    List<LessonDictationItem>? dictationItems,
    List<LessonPronunciationItem>? pronunciationItems,
    String? canonicalAnswer,
    bool clearCanonicalAnswer = false,
    List<String>? acceptedVariants,
    List<String>? wordBank,
    String? targetPhraseEn,
    bool clearTargetPhraseEn = false,
    List<String>? practiceChunks,
    List<LessonSpeakingStage>? speakingStages,
    RoleplayScenario? roleplayScenario,
    bool clearRoleplayScenario = false,
    NonRecordingFallback? nonRecordingFallback,
    bool clearNonRecordingFallback = false,
    List<String>? keyTakeaways,
    String? feedbackOnSuccessEn,
    String? feedbackOnSuccessBn,
    List<String>? targetVocabIds,
    bool? reviewEligible,
    bool? examEligible,
  }) {
    return LessonStep(
      id: id ?? this.id,
      stepOrder: stepOrder ?? this.stepOrder,
      stepType: stepType ?? this.stepType,
      interactionType: interactionType ?? this.interactionType,
      skill: skill ?? this.skill,
      subskill: subskill ?? this.subskill,
      targetMinutes: targetMinutes ?? this.targetMinutes,
      difficulty: difficulty ?? this.difficulty,
      titleEn: titleEn ?? this.titleEn,
      promptEn: promptEn ?? this.promptEn,
      explanationBn: explanationBn ?? this.explanationBn,
      audioAssetId: clearAudioAssetId
          ? null
          : (audioAssetId ?? this.audioAssetId),
      hideTranscriptUntilAnswered:
          hideTranscriptUntilAnswered ?? this.hideTranscriptUntilAnswered,
      options: options ?? this.options,
      correctOptionIndex: clearCorrectOptionIndex
          ? null
          : (correctOptionIndex ?? this.correctOptionIndex),
      detailQuestions: detailQuestions ?? this.detailQuestions,
      dictationItems: dictationItems ?? this.dictationItems,
      pronunciationItems: pronunciationItems ?? this.pronunciationItems,
      canonicalAnswer: clearCanonicalAnswer
          ? null
          : (canonicalAnswer ?? this.canonicalAnswer),
      acceptedVariants: acceptedVariants ?? this.acceptedVariants,
      wordBank: wordBank ?? this.wordBank,
      targetPhraseEn: clearTargetPhraseEn
          ? null
          : (targetPhraseEn ?? this.targetPhraseEn),
      practiceChunks: practiceChunks ?? this.practiceChunks,
      speakingStages: speakingStages ?? this.speakingStages,
      roleplayScenario: clearRoleplayScenario
          ? null
          : (roleplayScenario ?? this.roleplayScenario),
      nonRecordingFallback: clearNonRecordingFallback
          ? null
          : (nonRecordingFallback ?? this.nonRecordingFallback),
      keyTakeaways: keyTakeaways ?? this.keyTakeaways,
      feedbackOnSuccessEn: feedbackOnSuccessEn ?? this.feedbackOnSuccessEn,
      feedbackOnSuccessBn: feedbackOnSuccessBn ?? this.feedbackOnSuccessBn,
      targetVocabIds: targetVocabIds ?? this.targetVocabIds,
      reviewEligible: reviewEligible ?? this.reviewEligible,
      examEligible: examEligible ?? this.examEligible,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'stepOrder': stepOrder,
    'stepType': stepType.wireName,
    'interactionType': interactionType.wireName,
    'skill': skill.wireName,
    'subskill': subskill,
    'targetMinutes': targetMinutes,
    'difficulty': difficulty,
    'titleEn': titleEn,
    'promptEn': promptEn,
    'explanationBn': explanationBn,
    'audioAssetId': audioAssetId,
    'hideTranscriptUntilAnswered': hideTranscriptUntilAnswered,
    'options': options,
    'correctOptionIndex': correctOptionIndex,
    'detailQuestions': [
      for (final question in detailQuestions) question.toJson(),
    ],
    'dictationItems': [for (final item in dictationItems) item.toJson()],
    'pronunciationItems': [
      for (final item in pronunciationItems) item.toJson(),
    ],
    'canonicalAnswer': canonicalAnswer,
    'acceptedVariants': acceptedVariants,
    'wordBank': wordBank,
    'targetPhraseEn': targetPhraseEn,
    'practiceChunks': practiceChunks,
    'speakingStages': [for (final stage in speakingStages) stage.toJson()],
    'roleplayScenario': roleplayScenario?.toJson(),
    'nonRecordingFallback': nonRecordingFallback?.toJson(),
    'keyTakeaways': keyTakeaways,
    'feedbackOnSuccessEn': feedbackOnSuccessEn,
    'feedbackOnSuccessBn': feedbackOnSuccessBn,
    'targetVocabIds': targetVocabIds,
    'reviewEligible': reviewEligible,
    'examEligible': examEligible,
  };
}

@immutable
class LessonPack {
  const LessonPack({
    this.schemaVersion = 1,
    required this.id,
    required this.version,
    required this.level,
    required this.unitId,
    required this.weekNumber,
    required this.dayNumber,
    required this.titleEn,
    required this.titleBn,
    required this.objectiveEn,
    required this.objectiveBn,
    required this.successCriterionEn,
    required this.successCriterionBn,
    required this.estimatedMinutes,
    required this.prerequisiteIds,
    required this.pronunciationTargetEn,
    required this.pronunciationTargetBn,
    required this.targetVocabulary,
    required this.grammarFocus,
    required this.audioAssets,
    required this.steps,
    required this.reviewMetadata,
  });

  factory LessonPack.fromJson(Map<String, Object?> json) {
    final rawVocab = _requireList(json['targetVocabulary'], 'targetVocabulary');
    final parsedVocab = <VocabularyEntry>[
      for (var i = 0; i < rawVocab.length; i++)
        VocabularyEntry.fromJson(
          _requireMap(rawVocab[i], 'targetVocabulary[$i]'),
          path: 'targetVocabulary[$i]',
        ),
    ];

    final rawAudio = _requireList(json['audioAssets'], 'audioAssets');
    final parsedAudio = <AudioAssetRef>[
      for (var i = 0; i < rawAudio.length; i++)
        AudioAssetRef.fromJson(
          _requireMap(rawAudio[i], 'audioAssets[$i]'),
          path: 'audioAssets[$i]',
        ),
    ];

    final rawSteps = _requireList(json['steps'], 'steps');
    final parsedSteps = <LessonStep>[
      for (var i = 0; i < rawSteps.length; i++)
        LessonStep.fromJson(
          _requireMap(rawSteps[i], 'steps[$i]'),
          path: 'steps[$i]',
        ),
    ];

    return LessonPack(
      schemaVersion: _requireInt(json['schemaVersion'], 'schemaVersion'),
      id: _requireString(json['id'], 'id'),
      version: _requireInt(json['version'], 'version'),
      level: CefrInspiredLevel.parse(json['level'], 'level'),
      unitId: _requireString(json['unitId'], 'unitId'),
      weekNumber: _requireInt(json['weekNumber'], 'weekNumber'),
      dayNumber: _requireInt(json['dayNumber'], 'dayNumber'),
      titleEn: _requireString(json['titleEn'], 'titleEn'),
      titleBn: _requireString(json['titleBn'], 'titleBn'),
      objectiveEn: _requireString(json['objectiveEn'], 'objectiveEn'),
      objectiveBn: _requireString(json['objectiveBn'], 'objectiveBn'),
      successCriterionEn: _requireString(
        json['successCriterionEn'],
        'successCriterionEn',
      ),
      successCriterionBn: _requireString(
        json['successCriterionBn'],
        'successCriterionBn',
      ),
      estimatedMinutes: _requireInt(
        json['estimatedMinutes'],
        'estimatedMinutes',
      ),
      prerequisiteIds: List<String>.unmodifiable(
        _requireStringList(json['prerequisiteIds'], 'prerequisiteIds'),
      ),
      pronunciationTargetEn: _requireString(
        json['pronunciationTargetEn'],
        'pronunciationTargetEn',
      ),
      pronunciationTargetBn: _requireString(
        json['pronunciationTargetBn'],
        'pronunciationTargetBn',
      ),
      targetVocabulary: List<VocabularyEntry>.unmodifiable(parsedVocab),
      grammarFocus: GrammarNote.fromJson(
        _requireMap(json['grammarFocus'], 'grammarFocus'),
      ),
      audioAssets: List<AudioAssetRef>.unmodifiable(parsedAudio),
      steps: List<LessonStep>.unmodifiable(parsedSteps),
      reviewMetadata: ContentReviewMetadata.fromJson(
        _requireMap(json['reviewMetadata'], 'reviewMetadata'),
      ),
    );
  }

  final int schemaVersion;
  final String id;
  final int version;
  final CefrInspiredLevel level;
  final String unitId;
  final int weekNumber;
  final int dayNumber;
  final String titleEn;
  final String titleBn;
  final String objectiveEn;
  final String objectiveBn;
  final String successCriterionEn;
  final String successCriterionBn;
  final int estimatedMinutes;
  final List<String> prerequisiteIds;
  final String pronunciationTargetEn;
  final String pronunciationTargetBn;
  final List<VocabularyEntry> targetVocabulary;
  final GrammarNote grammarFocus;
  final List<AudioAssetRef> audioAssets;
  final List<LessonStep> steps;
  final ContentReviewMetadata reviewMetadata;

  AudioAssetRef? findAudioAsset(String? audioAssetId) {
    if (audioAssetId == null) {
      return null;
    }
    for (final asset in audioAssets) {
      if (asset.id == audioAssetId) {
        return asset;
      }
    }
    return null;
  }

  LessonPack copyWith({
    int? schemaVersion,
    String? id,
    int? version,
    CefrInspiredLevel? level,
    String? unitId,
    int? weekNumber,
    int? dayNumber,
    String? titleEn,
    String? titleBn,
    String? objectiveEn,
    String? objectiveBn,
    String? successCriterionEn,
    String? successCriterionBn,
    int? estimatedMinutes,
    List<String>? prerequisiteIds,
    String? pronunciationTargetEn,
    String? pronunciationTargetBn,
    List<VocabularyEntry>? targetVocabulary,
    GrammarNote? grammarFocus,
    List<AudioAssetRef>? audioAssets,
    List<LessonStep>? steps,
    ContentReviewMetadata? reviewMetadata,
  }) {
    return LessonPack(
      schemaVersion: schemaVersion ?? this.schemaVersion,
      id: id ?? this.id,
      version: version ?? this.version,
      level: level ?? this.level,
      unitId: unitId ?? this.unitId,
      weekNumber: weekNumber ?? this.weekNumber,
      dayNumber: dayNumber ?? this.dayNumber,
      titleEn: titleEn ?? this.titleEn,
      titleBn: titleBn ?? this.titleBn,
      objectiveEn: objectiveEn ?? this.objectiveEn,
      objectiveBn: objectiveBn ?? this.objectiveBn,
      successCriterionEn: successCriterionEn ?? this.successCriterionEn,
      successCriterionBn: successCriterionBn ?? this.successCriterionBn,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      prerequisiteIds: prerequisiteIds ?? this.prerequisiteIds,
      pronunciationTargetEn:
          pronunciationTargetEn ?? this.pronunciationTargetEn,
      pronunciationTargetBn:
          pronunciationTargetBn ?? this.pronunciationTargetBn,
      targetVocabulary: targetVocabulary ?? this.targetVocabulary,
      grammarFocus: grammarFocus ?? this.grammarFocus,
      audioAssets: audioAssets ?? this.audioAssets,
      steps: steps ?? this.steps,
      reviewMetadata: reviewMetadata ?? this.reviewMetadata,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'schemaVersion': schemaVersion,
    'id': id,
    'version': version,
    'level': level.wireName,
    'unitId': unitId,
    'weekNumber': weekNumber,
    'dayNumber': dayNumber,
    'titleEn': titleEn,
    'titleBn': titleBn,
    'objectiveEn': objectiveEn,
    'objectiveBn': objectiveBn,
    'successCriterionEn': successCriterionEn,
    'successCriterionBn': successCriterionBn,
    'estimatedMinutes': estimatedMinutes,
    'prerequisiteIds': prerequisiteIds,
    'pronunciationTargetEn': pronunciationTargetEn,
    'pronunciationTargetBn': pronunciationTargetBn,
    'targetVocabulary': [for (final item in targetVocabulary) item.toJson()],
    'grammarFocus': grammarFocus.toJson(),
    'audioAssets': [for (final asset in audioAssets) asset.toJson()],
    'steps': [for (final step in steps) step.toJson()],
    'reviewMetadata': reviewMetadata.toJson(),
  };
}

String _requireString(Object? value, String fieldPath) {
  if (value is String) {
    return value;
  }
  throw LessonFormatException(
    'Expected String at $fieldPath, got ${value.runtimeType}.',
  );
}

String? _optionalString(Object? value, String fieldPath) {
  if (value == null) {
    return null;
  }
  if (value is String) {
    return value;
  }
  throw LessonFormatException(
    'Expected nullable String at $fieldPath, got ${value.runtimeType}.',
  );
}

int _requireInt(Object? value, String fieldPath) {
  if (value is int) {
    return value;
  }
  throw LessonFormatException(
    'Expected int at $fieldPath, got ${value.runtimeType}.',
  );
}

int? _optionalInt(Object? value, String fieldPath) {
  if (value == null) {
    return null;
  }
  if (value is int) {
    return value;
  }
  throw LessonFormatException(
    'Expected nullable int at $fieldPath, got ${value.runtimeType}.',
  );
}

bool _optionalBool(
  Object? value,
  String fieldPath, {
  required bool defaultValue,
}) {
  if (value == null) {
    return defaultValue;
  }
  if (value is bool) {
    return value;
  }
  throw LessonFormatException(
    'Expected bool at $fieldPath, got ${value.runtimeType}.',
  );
}

List<Object?> _requireList(Object? value, String fieldPath) {
  if (value is List<Object?>) {
    return value;
  }
  throw LessonFormatException(
    'Expected List at $fieldPath, got ${value.runtimeType}.',
  );
}

List<String> _requireStringList(Object? value, String fieldPath) {
  final raw = _requireList(value, fieldPath);
  return <String>[
    for (var i = 0; i < raw.length; i++)
      _requireString(raw[i], '$fieldPath[$i]'),
  ];
}

List<String> _optionalStringList(Object? value, String fieldPath) {
  if (value == null) {
    return const <String>[];
  }
  return _requireStringList(value, fieldPath);
}

Map<String, Object?> _requireMap(Object? value, String fieldPath) {
  if (value is Map<Object?, Object?>) {
    final result = <String, Object?>{};
    for (final entry in value.entries) {
      final key = entry.key;
      if (key is! String) {
        throw LessonFormatException(
          'Expected String key in map at $fieldPath.',
        );
      }
      result[key] = entry.value;
    }
    return result;
  }
  throw LessonFormatException(
    'Expected JSON object at $fieldPath, got ${value.runtimeType}.',
  );
}
