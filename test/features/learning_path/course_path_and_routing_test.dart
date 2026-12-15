import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:speakmate_ai/app/app.dart';
import 'package:speakmate_ai/app/theme/app_spacing.dart';
import 'package:speakmate_ai/core/voice/platform_voice_recording_service.dart';
import 'package:speakmate_ai/core/widgets/sm_button.dart';
import 'package:speakmate_ai/features/learning_path/presentation/widgets/path_node_card.dart';
import 'package:speakmate_ai/features/lessons/application/lesson_audio_providers.dart';
import 'package:speakmate_ai/features/lessons/application/lesson_providers.dart';
import 'package:speakmate_ai/features/lessons/application/lesson_session_notifier.dart';
import 'package:speakmate_ai/features/lessons/data/local_asset_lesson_repository.dart';
import 'package:speakmate_ai/features/lessons/domain/lesson_models.dart';
import 'package:speakmate_ai/features/onboarding/application/onboarding_providers.dart';
import 'package:speakmate_ai/features/onboarding/data/local_learner_preferences_repository.dart';
import 'package:speakmate_ai/features/onboarding/domain/learner_preferences.dart';

import '../../support/fake_lesson_audio_service.dart';
import '../../support/fake_voice_recording_service.dart';

late LessonPack _day1Pack;

