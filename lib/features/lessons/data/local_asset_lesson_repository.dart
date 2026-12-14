import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:speakmate_ai/features/lessons/domain/lesson_models.dart';
import 'package:speakmate_ai/features/lessons/domain/lesson_repository.dart';
import 'package:speakmate_ai/features/lessons/domain/lesson_schema_validator.dart';

class LocalAssetLessonRepository implements LessonRepository {
  LocalAssetLessonRepository({
    AssetBundle? bundle,
    this.assetDirectory = 'assets/lessons',
  }) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  final String assetDirectory;

  @override
  Future<LessonPack> loadPublishedLesson(String lessonId) async {
    final assetPath = '$assetDirectory/$lessonId.json';
    final String rawJson;
    try {
      // Read fresh from the bundle instead of the global string cache so a
      // reload picks up corrected lesson content and widget tests do not reuse
      // a cache entry created in a previous test's async zone.
      rawJson = await _bundle.loadString(assetPath, cache: false);
    } catch (_) {
      throw LessonLoadException(
        lessonId: lessonId,
        message: 'Could not find bundled lesson asset at $assetPath.',
      );
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(rawJson);
    } on FormatException catch (error) {
      throw LessonLoadException(
        lessonId: lessonId,
        message: 'Invalid JSON syntax in $assetPath: ${error.message}',
      );
    }

    if (decoded is! Map<Object?, Object?>) {
      throw LessonLoadException(
        lessonId: lessonId,
        message: 'Expected top-level JSON object in $assetPath.',
      );
    }

    final map = <String, Object?>{};
    for (final entry in decoded.entries) {
      final key = entry.key;
      if (key is! String) {
        throw LessonLoadException(
          lessonId: lessonId,
          message: 'Encountered non-string key in $assetPath.',
        );
      }
      map[key] = entry.value;
    }

    final LessonPack pack;
    try {
      pack = LessonPack.fromJson(map);
    } on LessonFormatException catch (error) {
      throw LessonLoadException(lessonId: lessonId, message: error.message);
    }

    final validation = LessonSchemaValidator.validate(
      pack,
      requireLearnerPublishable: true,
    );
    if (!validation.isValid) {
      throw LessonLoadException(
        lessonId: lessonId,
        message: 'Lesson failed learner publication schema validation.',
        validationIssues: validation.issues,
      );
    }

    return pack;
  }
}

class InMemoryLessonRepository implements LessonRepository {
  InMemoryLessonRepository(Map<String, LessonPack> lessons)
    : _lessons = Map<String, LessonPack>.from(lessons);

  final Map<String, LessonPack> _lessons;

  @override
  Future<LessonPack> loadPublishedLesson(String lessonId) async {
    final pack = _lessons[lessonId];
    if (pack == null) {
      throw LessonLoadException(
        lessonId: lessonId,
        message: 'Lesson "$lessonId" was not found.',
      );
    }

    final validation = LessonSchemaValidator.validate(
      pack,
      requireLearnerPublishable: true,
    );
    if (!validation.isValid) {
      throw LessonLoadException(
        lessonId: lessonId,
        message: 'Lesson "$lessonId" is not valid or approved for learners.',
        validationIssues: validation.issues,
      );
    }

    return pack;
  }
}
