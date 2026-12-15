import 'package:flutter/material.dart';

enum LearningGoal {
  everydayConversation(
    storageKey: 'everyday_conversation',
    titleEn: 'Everyday Conversation',
    subtitleBn: 'দৈনন্দিন জীবনে সাবলীলভাবে ইংরেজি শোনা ও কথা বলা।',
    icon: Icons.chat_bubble_outline,
  ),
  jobAndCareer(
    storageKey: 'job_and_career',
    titleEn: 'Job Interviews & Workplace',
    subtitleBn: 'চাকরির ইন্টারভিউ ও অফিসে আত্মবিশ্বাসের সাথে ইংরেজি বলা।',
    icon: Icons.work_outline,
  ),
  studyAndTravel(
    storageKey: 'study_and_travel',
    titleEn: 'Higher Study & Travel',
    subtitleBn: 'উচ্চশিক্ষা ও বিদেশ ভ্রমণের বাস্তব পরিস্থিতিতে যোগাযোগ করা।',
    icon: Icons.flight_takeoff_outlined,
  ),
  pronunciationAndConfidence(
    storageKey: 'pronunciation_and_confidence',
    titleEn: 'Clear Pronunciation & Confidence',
    subtitleBn: 'স্পষ্ট উচ্চারণ, শ্যাডোয়িং ও জড়তা কাটিয়ে ইংরেজি চর্চা।',
    icon: Icons.record_voice_over_outlined,
  );

  const LearningGoal({
    required this.storageKey,
    required this.titleEn,
    required this.subtitleBn,
    required this.icon,
  });

  final String storageKey;
  final String titleEn;
  final String subtitleBn;
  final IconData icon;

  static LearningGoal fromStorageKey(String? key) {
    for (final value in LearningGoal.values) {
      if (value.storageKey == key) {
        return value;
      }
    }
    return LearningGoal.everydayConversation;
  }
}

enum StartingLevelChoice {
  preA1(
    storageKey: 'pre_a1',
    badge: 'Pre-A1 • Starter',
    titleEn: 'Starting from the Basics',
    subtitleBn: 'বেসিক শব্দ, ধ্বনি ও খুব সহজ অভিবাদন থেকে শুরু করতে চাই।',
    isRecommended: false,
  ),
  a1(
    storageKey: 'a1',
    badge: 'A1 • Recommended',
    titleEn: 'Beginner Everyday English',
    subtitleBn:
        'সহজ বাক্য বুঝি, কিন্তু গুছিয়ে কথা বলতে ২৮ দিনের A1 কোর্স থেকে শুরু করতে চাই।',
    isRecommended: true,
  ),
  a2(
    storageKey: 'a2',
    badge: 'A2 • Elementary',
    titleEn: 'Familiar with Simple Sentences',
    subtitleBn:
        'পরিচিত বিষয়ে অল্প কথা বলতে পারি, নিয়মিত অনুশীলনে আরও সাবলীল হতে চাই।',
    isRecommended: false,
  );

  const StartingLevelChoice({
    required this.storageKey,
    required this.badge,
    required this.titleEn,
    required this.subtitleBn,
    required this.isRecommended,
  });

  final String storageKey;
  final String badge;
  final String titleEn;
  final String subtitleBn;
  final bool isRecommended;

  static StartingLevelChoice fromStorageKey(String? key) {
    for (final value in StartingLevelChoice.values) {
      if (value.storageKey == key) {
        return value;
      }
    }
    return StartingLevelChoice.a1;
  }
}

enum DailyStudyTarget {
  minutes15(
    minutes: 15,
    storageKey: '15_min',
    titleEn: '15 minutes / day — Light Pace',
    subtitleBn: 'ব্যস্ত দিনের জন্য সংক্ষিপ্ত ও নিয়মিত অনুশীলন।',
    isRecommended: false,
  ),
  minutes25(
    minutes: 25,
    storageKey: '25_min',
    titleEn: '25 minutes / day — Balanced Lesson',
    subtitleBn:
        'লিসেনিং, উচ্চারণ, শ্যাডোয়িং ও স্পিকিংয়ের পূর্ণাঙ্গ দৈনিক পাঠ।',
    isRecommended: true,
  ),
  minutes35(
    minutes: 35,
    storageKey: '35_min',
    titleEn: '35 minutes / day — Focused Practice',
    subtitleBn: 'মূল পাঠের পাশাপাশি অতিরিক্ত রিভিশন ও উচ্চারণ অনুশীলন।',
    isRecommended: false,
  );

  const DailyStudyTarget({
    required this.minutes,
    required this.storageKey,
    required this.titleEn,
    required this.subtitleBn,
    required this.isRecommended,
  });

  final int minutes;
  final String storageKey;
  final String titleEn;
  final String subtitleBn;
  final bool isRecommended;

  static DailyStudyTarget fromStorageKey(String? key) {
    for (final value in DailyStudyTarget.values) {
      if (value.storageKey == key) {
        return value;
      }
    }
    return DailyStudyTarget.minutes25;
  }
}

@immutable
class LearnerPreferences {
  const LearnerPreferences({
    this.onboardingCompleted = false,
    this.goal = LearningGoal.everydayConversation,
    this.startingLevel = StartingLevelChoice.a1,
    this.dailyTarget = DailyStudyTarget.minutes25,
    this.banglaExplanationsEnabled = true,
    this.preferNonRecordingMode = false,
    this.recordVoiceConsent = false,
    this.leaderboardOptIn = false,
  });

  static const LearnerPreferences defaults = LearnerPreferences();

  final bool onboardingCompleted;
  final LearningGoal goal;
  final StartingLevelChoice startingLevel;
  final DailyStudyTarget dailyTarget;
  final bool banglaExplanationsEnabled;
  final bool preferNonRecordingMode;
  final bool recordVoiceConsent;
  final bool leaderboardOptIn;

  LearnerPreferences copyWith({
    bool? onboardingCompleted,
    LearningGoal? goal,
    StartingLevelChoice? startingLevel,
    DailyStudyTarget? dailyTarget,
    bool? banglaExplanationsEnabled,
    bool? preferNonRecordingMode,
    bool? recordVoiceConsent,
    bool? leaderboardOptIn,
  }) {
    return LearnerPreferences(
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      goal: goal ?? this.goal,
      startingLevel: startingLevel ?? this.startingLevel,
      dailyTarget: dailyTarget ?? this.dailyTarget,
      banglaExplanationsEnabled:
          banglaExplanationsEnabled ?? this.banglaExplanationsEnabled,
      preferNonRecordingMode:
          preferNonRecordingMode ?? this.preferNonRecordingMode,
      recordVoiceConsent: recordVoiceConsent ?? this.recordVoiceConsent,
      leaderboardOptIn: leaderboardOptIn ?? this.leaderboardOptIn,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is LearnerPreferences &&
        other.onboardingCompleted == onboardingCompleted &&
        other.goal == goal &&
        other.startingLevel == startingLevel &&
        other.dailyTarget == dailyTarget &&
        other.banglaExplanationsEnabled == banglaExplanationsEnabled &&
        other.preferNonRecordingMode == preferNonRecordingMode &&
        other.recordVoiceConsent == recordVoiceConsent &&
        other.leaderboardOptIn == leaderboardOptIn;
  }

  @override
  int get hashCode => Object.hash(
    onboardingCompleted,
    goal,
    startingLevel,
    dailyTarget,
    banglaExplanationsEnabled,
    preferNonRecordingMode,
    recordVoiceConsent,
    leaderboardOptIn,
  );
}
