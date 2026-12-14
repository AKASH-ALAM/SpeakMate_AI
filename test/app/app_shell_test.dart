import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:speakmate_ai/app/app.dart';
import 'package:speakmate_ai/features/lessons/application/lesson_audio_providers.dart';
import 'package:speakmate_ai/features/lessons/application/lesson_providers.dart';
import 'package:speakmate_ai/features/lessons/application/lesson_session_notifier.dart';
import 'package:speakmate_ai/features/lessons/data/local_asset_lesson_repository.dart';
import 'package:speakmate_ai/features/lessons/domain/lesson_models.dart';
import 'package:speakmate_ai/features/onboarding/application/onboarding_providers.dart';
import 'package:speakmate_ai/features/onboarding/data/local_learner_preferences_repository.dart';
import 'package:speakmate_ai/features/onboarding/domain/learner_preferences.dart';

import '../support/fake_lesson_audio_service.dart';

late LessonPack _day1Pack;

ProviderScope _buildOnboardedApp() {
  final repo = InMemoryLearnerPreferencesRepository(
    initial: const LearnerPreferences(onboardingCompleted: true),
  );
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
    'launches SpeakMate on Course tab with A1 path and natural Bangla subtitle',
    (WidgetTester tester) async {
      await tester.pumpWidget(_buildOnboardedApp());
      await tester.pumpAndSettle();

      expect(find.text('SpeakMate'), findsOneWidget);
      expect(find.text('A1 Everyday English Path'), findsOneWidget);
      expect(
        find.text(
          'দৈনন্দিন জীবনে ইংরেজি শোনা ও কথা বলার ৪ সপ্তাহের গাইডেড কোর্স।',
        ),
        findsOneWidget,
      );
      expect(find.text('Daily Lesson Player'), findsNothing);
    },
  );

  testWidgets('switches across all four bottom navigation destinations', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_buildOnboardedApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lesson'));
    await tester.pumpAndSettle();
    expect(find.text('Daily Lesson Player'), findsOneWidget);
    expect(find.text('A1 Everyday English Path'), findsNothing);

    await tester.tap(find.text('AI Tutor'));
    await tester.pumpAndSettle();
    expect(find.text('AI Speaking Tutor'), findsOneWidget);
    expect(find.text('Daily Lesson Player'), findsNothing);

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('Progress & Assessments'), findsOneWidget);
    expect(find.text('AI Speaking Tutor'), findsNothing);

    await tester.tap(find.text('Course'));
    await tester.pumpAndSettle();
    expect(find.text('A1 Everyday English Path'), findsOneWidget);
  });

  testWidgets(
    'renders all four tabs without overflow at 320x568 with 1.8x text scale',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.8;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpWidget(_buildOnboardedApp());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      for (final label in const ['Lesson', 'AI Tutor', 'Progress', 'Course']) {
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    },
  );
}
