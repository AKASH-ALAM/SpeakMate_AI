import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:speakmate_ai/app/theme/app_theme.dart';
import 'package:speakmate_ai/features/onboarding/application/onboarding_providers.dart';
import 'package:speakmate_ai/features/onboarding/data/local_learner_preferences_repository.dart';
import 'package:speakmate_ai/features/onboarding/domain/learner_preferences.dart';
import 'package:speakmate_ai/features/onboarding/presentation/onboarding_screen.dart';

void main() {
  testWidgets(
    'completes 4-step onboarding and persists chosen privacy-first preferences',
    (WidgetTester tester) async {
      final repo = InMemoryLearnerPreferencesRepository();
      var completedCalls = 0;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            learnerPreferencesRepositoryProvider.overrideWithValue(repo),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: OnboardingScreen(onCompleted: () => completedCalls++),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Step 1: Goal
      expect(find.text('Step 1 of 4'), findsOneWidget);
      await tester.tap(find.text('Job Interviews & Workplace'));
      await tester.pump();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Step 2: Starting Point + Non-Certification Disclaimer
      expect(find.text('Step 2 of 4'), findsOneWidget);
      expect(
        find.textContaining(
          'CEFR-inspired study guides, not a formal certification',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Starting from the Basics'));
      await tester.pump();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Step 3: Daily Pace & Bangla toggle
      expect(find.text('Step 3 of 4'), findsOneWidget);
      await tester.tap(find.text('15 minutes / day — Light Pace'));
      await tester.pump();

      const banglaStep3Header = 'প্রতিদিন কতটুকু সময় অনুশীলন করতে চান?';
      expect(find.text(banglaStep3Header), findsOneWidget);

      await tester.ensureVisible(find.text('Show Bangla explanations'));
      await tester.tap(find.text('Show Bangla explanations'));
      await tester.pump();
      expect(find.text(banglaStep3Header), findsNothing);

      await tester.tap(find.text('Show Bangla explanations'));
      await tester.pump();
      expect(find.text(banglaStep3Header), findsOneWidget);

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Step 4: Privacy & Accessibility
      expect(find.text('Step 4 of 4'), findsOneWidget);
      expect(find.text('Your voice stays private'), findsOneWidget);

      final recordingConsentSwitch = tester.widget<SwitchListTile>(
        find.byKey(const ValueKey<String>('onboarding_record_voice_consent')),
      );
      expect(recordingConsentSwitch.value, isFalse);

      final leaderboardSwitch = tester.widget<SwitchListTile>(
        find.widgetWithText(SwitchListTile, 'Join public weekly leaderboard'),
      );
      expect(leaderboardSwitch.value, isFalse);

      await tester.ensureVisible(find.text('Allow optional voice recording'));
      await tester.tap(find.text('Allow optional voice recording'));
      await tester.pump();

      await tester.ensureVisible(find.text('Prefer non-recording exercises'));
      await tester.tap(find.text('Prefer non-recording exercises'));
      await tester.pump();

      await tester.tap(find.text('Start Learning'));
      await tester.pumpAndSettle();

      expect(completedCalls, 1);
      expect(repo.current.onboardingCompleted, isTrue);
      expect(repo.current.goal, LearningGoal.jobAndCareer);
      expect(repo.current.startingLevel, StartingLevelChoice.preA1);
      expect(repo.current.dailyTarget, DailyStudyTarget.minutes15);
      expect(repo.current.banglaExplanationsEnabled, isTrue);
      expect(repo.current.preferNonRecordingMode, isTrue);
      expect(repo.current.recordVoiceConsent, isTrue);
      expect(repo.current.leaderboardOptIn, isFalse);
    },
  );

  testWidgets(
    'supports back navigation and recovers cleanly from storage save failure',
    (WidgetTester tester) async {
      final repo = InMemoryLearnerPreferencesRepository(failOnSave: true);
      var completedCalls = 0;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            learnerPreferencesRepositoryProvider.overrideWithValue(repo),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: OnboardingScreen(onCompleted: () => completedCalls++),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Higher Study & Travel'));
      await tester.pump();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(find.text('Step 2 of 4'), findsOneWidget);
      await tester.tap(find.text('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Step 1 of 4'), findsOneWidget);

      // Advance to Step 4
      for (var step = 0; step < 3; step++) {
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();
      }
      expect(find.text('Step 4 of 4'), findsOneWidget);

      // First save fails
      await tester.tap(find.text('Start Learning'));
      await tester.pumpAndSettle();
      expect(
        find.text('Could not save your preferences. Please try again.'),
        findsOneWidget,
      );
      expect(completedCalls, 0);

      // Retry succeeds
      repo.failOnSave = false;
      await tester.tap(find.text('Start Learning'));
      await tester.pumpAndSettle();
      expect(completedCalls, 1);
      expect(repo.current.goal, LearningGoal.studyAndTravel);
      expect(repo.current.onboardingCompleted, isTrue);
    },
  );

  testWidgets(
    'renders all four onboarding steps at 320x568 with 1.8x text scale in dark mode',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.8;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final repo = InMemoryLearnerPreferencesRepository();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            learnerPreferencesRepositoryProvider.overrideWithValue(repo),
          ],
          child: MaterialApp(
            theme: AppTheme.dark(),
            home: const OnboardingScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      for (var step = 0; step < 3; step++) {
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      expect(find.text('Start Learning'), findsOneWidget);
      await tester.tap(find.text('Start Learning'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(repo.current.onboardingCompleted, isTrue);
    },
  );
}
