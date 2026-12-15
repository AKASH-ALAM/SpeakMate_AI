import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speakmate_ai/core/voice/platform_voice_recording_service.dart';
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
    final previous = state.asData?.value;
    final completed = draft.copyWith(onboardingCompleted: true);
    await _clearTemporaryRecordingsIfWithdrawn(previous, completed);
    await ref.read(learnerPreferencesRepositoryProvider).save(completed);
    state = AsyncData(completed);
  }

  Future<void> updatePreferences(LearnerPreferences updated) async {
    final previous = state.asData?.value;
    await _clearTemporaryRecordingsIfWithdrawn(previous, updated);
    await ref.read(learnerPreferencesRepositoryProvider).save(updated);
    state = AsyncData(updated);
  }

  Future<void> resetPreferences() async {
    await _deleteAllTemporaryRecordings();
    await ref.read(learnerPreferencesRepositoryProvider).clear();
    state = const AsyncData(LearnerPreferences.defaults);
  }

  Future<void> _clearTemporaryRecordingsIfWithdrawn(
    LearnerPreferences? previous,
    LearnerPreferences next,
  ) async {
    if (previous?.recordVoiceConsent == true && !next.recordVoiceConsent) {
      await _deleteAllTemporaryRecordings();
    }
  }

  Future<void> _deleteAllTemporaryRecordings() async {
    final service = ref.read(voiceRecordingServiceFactoryProvider)();
    try {
      await service.deleteAllTemporaryRecordings();
    } finally {
      await service.dispose();
    }
  }
}

final learnerPreferencesProvider =
    AsyncNotifierProvider<LearnerPreferencesNotifier, LearnerPreferences>(
      LearnerPreferencesNotifier.new,
    );
