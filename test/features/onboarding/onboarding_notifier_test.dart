import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:speakmate_ai/features/onboarding/application/onboarding_providers.dart';
import 'package:speakmate_ai/features/onboarding/data/local_learner_preferences_repository.dart';
import 'package:speakmate_ai/features/onboarding/domain/learner_preferences.dart';

void main() {
  group('LearnerPreferences defaults', () {
    test('enforce privacy-first defaults', () {
      const defaults = LearnerPreferences.defaults;
      expect(defaults.onboardingCompleted, isFalse);
      expect(defaults.goal, LearningGoal.everydayConversation);
      expect(defaults.startingLevel, StartingLevelChoice.a1);
      expect(defaults.dailyTarget, DailyStudyTarget.minutes25);
      expect(defaults.banglaExplanationsEnabled, isTrue);
      expect(defaults.preferNonRecordingMode, isFalse);
      expect(defaults.leaderboardOptIn, isFalse);
    });
  });

  group('LocalLearnerPreferencesRepository', () {
    test('persists and loads all preference fields cleanly', () async {
      final store = InMemoryKeyValueStore();
      final repo = LocalLearnerPreferencesRepository(store: store);

      const saved = LearnerPreferences(
        onboardingCompleted: true,
        goal: LearningGoal.jobAndCareer,
        startingLevel: StartingLevelChoice.a2,
        dailyTarget: DailyStudyTarget.minutes35,
        banglaExplanationsEnabled: false,
        preferNonRecordingMode: true,
        leaderboardOptIn: true,
      );

      await repo.save(saved);
      final loaded = await repo.load();

      expect(loaded, saved);
    });

    test(
      'falls back safely when stored values are unknown or malformed',
      () async {
        final store = InMemoryKeyValueStore({
          LocalLearnerPreferencesRepository.keyOnboardingCompleted:
              'not_a_bool',
          LocalLearnerPreferencesRepository.keyGoal: 'unknown_goal_v99',
          LocalLearnerPreferencesRepository.keyStartingLevel: 'invalid_cefr',
          LocalLearnerPreferencesRepository.keyDailyTarget: '999_min',
          LocalLearnerPreferencesRepository.keyBanglaEnabled: 123,
          LocalLearnerPreferencesRepository.keyNonRecordingMode: 'yes',
          LocalLearnerPreferencesRepository.keyLeaderboardOptIn: 1,
        });
        final repo = LocalLearnerPreferencesRepository(store: store);

        final loaded = await repo.load();

        expect(loaded, LearnerPreferences.defaults);
      },
    );

    test('clear restores default preferences', () async {
      final store = InMemoryKeyValueStore();
      final repo = LocalLearnerPreferencesRepository(store: store);

      await repo.save(
        const LearnerPreferences(
          onboardingCompleted: true,
          goal: LearningGoal.studyAndTravel,
          leaderboardOptIn: true,
        ),
      );
      await repo.clear();

      expect(await repo.load(), LearnerPreferences.defaults);
    });
  });

  group('LearnerPreferencesNotifier', () {
    test('loads, completes, updates, and resets preferences', () async {
      final repo = InMemoryLearnerPreferencesRepository();
      final container = ProviderContainer(
        overrides: [
          learnerPreferencesRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(container.dispose);

      final initial = await container.read(learnerPreferencesProvider.future);
      expect(initial, LearnerPreferences.defaults);

      const draft = LearnerPreferences(
        goal: LearningGoal.pronunciationAndConfidence,
        startingLevel: StartingLevelChoice.preA1,
        dailyTarget: DailyStudyTarget.minutes15,
        banglaExplanationsEnabled: true,
        preferNonRecordingMode: true,
        leaderboardOptIn: false,
      );

      await container
          .read(learnerPreferencesProvider.notifier)
          .completeOnboarding(draft);

      final afterComplete = container
          .read(learnerPreferencesProvider)
          .asData
          ?.value;
      expect(afterComplete, draft.copyWith(onboardingCompleted: true));
      expect(repo.current.onboardingCompleted, isTrue);

      await container
          .read(learnerPreferencesProvider.notifier)
          .updatePreferences(
            afterComplete!.copyWith(banglaExplanationsEnabled: false),
          );
      expect(repo.current.banglaExplanationsEnabled, isFalse);

      await container
          .read(learnerPreferencesProvider.notifier)
          .resetPreferences();
      expect(
        container.read(learnerPreferencesProvider).asData?.value,
        LearnerPreferences.defaults,
      );
      expect(repo.current, LearnerPreferences.defaults);
    });
  });
}
