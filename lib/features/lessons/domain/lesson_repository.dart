import 'package:speakmate_ai/features/lessons/domain/lesson_models.dart';
import 'package:speakmate_ai/features/lessons/domain/lesson_schema_validator.dart';

class LessonLoadException implements Exception {
  const LessonLoadException({
    required this.lessonId,
    required this.message,
    this.validationIssues = const <LessonValidationIssue>[],
  });

  final String lessonId;
  final String message;
  final List<LessonValidationIssue> validationIssues;

  @override
  String toString() {
    if (validationIssues.isEmpty) {
      return 'LessonLoadException($lessonId): $message';
    }
    return 'LessonLoadException($lessonId): $message '
        '(${validationIssues.map((issue) => issue.code).join(', ')})';
  }
}

abstract interface class LessonRepository {
  Future<LessonPack> loadPublishedLesson(String lessonId);
}
