import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speakmate_ai/features/onboarding/data/local_learner_preferences_repository.dart';
import 'package:speakmate_ai/features/onboarding/domain/learner_preferences.dart';
import 'package:speakmate_ai/features/onboarding/domain/learner_preferences_repository.dart';

final learnerPreferencesRepositoryProvider =
    Provider<LearnerPreferencesRepository>((ref) {
      return LocalLearnerPreferencesRepository();
    });

class LearnerPreferencesNotifier extends AsyncNotifier<LearnerPreferences> {
  @override
  Future<LearnerPreferences> build() {
    return ref.read(learnerPreferencesRepositoryProvider).load();
  }

  Future<void> completeOnboarding(LearnerPreferences draft) async {
    final completed = draft.copyWith(onboardingCompleted: true);
    await ref.read(learnerPreferencesRepositoryProvider).save(completed);
    state = AsyncData(completed);
  }

  Future<void> updatePreferences(LearnerPreferences updated) async {
    await ref.read(learnerPreferencesRepositoryProvider).save(updated);
    state = AsyncData(updated);
  }

  Future<void> resetPreferences() async {
    await ref.read(learnerPreferencesRepositoryProvider).clear();
    state = const AsyncData(LearnerPreferences.defaults);
  }
}

final learnerPreferencesProvider =
    AsyncNotifierProvider<LearnerPreferencesNotifier, LearnerPreferences>(
      LearnerPreferencesNotifier.new,
    );
