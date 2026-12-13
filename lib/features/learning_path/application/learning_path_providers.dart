import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speakmate_ai/features/learning_path/data/mock_learning_path_repository.dart';
import 'package:speakmate_ai/features/learning_path/domain/course_path_models.dart';
import 'package:speakmate_ai/features/learning_path/domain/learning_path_repository.dart';
import 'package:speakmate_ai/features/onboarding/application/onboarding_providers.dart';

final learningPathRepositoryProvider = Provider<LearningPathRepository>((ref) {
  return const MockLearningPathRepository();
});

final coursePathOverviewProvider = FutureProvider<CoursePathOverview>((
  ref,
) async {
  final preferences = await ref.watch(learnerPreferencesProvider.future);
  return ref
      .watch(learningPathRepositoryProvider)
      .loadA1CoursePath(preferences: preferences);
});
