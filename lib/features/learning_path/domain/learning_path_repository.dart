import 'package:speakmate_ai/features/learning_path/domain/course_path_models.dart';
import 'package:speakmate_ai/features/onboarding/domain/learner_preferences.dart';

abstract interface class LearningPathRepository {
  Future<CoursePathOverview> loadA1CoursePath({
    required LearnerPreferences preferences,
  });
}
