import 'package:speakmate_ai/features/onboarding/domain/learner_preferences.dart';

abstract interface class LearnerPreferencesRepository {
  Future<LearnerPreferences> load();

  Future<void> save(LearnerPreferences preferences);

  Future<void> clear();
}
