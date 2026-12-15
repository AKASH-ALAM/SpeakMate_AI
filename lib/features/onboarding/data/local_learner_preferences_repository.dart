import 'package:shared_preferences/shared_preferences.dart';
import 'package:speakmate_ai/features/onboarding/domain/learner_preferences.dart';
import 'package:speakmate_ai/features/onboarding/domain/learner_preferences_repository.dart';

abstract interface class PreferencesKeyValueStore {
  Future<bool?> getBool(String key);

  Future<void> setBool(String key, bool value);

  Future<String?> getString(String key);

  Future<void> setString(String key, String value);

  Future<void> removeAll(Set<String> keys);
}

class SharedPreferencesAsyncStore implements PreferencesKeyValueStore {
  SharedPreferencesAsync? _cachedPrefs;

  SharedPreferencesAsync get _prefs =>
      _cachedPrefs ??= SharedPreferencesAsync();

  @override
  Future<bool?> getBool(String key) => _prefs.getBool(key);

  @override
  Future<void> setBool(String key, bool value) => _prefs.setBool(key, value);

  @override
  Future<String?> getString(String key) => _prefs.getString(key);

  @override
  Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);

  @override
  Future<void> removeAll(Set<String> keys) => _prefs.clear(allowList: keys);
}

class InMemoryKeyValueStore implements PreferencesKeyValueStore {
  InMemoryKeyValueStore([Map<String, Object>? initialData])
    : _data = Map<String, Object>.from(initialData ?? const {});

  final Map<String, Object> _data;

  @override
  Future<bool?> getBool(String key) async {
    final value = _data[key];
    return value is bool ? value : null;
  }

  @override
  Future<void> setBool(String key, bool value) async {
    _data[key] = value;
  }

  @override
  Future<String?> getString(String key) async {
    final value = _data[key];
    return value is String ? value : null;
  }

  @override
  Future<void> setString(String key, String value) async {
    _data[key] = value;
  }

  @override
  Future<void> removeAll(Set<String> keys) async {
    for (final key in keys) {
      _data.remove(key);
    }
  }
}

class LocalLearnerPreferencesRepository
    implements LearnerPreferencesRepository {
  LocalLearnerPreferencesRepository({PreferencesKeyValueStore? store})
    : _store = store ?? SharedPreferencesAsyncStore();

  static const String keyOnboardingCompleted =
      'sm_pref_v1_onboarding_completed';
  static const String keyGoal = 'sm_pref_v1_goal';
  static const String keyStartingLevel = 'sm_pref_v1_starting_level';
  static const String keyDailyTarget = 'sm_pref_v1_daily_target';
  static const String keyBanglaEnabled = 'sm_pref_v1_bangla_enabled';
  static const String keyNonRecordingMode = 'sm_pref_v1_non_recording_mode';
  static const String keyRecordVoiceConsent = 'sm_pref_v1_record_voice_consent';
  static const String keyLeaderboardOptIn = 'sm_pref_v1_leaderboard_opt_in';

  static const Set<String> _allKeys = {
    keyOnboardingCompleted,
    keyGoal,
    keyStartingLevel,
    keyDailyTarget,
    keyBanglaEnabled,
    keyNonRecordingMode,
    keyRecordVoiceConsent,
    keyLeaderboardOptIn,
  };

  final PreferencesKeyValueStore _store;

  @override
  Future<LearnerPreferences> load() async {
    final onboardingCompleted = await _store.getBool(keyOnboardingCompleted);
    final goalKey = await _store.getString(keyGoal);
    final startingLevelKey = await _store.getString(keyStartingLevel);
    final dailyTargetKey = await _store.getString(keyDailyTarget);
    final banglaEnabled = await _store.getBool(keyBanglaEnabled);
    final nonRecordingMode = await _store.getBool(keyNonRecordingMode);
    final recordVoiceConsent = await _store.getBool(keyRecordVoiceConsent);
    final leaderboardOptIn = await _store.getBool(keyLeaderboardOptIn);

    return LearnerPreferences(
      onboardingCompleted:
          onboardingCompleted ??
          LearnerPreferences.defaults.onboardingCompleted,
      goal: LearningGoal.fromStorageKey(goalKey),
      startingLevel: StartingLevelChoice.fromStorageKey(startingLevelKey),
      dailyTarget: DailyStudyTarget.fromStorageKey(dailyTargetKey),
      banglaExplanationsEnabled:
          banglaEnabled ??
          LearnerPreferences.defaults.banglaExplanationsEnabled,
      preferNonRecordingMode:
          nonRecordingMode ??
          LearnerPreferences.defaults.preferNonRecordingMode,
      recordVoiceConsent:
          recordVoiceConsent ?? LearnerPreferences.defaults.recordVoiceConsent,
      leaderboardOptIn:
          leaderboardOptIn ?? LearnerPreferences.defaults.leaderboardOptIn,
    );
  }

  @override
  Future<void> save(LearnerPreferences preferences) async {
    await _store.setBool(
      keyOnboardingCompleted,
      preferences.onboardingCompleted,
    );
    await _store.setString(keyGoal, preferences.goal.storageKey);
    await _store.setString(
      keyStartingLevel,
      preferences.startingLevel.storageKey,
    );
    await _store.setString(keyDailyTarget, preferences.dailyTarget.storageKey);
    await _store.setBool(
      keyBanglaEnabled,
      preferences.banglaExplanationsEnabled,
    );
    await _store.setBool(
      keyNonRecordingMode,
      preferences.preferNonRecordingMode,
    );
    await _store.setBool(keyRecordVoiceConsent, preferences.recordVoiceConsent);
    await _store.setBool(keyLeaderboardOptIn, preferences.leaderboardOptIn);
  }

  @override
  Future<void> clear() => _store.removeAll(_allKeys);
}

class InMemoryLearnerPreferencesRepository
    implements LearnerPreferencesRepository {
  InMemoryLearnerPreferencesRepository({
    LearnerPreferences initial = LearnerPreferences.defaults,
    this.failOnLoad = false,
    this.failOnSave = false,
  }) : _current = initial;

  LearnerPreferences _current;
  bool failOnLoad;
  bool failOnSave;

  LearnerPreferences get current => _current;

  @override
  Future<LearnerPreferences> load() async {
    if (failOnLoad) {
      throw Exception('Simulated load failure');
    }
    return _current;
  }

  @override
  Future<void> save(LearnerPreferences preferences) async {
    if (failOnSave) {
      throw Exception('Simulated storage failure');
    }
    _current = preferences;
  }

  @override
  Future<void> clear() async {
    _current = LearnerPreferences.defaults;
  }
}