ProviderScope _buildApp(
  InMemoryLearnerPreferencesRepository repo, {
  FakeVoiceRecordingServiceFactory? recordingFactory,
}) {
  final factory = recordingFactory ?? FakeVoiceRecordingServiceFactory();
  return ProviderScope(
    overrides: [
      learnerPreferencesRepositoryProvider.overrideWithValue(repo),
      lessonRepositoryProvider.overrideWithValue(
        InMemoryLessonRepository(<String, LessonPack>{
          kStarterLessonId: _day1Pack,
        }),
      ),
      lessonAudioServiceFactoryProvider.overrideWithValue(
        FakeLessonAudioServiceFactory().call,
      ),
      voiceRecordingServiceFactoryProvider.overrideWithValue(factory.call),
    ],
    child: const SpeakMateApp(),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    _day1Pack = await LocalAssetLessonRepository().loadPublishedLesson(
      kStarterLessonId,
    );
  });

  testWidgets(
    'redirects un-onboarded learners through 4-step onboarding to personalized Course Path',
    (WidgetTester tester) async {
      final repo = InMemoryLearnerPreferencesRepository();

      await tester.pumpWidget(_buildApp(repo));
      await tester.pumpAndSettle();

      // Redirected to /onboarding
      expect(find.text('Welcome to SpeakMate'), findsOneWidget);
      expect(find.text('Step 1 of 4'), findsOneWidget);

      // Step 1: Goal
      await tester.tap(find.text('Job Interviews & Workplace'));
      await tester.pump();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Step 2: Keep recommended A1
      expect(find.text('Step 2 of 4'), findsOneWidget);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Step 3: Select 35-minute target
      expect(find.text('Step 3 of 4'), findsOneWidget);
      final focusedPaceFinder = find.text(
        '35 minutes / day — Focused Practice',
      );
      await tester.ensureVisible(focusedPaceFinder);
      await tester.pumpAndSettle();
      await tester.tap(focusedPaceFinder);
      await tester.pump();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Step 4: Start Learning
      expect(find.text('Step 4 of 4'), findsOneWidget);
      await tester.tap(find.text('Start Learning'));
      await tester.pumpAndSettle();

      // Automatically redirected to /course with chosen preferences reflected
      expect(find.text('A1 Everyday English Path'), findsOneWidget);
      expect(find.text('35 min / day'), findsOneWidget);
      expect(find.text('Job Interviews & Workplace'), findsOneWidget);
      expect(repo.current.onboardingCompleted, isTrue);
    },
  );

  testWidgets(
    'shows startup load error screen and recovers cleanly when user taps Try Again',
    (WidgetTester tester) async {
      final repo = InMemoryLearnerPreferencesRepository(
        initial: const LearnerPreferences(onboardingCompleted: true),
        failOnLoad: true,
      );

      await tester.pumpWidget(_buildApp(repo));
      await tester.pumpAndSettle();

      expect(
        find.text('Could not load your study preferences.'),
        findsOneWidget,
      );
      expect(find.text('Try Again'), findsOneWidget);

      repo.failOnLoad = false;
      await tester.tap(find.text('Try Again'));
      await tester.pumpAndSettle();

      expect(find.text('A1 Everyday English Path'), findsOneWidget);
    },
  );

  testWidgets(
    'opens lesson, locked lesson, weekly exam, and monthly exam preview sheets cleanly',
    (WidgetTester tester) async {
      final repo = InMemoryLearnerPreferencesRepository(
        initial: const LearnerPreferences(onboardingCompleted: true),
      );

      await tester.pumpWidget(_buildApp(repo));
      await tester.pumpAndSettle();

      // 1. Current lesson preview -> navigate to Lesson tab
      final currentLessonFinder = find.text(
        "Asking Someone's Name and Country",
      );
      await tester.ensureVisible(currentLessonFinder);
      await tester.tap(currentLessonFinder);
      await tester.pumpAndSettle();

      expect(find.text('Learning Objective'), findsOneWidget);
      expect(find.text('Pronunciation & Listening Target'), findsOneWidget);
      final goToLessonFinder = find.text('Go to Lesson Tab');
      await tester.ensureVisible(goToLessonFinder);
      await tester.pumpAndSettle();
      expect(goToLessonFinder, findsOneWidget);

      await tester.tap(goToLessonFinder);
      await tester.pumpAndSettle();
      expect(find.text('Daily Lesson Player'), findsOneWidget);
      expect(find.text('Hello and Goodbye'), findsOneWidget);
      expect(find.textContaining('You opened Week 1, Day 3'), findsOneWidget);

      // Return to Course tab
      await tester.tap(find.text('Course'));
      await tester.pumpAndSettle();
      expect(find.text('A1 Everyday English Path'), findsOneWidget);

      // 2. Locked lesson preview -> shows prerequisite and no start CTA
      final lockedLessonFinder = find.text('Saying Where You Live');
      await tester.ensureVisible(lockedLessonFinder);
      await tester.tap(lockedLessonFinder);
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Unlocking depends on learning progress'),
        findsOneWidget,
      );
      expect(find.text('Go to Lesson Tab'), findsNothing);
      final closeLockedButton = find.text('Close');
      await tester.ensureVisible(closeLockedButton);
      await tester.pumpAndSettle();
      await tester.tap(closeLockedButton);
      await tester.pumpAndSettle();

      // 3. Weekly Exam preview -> 100-mark 8-category blueprint & XP separation notice
      final weeklyExamFinder = find.text('Week 1 Weekly Exam');
      await tester.ensureVisible(weeklyExamFinder);
      await tester.tap(weeklyExamFinder);
      await tester.pumpAndSettle();

      expect(
        find.textContaining('100-Mark 8-Category Blueprint'),
        findsOneWidget,
      );
      expect(find.text('Listening'), findsOneWidget);
      expect(find.text('20 marks'), findsOneWidget);
      expect(find.text('Pronunciation & Shadowing'), findsOneWidget);
      expect(find.text('15 marks'), findsWidgets);
      expect(
        find.textContaining('XP stays separate from exam marks'),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();

      // 4. Monthly Comprehensive Exam preview
      final monthlyExamFinder = find.text('A1 Monthly Comprehensive Exam');
      await tester.ensureVisible(monthlyExamFinder);
      await tester.tap(monthlyExamFinder);
      await tester.pumpAndSettle();

      expect(
        find.textContaining('100-Mark 8-Category Blueprint'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Complete all 4 learning weeks'),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'updates study preferences live from Course Path without leaving Course tab',
    (WidgetTester tester) async {
      final repo = InMemoryLearnerPreferencesRepository(
        initial: const LearnerPreferences(onboardingCompleted: true),
      );

      await tester.pumpWidget(_buildApp(repo));
      await tester.pumpAndSettle();

      const courseSubtitleBn =
          'দৈনন্দিন জীবনে ইংরেজি শোনা ও কথা বলার ৪ সপ্তাহের গাইডেড কোর্স।';
      expect(find.text(courseSubtitleBn), findsOneWidget);
      expect(find.text('25 min / day'), findsOneWidget);

      final editButton = find.text('Edit Study Preferences');
      await tester.ensureVisible(editButton);
      await tester.tap(editButton);
      await tester.pumpAndSettle();

      expect(find.text('Study Preferences'), findsOneWidget);

      final lightPaceOption = find.text('15 minutes / day — Light Pace');
      await tester.ensureVisible(lightPaceOption);
      await tester.tap(lightPaceOption);
      await tester.pump();

      final banglaSwitch = find.text('Show Bangla explanations');
      await tester.ensureVisible(banglaSwitch);
      await tester.tap(banglaSwitch);
      await tester.pump();

      await tester.tap(find.text('Save Preferences'));
      await tester.pumpAndSettle();

      // Still on Course Path with updated values
      expect(find.text('A1 Everyday English Path'), findsOneWidget);
      expect(find.text('15 min / day'), findsOneWidget);
      expect(find.text(courseSubtitleBn), findsNothing);
      expect(repo.current.dailyTarget, DailyStudyTarget.minutes15);
      expect(repo.current.banglaExplanationsEnabled, isFalse);
    },
  );

  testWidgets(
    'discards an active temporary recording when switching bottom navigation tabs',
    (WidgetTester tester) async {
      final repo = InMemoryLearnerPreferencesRepository(
        initial: const LearnerPreferences(
          onboardingCompleted: true,
          recordVoiceConsent: true,
        ),
      );
      final recordingFactory = FakeVoiceRecordingServiceFactory();

      await tester.pumpWidget(
        _buildApp(repo, recordingFactory: recordingFactory),
      );
      await tester.pumpAndSettle();

      final currentLessonFinder = find.text(
        "Asking Someone's Name and Country",
      );
      await tester.ensureVisible(currentLessonFinder);
      await tester.tap(currentLessonFinder);
      await tester.pumpAndSettle();
      final goToLessonFinder = find.text('Go to Lesson Tab');
      await tester.ensureVisible(goToLessonFinder);
      await tester.pumpAndSettle();
      await tester.tap(goToLessonFinder);
      await tester.pumpAndSettle();
      expect(find.text('Daily Lesson Player'), findsOneWidget);

      final container = ProviderScope.containerOf(
        tester.element(find.text('Daily Lesson Player')),
      );
      final notifier = container.read(lessonSessionProvider.notifier);
      for (var i = 0; i < 8; i++) {
        notifier.advanceToNextStep(_day1Pack);
      }
      await tester.pumpAndSettle();
      expect(find.text('Step 9 of 11'), findsOneWidget);

      final startFinder = find.byKey(
        const ValueKey<String>('voice_recorder_start'),
      );
      await tester.ensureVisible(startFinder);
      await tester.pumpAndSettle();
      await tester.tap(startFinder);
      await tester.pumpAndSettle();
      final recorder = recordingFactory.latest;
      expect(recorder.isRecording, isTrue);

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Course'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('A1 Everyday English Path'), findsOneWidget);
      expect(recorder.isRecording, isFalse);
      expect(recorder.discardCount, greaterThanOrEqualTo(1));

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Lesson'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Step 9 of 11'), findsOneWidget);
      expect(
        find.text(
          'Temporary recording was discarded when you left the activity.',
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('voice_recorder_start')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('voice_recorder_play')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'manages optional recording consent and temporary clip deletion from Study Preferences',
    (WidgetTester tester) async {
      final repo = InMemoryLearnerPreferencesRepository(
        initial: const LearnerPreferences(onboardingCompleted: true),
      );
      final recordingFactory = FakeVoiceRecordingServiceFactory();

      await tester.pumpWidget(
        _buildApp(repo, recordingFactory: recordingFactory),
      );
      await tester.pumpAndSettle();

      final editButton = find.text('Edit Study Preferences');
      await tester.ensureVisible(editButton);
      await tester.tap(editButton);
      await tester.pumpAndSettle();

      final consentSwitchFinder = find.byKey(
        const ValueKey<String>('preferences_record_voice_consent'),
      );
      await tester.ensureVisible(consentSwitchFinder);
      await tester.pumpAndSettle();
      expect(tester.widget<SwitchListTile>(consentSwitchFinder).value, isFalse);

      await tester.tap(consentSwitchFinder);
      await tester.pump();
      expect(tester.widget<SwitchListTile>(consentSwitchFinder).value, isTrue);
      await tester.ensureVisible(find.text('Save Preferences'));
      await tester.tap(find.text('Save Preferences'));
      await tester.pumpAndSettle();

      expect(repo.current.recordVoiceConsent, isTrue);
      expect(recordingFactory.instances, isEmpty);

      // Reopen and delete any temporary clips explicitly.
      await tester.ensureVisible(editButton);
      await tester.tap(editButton);
      await tester.pumpAndSettle();
      final deleteRecordingsButton = find.byKey(
        const ValueKey<String>('preferences_delete_temp_recordings'),
      );
      await tester.ensureVisible(deleteRecordingsButton);
      await tester.pumpAndSettle();
      await tester.tap(deleteRecordingsButton);
      await tester.pumpAndSettle();

      expect(
        find.text('Temporary recordings deleted from this device.'),
        findsOneWidget,
      );
      expect(recordingFactory.instances, hasLength(1));
      expect(recordingFactory.instances.first.deleteAllCount, 1);
      expect(recordingFactory.instances.first.disposeCount, 1);

      // Withdrawing consent deletes temporary clips before saving.
      await tester.ensureVisible(consentSwitchFinder);
      await tester.pumpAndSettle();
      await tester.tap(consentSwitchFinder);
      await tester.pump();
      await tester.ensureVisible(find.text('Save Preferences'));
      await tester.tap(find.text('Save Preferences'));
      await tester.pumpAndSettle();

      expect(repo.current.recordVoiceConsent, isFalse);
      expect(recordingFactory.instances, hasLength(2));
      expect(recordingFactory.instances.last.deleteAllCount, 1);
      expect(recordingFactory.instances.last.disposeCount, 1);
    },
  );

  testWidgets(
    'Course Path, Preview Sheet, and Preferences Sheet meet touch target, semantics, dark mode, and 320x568 @ 1.8x checks',
    (WidgetTester tester) async {
      final semanticsHandle = tester.ensureSemantics();
      try {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1.0;
        tester.platformDispatcher.textScaleFactorTestValue = 1.8;
        tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

        final repo = InMemoryLearnerPreferencesRepository(
          initial: const LearnerPreferences(
            onboardingCompleted: true,
            preferNonRecordingMode: true,
            recordVoiceConsent: true,
          ),
        );

        await tester.pumpWidget(_buildApp(repo));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Minimum 48dp touch targets & button semantics
        final primaryButtonSize = tester.getSize(
          find.byType(SmPrimaryButton).first,
        );
        expect(
          primaryButtonSize.height,
          greaterThanOrEqualTo(AppSpacing.minTouchTarget),
        );

        final firstNodeCardFinder = find.byType(PathNodeCard).first;
        await tester.ensureVisible(firstNodeCardFinder);
        expect(
          tester.getSize(firstNodeCardFinder).height,
          greaterThanOrEqualTo(AppSpacing.minTouchTarget),
        );
        final cardSemanticsFinder = find.descendant(
          of: firstNodeCardFinder,
          matching: find.byWidgetPredicate(
            (widget) => widget is Semantics && widget.properties.button == true,
          ),
        );
        expect(cardSemanticsFinder, findsOneWidget);

        // Open lesson preview sheet at 320x568 @ 1.8x in dark mode
        await tester.tap(firstNodeCardFinder);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.tap(find.byTooltip('Close'));
        await tester.pumpAndSettle();

        // Open exam preview sheet at 320x568 @ 1.8x in dark mode
        final weeklyExamFinder = find.text('Week 1 Weekly Exam');
        await tester.ensureVisible(weeklyExamFinder);
        await tester.tap(weeklyExamFinder);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.tap(find.byTooltip('Close'));
        await tester.pumpAndSettle();

        // Open preferences sheet via AppBar action icon at 320x568 @ 1.8x in dark mode
        await tester.tap(find.byTooltip('Edit study preferences'));
        await tester.pumpAndSettle();
        expect(find.text('Study Preferences'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(
          find.byKey(
            const ValueKey<String>('preferences_delete_temp_recordings'),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.tap(find.byTooltip('Close'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      } finally {
        semanticsHandle.dispose();
      }
    },
  );
}
