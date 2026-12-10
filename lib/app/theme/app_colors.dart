import 'package:flutter/material.dart';

abstract final class AppColors {
  static const Color seedTeal = Color(0xFF0F766E);
}

@immutable
class SpeakMateSemanticColors extends ThemeExtension<SpeakMateSemanticColors> {
  const SpeakMateSemanticColors({
    required this.mastery,
    required this.masteryContainer,
    required this.onMasteryContainer,
    required this.practice,
    required this.practiceContainer,
    required this.onPracticeContainer,
    required this.exam,
    required this.examContainer,
    required this.onExamContainer,
    required this.streak,
    required this.streakContainer,
    required this.onStreakContainer,
    required this.locked,
    required this.lockedContainer,
    required this.onLockedContainer,
  });

  final Color mastery;
  final Color masteryContainer;
  final Color onMasteryContainer;
  final Color practice;
  final Color practiceContainer;
  final Color onPracticeContainer;
  final Color exam;
  final Color examContainer;
  final Color onExamContainer;
  final Color streak;
  final Color streakContainer;
  final Color onStreakContainer;
  final Color locked;
  final Color lockedContainer;
  final Color onLockedContainer;

  static const SpeakMateSemanticColors light = SpeakMateSemanticColors(
    mastery: Color(0xFF15803D),
    masteryContainer: Color(0xFFDCFCE7),
    onMasteryContainer: Color(0xFF052E16),
    practice: Color(0xFF0369A1),
    practiceContainer: Color(0xFFE0F2FE),
    onPracticeContainer: Color(0xFF082F49),
    exam: Color(0xFF6D28D9),
    examContainer: Color(0xFFEDE9FE),
    onExamContainer: Color(0xFF2E1065),
    streak: Color(0xFFB45309),
    streakContainer: Color(0xFFFEF3C7),
    onStreakContainer: Color(0xFF451A03),
    locked: Color(0xFF475569),
    lockedContainer: Color(0xFFE2E8F0),
    onLockedContainer: Color(0xFF1E293B),
  );

  static const SpeakMateSemanticColors dark = SpeakMateSemanticColors(
    mastery: Color(0xFF86EFAC),
    masteryContainer: Color(0xFF14532D),
    onMasteryContainer: Color(0xFFDCFCE7),
    practice: Color(0xFF7DD3FC),
    practiceContainer: Color(0xFF0C4A6E),
    onPracticeContainer: Color(0xFFE0F2FE),
    exam: Color(0xFFC4B5FD),
    examContainer: Color(0xFF4C1D95),
    onExamContainer: Color(0xFFEDE9FE),
    streak: Color(0xFFFCD34D),
    streakContainer: Color(0xFF78350F),
    onStreakContainer: Color(0xFFFEF3C7),
    locked: Color(0xFFCBD5E1),
    lockedContainer: Color(0xFF334155),
    onLockedContainer: Color(0xFFF1F5F9),
  );

  static SpeakMateSemanticColors of(BuildContext context) {
    final extension = Theme.of(context).extension<SpeakMateSemanticColors>();
    if (extension != null) {
      return extension;
    }
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }

  @override
  SpeakMateSemanticColors copyWith({
    Color? mastery,
    Color? masteryContainer,
    Color? onMasteryContainer,
    Color? practice,
    Color? practiceContainer,
    Color? onPracticeContainer,
    Color? exam,
    Color? examContainer,
    Color? onExamContainer,
    Color? streak,
    Color? streakContainer,
    Color? onStreakContainer,
    Color? locked,
    Color? lockedContainer,
    Color? onLockedContainer,
  }) {
    return SpeakMateSemanticColors(
      mastery: mastery ?? this.mastery,
      masteryContainer: masteryContainer ?? this.masteryContainer,
      onMasteryContainer: onMasteryContainer ?? this.onMasteryContainer,
      practice: practice ?? this.practice,
      practiceContainer: practiceContainer ?? this.practiceContainer,
      onPracticeContainer: onPracticeContainer ?? this.onPracticeContainer,
      exam: exam ?? this.exam,
      examContainer: examContainer ?? this.examContainer,
      onExamContainer: onExamContainer ?? this.onExamContainer,
      streak: streak ?? this.streak,
      streakContainer: streakContainer ?? this.streakContainer,
      onStreakContainer: onStreakContainer ?? this.onStreakContainer,
      locked: locked ?? this.locked,
      lockedContainer: lockedContainer ?? this.lockedContainer,
      onLockedContainer: onLockedContainer ?? this.onLockedContainer,
    );
  }

  @override
  SpeakMateSemanticColors lerp(
    ThemeExtension<SpeakMateSemanticColors>? other,
    double t,
  ) {
    if (other is! SpeakMateSemanticColors) {
      return this;
    }
    return SpeakMateSemanticColors(
      mastery: Color.lerp(mastery, other.mastery, t) ?? mastery,
      masteryContainer:
          Color.lerp(masteryContainer, other.masteryContainer, t) ??
          masteryContainer,
      onMasteryContainer:
          Color.lerp(onMasteryContainer, other.onMasteryContainer, t) ??
          onMasteryContainer,
      practice: Color.lerp(practice, other.practice, t) ?? practice,
      practiceContainer:
          Color.lerp(practiceContainer, other.practiceContainer, t) ??
          practiceContainer,
      onPracticeContainer:
          Color.lerp(onPracticeContainer, other.onPracticeContainer, t) ??
          onPracticeContainer,
      exam: Color.lerp(exam, other.exam, t) ?? exam,
      examContainer:
          Color.lerp(examContainer, other.examContainer, t) ?? examContainer,
      onExamContainer:
          Color.lerp(onExamContainer, other.onExamContainer, t) ??
          onExamContainer,
      streak: Color.lerp(streak, other.streak, t) ?? streak,
      streakContainer:
          Color.lerp(streakContainer, other.streakContainer, t) ??
          streakContainer,
      onStreakContainer:
          Color.lerp(onStreakContainer, other.onStreakContainer, t) ??
          onStreakContainer,
      locked: Color.lerp(locked, other.locked, t) ?? locked,
      lockedContainer:
          Color.lerp(lockedContainer, other.lockedContainer, t) ??
          lockedContainer,
      onLockedContainer:
          Color.lerp(onLockedContainer, other.onLockedContainer, t) ??
          onLockedContainer,
    );
  }
}
