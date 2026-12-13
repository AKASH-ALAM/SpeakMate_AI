import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speakmate_ai/features/lessons/data/local_asset_lesson_repository.dart';
import 'package:speakmate_ai/features/lessons/domain/lesson_models.dart';
import 'package:speakmate_ai/features/lessons/domain/lesson_repository.dart';

final lessonRepositoryProvider = Provider<LessonRepository>((ref) {
  return LocalAssetLessonRepository();
});

final publishedLessonProvider = FutureProvider.family<LessonPack, String>((
  ref,
  lessonId,
) {
  return ref.watch(lessonRepositoryProvider).loadPublishedLesson(lessonId);
});
