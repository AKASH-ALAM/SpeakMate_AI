import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:speakmate_ai/app/theme/app_theme.dart';
import 'package:speakmate_ai/core/voice/platform_voice_recording_service.dart';
import 'package:speakmate_ai/core/voice/voice_recording_service.dart';
import 'package:speakmate_ai/features/lessons/application/lesson_audio_providers.dart';
import 'package:speakmate_ai/features/lessons/application/lesson_providers.dart';
import 'package:speakmate_ai/features/lessons/application/lesson_session_notifier.dart';
import 'package:speakmate_ai/features/lessons/data/local_asset_lesson_repository.dart';
import 'package:speakmate_ai/features/lessons/domain/lesson_audio_service.dart';
import 'package:speakmate_ai/features/lessons/domain/lesson_models.dart';
import 'package:speakmate_ai/features/lessons/presentation/lesson_player_screen.dart';
import 'package:speakmate_ai/features/onboarding/application/onboarding_providers.dart';
import 'package:speakmate_ai/features/onboarding/data/local_learner_preferences_repository.dart';
import 'package:speakmate_ai/features/onboarding/domain/learner_preferences.dart';

import '../../support/fake_lesson_audio_service.dart';
import '../../support/fake_voice_recording_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late LessonPack pack;

  setUpAll(() async {
    pack = await LocalAssetLessonRepository().loadPublishedLesson(
      kStarterLessonId,
    );
  });

  Future<ProviderContainer> pumpPlayer(
    WidgetTester tester, {
    LearnerPreferences preferences = const LearnerPreferences(
      onboardingCompleted: true,
    ),
    ThemeData? theme,
    FakeLessonAudioServiceFactory? audioFactory,
    FakeVoiceRecordingServiceFactory? recordingFactory,
    ValueNotifier<bool>? activityVisible,
  }) async {
    final factory = audioFactory ?? FakeLessonAudioServiceFactory();
    final recording = recordingFactory ?? FakeVoiceRecordingServiceFactory();
    const player = Scaffold(body: LessonPlayerScreen());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          learnerPreferencesRepositoryProvider.overrideWithValue(
            InMemoryLearnerPreferencesRepository(initial: preferences),
          ),
          lessonRepositoryProvider.overrideWithValue(
            InMemoryLessonRepository(<String, LessonPack>{
              kStarterLessonId: pack,
            }),
          ),
          lessonAudioServiceFactoryProvider.overrideWithValue(factory.call),
          voiceRecordingServiceFactoryProvider.overrideWithValue(
            recording.call,
          ),
        ],
        child: MaterialApp(
          theme: theme ?? AppTheme.light(),
          home: activityVisible == null
              ? player
              : ValueListenableBuilder<bool>(
                  valueListenable: activityVisible,
                  builder: (context, isVisible, child) =>
                      TickerMode(enabled: isVisible, child: child!),
                  child: player,
                ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(
      tester.element(find.byType(LessonPlayerScreen)),
    );
  }

  void useTallViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(420, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> tapFinder(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) =>
      tapFinder(tester, find.text(text));

  Future<void> advanceToStep(
    WidgetTester tester,
    ProviderContainer container,
    int targetStepNumber,
  ) async {
    final notifier = container.read(lessonSessionProvider.notifier);
    for (var i = 1; i < targetStepNumber; i++) {
      notifier.advanceToNextStep(pack);
    }
    await tester.pumpAndSettle();
  }

  Future<void> tapWhileRecording(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  testWidgets('shows the Day 1 lesson start and both reference sheets', (
    tester,
  ) async {
    useTallViewport(tester);
    await pumpPlayer(tester);

    expect(find.text('Daily Lesson Player'), findsOneWidget);
    expect(find.text('Hello and Goodbye'), findsOneWidget);
    expect(find.text('Step 1 of 11'), findsOneWidget);
    expect(find.text('Quick Warm-Up'), findsOneWidget);
    expect(find.text("Today's goal"), findsOneWidget);

    await tapFinder(tester, find.widgetWithText(OutlinedButton, 'Vocabulary'));
    expect(find.text('8 terms from Hello and Goodbye'), findsOneWidget);
    expect(find.text('Good morning'), findsWidgets);
    await tester.tap(find.byTooltip('Close Vocabulary'));
    await tester.pumpAndSettle();

    await tapFinder(tester, find.widgetWithText(OutlinedButton, 'Grammar'));
    expect(find.text('Grammar Focus'), findsOneWidget);
    expect(find.text('Worked Examples'), findsOneWidget);
  });

  testWidgets('gives feedback, allows a retry, and advances to step 2', (
    tester,
  ) async {
    useTallViewport(tester);
    await pumpPlayer(tester);

    expect(find.text('Step 1 of 11'), findsOneWidget);

    await tapText(tester, 'Good night!');
    await tapText(tester, 'Check Answer');
    expect(find.text('Not quite — review the clue'), findsOneWidget);
    expect(find.text('Expected answer: Good morning!'), findsOneWidget);

    await tapText(tester, 'Try Again');
    expect(find.text('Not quite — review the clue'), findsNothing);

    await tapText(tester, 'Good morning!');
    await tapText(tester, 'Check Answer');
    expect(find.text('Nicely done!'), findsOneWidget);

    await tapText(tester, 'Next Step');
    expect(find.text('Step 2 of 11'), findsOneWidget);
    expect(find.text('Listen for Meaning'), findsOneWidget);
    expect(
      find.textContaining('Transcript hidden until you answer'),
      findsOneWidget,
    );
  });

  testWidgets('plays, pauses, replays, seeks, and changes audio speed', (
    tester,
  ) async {
    useTallViewport(tester);
    final audioFactory = FakeLessonAudioServiceFactory();
    final container = await pumpPlayer(tester, audioFactory: audioFactory);
    final notifier = container.read(lessonSessionProvider.notifier);

    notifier.advanceToNextStep(pack);
    await tester.pumpAndSettle();

    final service = audioFactory.latest;
    expect(service.lastAssetKey, 'audio/en/a1/w1_d1/dialogue_main.mp3');
    expect(find.text('Listening clip'), findsOneWidget);
    expect(find.text('0:12'), findsOneWidget);

    await tapText(tester, 'Play');
    expect(service.playCount, 1);
    expect(find.text('Pause'), findsOneWidget);

    await tapText(tester, 'Pause');
    expect(service.pauseCount, 1);
    expect(find.text('Play'), findsOneWidget);

    await tapText(tester, 'Replay');
    expect(service.replayCount, 1);

    await tapText(tester, 'Slow 0.75×');
    expect(service.speeds, contains(0.75));

    final sliderRect = tester.getRect(find.byType(Slider));
    await tester.tapAt(
      Offset(sliderRect.left + sliderRect.width * 0.75, sliderRect.center.dy),
    );
    await tester.pumpAndSettle();
    expect(service.seeks, isNotEmpty);
    expect(service.seeks.last.inMilliseconds, greaterThan(5000));
  });

  testWidgets('guides the learner through main-idea and detail questions', (
    tester,
  ) async {
    useTallViewport(tester);
    final container = await pumpPlayer(tester);
    final notifier = container.read(lessonSessionProvider.notifier);
    final listening = pack.steps[1];

    notifier.advanceToNextStep(pack);
    await tester.pumpAndSettle();

    expect(find.text('Question 1 of 3 • Main idea'), findsOneWidget);

    await tapText(tester, listening.options[listening.correctOptionIndex!]);
    await tapText(tester, 'Check Answer');
    expect(find.text('Nicely done!'), findsOneWidget);
    expect(
      find.text(
        'Transcript hidden until you answer all 3 listening questions. '
        'Replay the clip as needed.',
      ),
      findsOneWidget,
    );
    await tapText(tester, 'Next Question');

    final firstDetail = listening.detailQuestions[0];
    expect(find.text('Question 2 of 3 • Detail'), findsOneWidget);
    expect(find.text(firstDetail.promptEn), findsOneWidget);

    final wrongIndex =
        (firstDetail.correctOptionIndex + 1) % firstDetail.options.length;
    await tapText(tester, firstDetail.options[wrongIndex]);
    await tapText(tester, 'Check Answer');
    expect(find.text('Not quite — listen again'), findsOneWidget);
    expect(
      find.text('Expected answer: ${firstDetail.correctOptionText}'),
      findsOneWidget,
    );

    await tapText(tester, 'Try Again');
    await tapText(tester, firstDetail.correctOptionText);
    await tapText(tester, 'Check Answer');
    expect(find.text('Nicely done!'), findsOneWidget);
    expect(
      find.textContaining('Transcript hidden until you answer all 3'),
      findsOneWidget,
    );
    await tapText(tester, 'Next Question');

    final secondDetail = listening.detailQuestions[1];
    expect(find.text('Question 3 of 3 • Detail'), findsOneWidget);
    expect(find.text(secondDetail.promptEn), findsOneWidget);

    await tapText(tester, secondDetail.correctOptionText);
    await tapText(tester, 'Check Answer');
    expect(find.text('Nicely done!'), findsOneWidget);
    expect(find.text('Transcript (English)'), findsOneWidget);
    expect(find.text('Next Step'), findsOneWidget);

    await tapText(tester, 'Next Step');
    expect(find.text('Step 3 of 11'), findsOneWidget);
  });

  testWidgets('guides the learner through dictation and gap-fill items', (
    tester,
  ) async {
    useTallViewport(tester);
    final container = await pumpPlayer(tester);
    final notifier = container.read(lessonSessionProvider.notifier);

    notifier.advanceToNextStep(pack);
    notifier.advanceToNextStep(pack);
    await tester.pumpAndSettle();

    expect(find.text('Step 3 of 11'), findsOneWidget);
    expect(
      find.text(
        'Transcript hidden until you complete all 2 dictation checks. '
        'Replay the clip as needed.',
      ),
      findsOneWidget,
    );
    expect(find.text('Dictation 1 of 2'), findsOneWidget);
    final firstItem = pack.steps[2].dictationItems[0];
    expect(find.text(firstItem.promptEn), findsOneWidget);

    await tester.enterText(
      find.byKey(ValueKey<String>('text_input_a1_w1_d1_s03_${firstItem.id}')),
      'I am fine',
    );
    await tester.pump();
    await tapText(tester, 'Check Answer');
    expect(find.text('Almost there — check the exact wording'), findsOneWidget);
    expect(
      find.text('Expected answer: ${firstItem.canonicalAnswer}'),
      findsOneWidget,
    );

    await tapText(tester, 'Try Again');
    await tester.enterText(
      find.byKey(ValueKey<String>('text_input_a1_w1_d1_s03_${firstItem.id}')),
      'I am fine, thank you',
    );
    await tester.pump();
    await tapText(tester, 'Check Answer');
    expect(find.text('Nicely done!'), findsOneWidget);
    expect(
      find.textContaining('Transcript hidden until you complete all 2'),
      findsOneWidget,
    );
    await tapText(tester, 'Next Item');

    final secondItem = pack.steps[2].dictationItems[1];
    expect(find.text('Gap-fill 2 of 2'), findsOneWidget);
    expect(find.text(secondItem.promptEn), findsOneWidget);

    await tester.enterText(
      find.byKey(ValueKey<String>('text_input_a1_w1_d1_s03_${secondItem.id}')),
      'nice to meet you.',
    );
    await tester.pump();
    await tapText(tester, 'Check Answer');
    expect(find.text('Nicely done!'), findsOneWidget);
    expect(find.text('Transcript (English)'), findsOneWidget);
    expect(find.text('Next Step'), findsOneWidget);

    await tapText(tester, 'Next Step');
    expect(find.text('Step 4 of 11'), findsOneWidget);
  });

  testWidgets(
    'guides the learner through target-sound and minimal-pair checks',
    (tester) async {
      useTallViewport(tester);
      final container = await pumpPlayer(tester);
      final notifier = container.read(lessonSessionProvider.notifier);
      final pronunciation = pack.steps[4];

      for (var i = 0; i < 4; i++) {
        notifier.advanceToNextStep(pack);
      }
      await tester.pumpAndSettle();

      expect(find.text('Step 5 of 11'), findsOneWidget);
      expect(find.text('Target sound 1 of 3'), findsOneWidget);
      expect(find.text('Sound focus: /f/'), findsOneWidget);
      expect(
        find.text(
          'Transcript hidden until you complete all 3 pronunciation checks. '
          'Replay the clip as needed.',
        ),
        findsOneWidget,
      );
      final firstItem = pronunciation.pronunciationItems[0];
      expect(find.text(firstItem.promptEn), findsOneWidget);

      await tapText(tester, firstItem.correctOptionText);
      await tapText(tester, 'Check Answer');
      expect(find.text('Nicely done!'), findsOneWidget);
      expect(
        find.textContaining(
          'Transcript hidden until you complete all 3 pronunciation',
        ),
        findsOneWidget,
      );
      await tapText(tester, 'Next Item');

      final minimalPair = pronunciation.pronunciationItems[1];
      expect(find.text('Minimal pair 2 of 3'), findsOneWidget);
      expect(find.text('Sound focus: /f/ vs /p/'), findsOneWidget);
      expect(find.text(minimalPair.promptEn), findsOneWidget);
      expect(find.text('Meaning difference'), findsOneWidget);
      expect(find.text(minimalPair.meaningDifferenceEn!), findsOneWidget);
      expect(find.text(minimalPair.meaningDifferenceBn!), findsOneWidget);

      final wrongWord =
          minimalPair.options[(minimalPair.correctOptionIndex + 1) %
              minimalPair.options.length];
      await tapText(tester, wrongWord);
      await tapText(tester, 'Check Answer');
      expect(
        find.text('Not quite — listen for the sound contrast'),
        findsOneWidget,
      );
      expect(
        find.text('Expected answer: ${minimalPair.correctOptionText}'),
        findsOneWidget,
      );
      await tapText(tester, 'Try Again');
      await tapText(tester, minimalPair.correctOptionText);
      await tapText(tester, 'Check Answer');
      expect(find.text('Nicely done!'), findsOneWidget);
      expect(
        find.textContaining(
          'Transcript hidden until you complete all 3 pronunciation',
        ),
        findsOneWidget,
      );
      await tapText(tester, 'Next Item');

      final lastItem = pronunciation.pronunciationItems[2];
      expect(find.text('Target sound 3 of 3'), findsOneWidget);
      expect(find.text(lastItem.promptEn), findsOneWidget);
      await tapText(tester, lastItem.correctOptionText);
      await tapText(tester, 'Check Answer');
      expect(find.text('Nicely done!'), findsOneWidget);
      expect(find.text('Transcript (English)'), findsOneWidget);
      await tapText(tester, 'Next Step');
      expect(find.text('Step 6 of 11'), findsOneWidget);
    },
  );

  testWidgets('shows the loading state until the clip is ready', (
    tester,
  ) async {
    useTallViewport(tester);
    final audioFactory = FakeLessonAudioServiceFactory(
      create: () => FakeLessonAudioService(autoReadyOnLoad: false),
    );
    final container = await pumpPlayer(tester, audioFactory: audioFactory);
    final notifier = container.read(lessonSessionProvider.notifier);

    notifier.advanceToNextStep(pack);
    await tester.pump();
    await tester.pump();

    expect(find.text('Loading audio…'), findsOneWidget);

    audioFactory.latest.emit(
      const LessonAudioState(
        status: LessonAudioPlaybackStatus.paused,
        duration: Duration(seconds: 7),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Loading audio…'), findsNothing);
    expect(find.text('Play'), findsOneWidget);
  });

  testWidgets('shows an audio error and retries the load', (tester) async {
    useTallViewport(tester);
    final audioFactory = FakeLessonAudioServiceFactory(
      create: () => FakeLessonAudioService()..failLoad = true,
    );
    final container = await pumpPlayer(tester, audioFactory: audioFactory);
    final notifier = container.read(lessonSessionProvider.notifier);

    notifier.advanceToNextStep(pack);
    await tester.pumpAndSettle();

    final service = audioFactory.latest;
    expect(
      find.text('Audio could not be loaded. Please try again.'),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsOneWidget);

    service.failLoad = false;
    await tapText(tester, 'Retry');

    expect(service.loadCount, 2);
    expect(
      find.text('Audio could not be loaded. Please try again.'),
      findsNothing,
    );
    expect(find.text('Play'), findsOneWidget);
  });

  testWidgets(
    'guides tongue twister rounds from slow clarity to natural speed',
    (tester) async {
      useTallViewport(tester);
      final container = await pumpPlayer(tester);
      final notifier = container.read(lessonSessionProvider.notifier);
      final twister = pack.steps[5];

      for (var i = 0; i < 5; i++) {
        notifier.advanceToNextStep(pack);
      }
      await tester.pumpAndSettle();

      expect(find.text('Step 6 of 11'), findsOneWidget);
      expect(find.text('Round 1 of 2'), findsOneWidget);
      expect(find.text(twister.speakingStages[0].titleEn), findsOneWidget);
      expect(
        find.text(twister.speakingStages[0].instructionEn),
        findsOneWidget,
      );
      expect(find.text(twister.speakingStages[0].focusEn!), findsOneWidget);
      expect(find.text('I said the line slowly and clearly'), findsOneWidget);
      expect(find.text('Next Round'), findsOneWidget);
      expect(find.text('Check Answer'), findsNothing);
      expect(
        find.text('Practise this stage, then tick the box to continue.'),
        findsOneWidget,
      );

      await tapText(tester, 'I said the line slowly and clearly');
      await tapText(tester, 'Next Round');

      expect(find.text('Round 2 of 2'), findsOneWidget);
      expect(find.text(twister.speakingStages[1].titleEn), findsOneWidget);
      expect(find.text(twister.speakingStages[1].focusEn!), findsOneWidget);
      expect(find.text('I said the line at a natural speed'), findsOneWidget);
      expect(find.text('Next Round'), findsNothing);
      expect(find.text('Check Answer'), findsOneWidget);

      await tapText(tester, 'I said the line at a natural speed');
      await tapText(tester, 'Check Answer');

      expect(find.text('Speaking practice logged'), findsOneWidget);
      expect(find.textContaining('Great clarity practice!'), findsOneWidget);
      await tapText(tester, 'Next Step');
      expect(find.text('Step 7 of 11'), findsOneWidget);
    },
  );

  testWidgets(
    'guides shadowing from listening through chunks to shadowing along',
    (tester) async {
      useTallViewport(tester);
      final container = await pumpPlayer(tester);
      final notifier = container.read(lessonSessionProvider.notifier);
      final shadowing = pack.steps[6];

      for (var i = 0; i < 6; i++) {
        notifier.advanceToNextStep(pack);
      }
      await tester.pumpAndSettle();

      expect(find.text('Step 7 of 11'), findsOneWidget);
      expect(find.text('Stage 1 of 3'), findsOneWidget);
      expect(find.text(shadowing.speakingStages[0].titleEn), findsOneWidget);
      expect(
        find.text('I listened and understood the exchange'),
        findsOneWidget,
      );
      expect(find.text('Next Stage'), findsOneWidget);
      expect(find.text('Transcript (English)'), findsOneWidget);

      await tapText(tester, 'I listened and understood the exchange');
      await tapText(tester, 'Next Stage');

      expect(find.text('Stage 2 of 3'), findsOneWidget);
      expect(find.text('Chunk 1 of 3'), findsOneWidget);
      expect(find.text(shadowing.practiceChunks[0]), findsOneWidget);
      expect(find.text('I said this chunk aloud'), findsOneWidget);
      expect(find.text('Next Chunk'), findsOneWidget);

      await tapText(tester, 'I said this chunk aloud');
      await tapText(tester, 'Next Chunk');
      expect(find.text('Chunk 2 of 3'), findsOneWidget);
      expect(find.text(shadowing.practiceChunks[1]), findsOneWidget);
      expect(find.text('I said this chunk aloud'), findsOneWidget);

      await tapText(tester, 'I said this chunk aloud');
      await tapText(tester, 'Next Chunk');
      expect(find.text('Chunk 3 of 3'), findsOneWidget);
      expect(find.text(shadowing.practiceChunks[2]), findsOneWidget);
      expect(find.text('Next Chunk'), findsNothing);
      expect(find.text('Next Stage'), findsOneWidget);

      await tapText(tester, 'I said this chunk aloud');
      await tapText(tester, 'Next Stage');

      expect(find.text('Stage 3 of 3'), findsOneWidget);
      expect(find.text(shadowing.speakingStages[2].titleEn), findsOneWidget);
      expect(find.text('I shadowed the model'), findsOneWidget);
      expect(find.text('Check Answer'), findsOneWidget);

      await tapText(tester, 'I shadowed the model');
      await tapText(tester, 'Check Answer');

      expect(find.text('Speaking practice logged'), findsOneWidget);
      expect(find.textContaining('Nice rhythm!'), findsOneWidget);
    },
  );

  testWidgets(
    'keeps recording off by default and leaves self-check first-class',
    (tester) async {
      useTallViewport(tester);
      final recordingFactory = FakeVoiceRecordingServiceFactory();
      final container = await pumpPlayer(
        tester,
        recordingFactory: recordingFactory,
      );
      await advanceToStep(tester, container, 6);

      expect(find.text('Step 6 of 11'), findsOneWidget);
      expect(find.text('Optional voice playback'), findsNothing);
      expect(
        find.byKey(const ValueKey<String>('voice_recorder_start')),
        findsNothing,
      );
      expect(
        find.text(
          'Self-check only. No voice recording is on for this activity.',
        ),
        findsOneWidget,
      );
      expect(recordingFactory.instances, isEmpty);

      await tapText(tester, 'I said the line slowly and clearly');
      expect(
        container.read(lessonSessionProvider).completedSpeakingAloud,
        isTrue,
      );
      expect(recordingFactory.instances, isEmpty);
    },
  );

  testWidgets(
    'requests microphone permission only when Start Recording is tapped',
    (tester) async {
      useTallViewport(tester);
      final recordingFactory = FakeVoiceRecordingServiceFactory(
        create: () => FakeVoiceRecordingService(
          permission: VoiceRecordingPermissionStatus.denied,
          requestedPermission: VoiceRecordingPermissionStatus.granted,
        ),
      );
      final container = await pumpPlayer(
        tester,
        preferences: const LearnerPreferences(
          onboardingCompleted: true,
          recordVoiceConsent: true,
        ),
        recordingFactory: recordingFactory,
      );
      await advanceToStep(tester, container, 9);

      expect(find.text('Optional voice playback'), findsOneWidget);
      final recorder = recordingFactory.latest;
      expect(recorder.hasPermissionCount, 0);
      expect(recorder.requestPermissionCount, 0);
      expect(recorder.startCount, 0);

      await tapFinder(
        tester,
        find.byKey(const ValueKey<String>('voice_recorder_start')),
      );
      expect(recorder.hasPermissionCount, 1);
      expect(recorder.requestPermissionCount, 1);
      expect(recorder.startCount, 1);
      expect(recorder.isRecording, isTrue);
      expect(find.textContaining('Recording…'), findsOneWidget);

      await tapWhileRecording(
        tester,
        find.byKey(const ValueKey<String>('voice_recorder_cancel')),
      );
      await tester.pumpAndSettle();
      expect(recorder.isRecording, isFalse);
      expect(find.text('Recording discarded.'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('voice_recorder_start')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'explains denied microphone permission and preserves self-check',
    (tester) async {
      useTallViewport(tester);
      final recordingFactory = FakeVoiceRecordingServiceFactory(
        create: () => FakeVoiceRecordingService(
          permission: VoiceRecordingPermissionStatus.denied,
          requestedPermission: VoiceRecordingPermissionStatus.denied,
        ),
      );
      final container = await pumpPlayer(
        tester,
        preferences: const LearnerPreferences(
          onboardingCompleted: true,
          recordVoiceConsent: true,
        ),
        recordingFactory: recordingFactory,
      );
      await advanceToStep(tester, container, 9);

      await tapFinder(
        tester,
        find.byKey(const ValueKey<String>('voice_recorder_start')),
      );
      final recorder = recordingFactory.latest;
      expect(recorder.requestPermissionCount, 1);
      expect(recorder.startCount, 0);
      expect(
        find.textContaining('Microphone permission was denied.'),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('voice_recorder_start')),
        findsOneWidget,
      );
      expect(
        find.textContaining('self-check and non-recording alternative'),
        findsOneWidget,
      );

      await tapText(tester, 'I said this aloud');
      expect(
        container.read(lessonSessionProvider).completedSpeakingAloud,
        isTrue,
      );
    },
  );

  testWidgets('explains blocked microphone permission with Settings guidance', (
    tester,
  ) async {
    useTallViewport(tester);
    final recordingFactory = FakeVoiceRecordingServiceFactory(
      create: () => FakeVoiceRecordingService(
        permission: VoiceRecordingPermissionStatus.denied,
        requestedPermission: VoiceRecordingPermissionStatus.permanentlyDenied,
      ),
    );
    final container = await pumpPlayer(
      tester,
      preferences: const LearnerPreferences(
        onboardingCompleted: true,
        recordVoiceConsent: true,
      ),
      recordingFactory: recordingFactory,
    );
    await advanceToStep(tester, container, 9);

    await tapFinder(
      tester,
      find.byKey(const ValueKey<String>('voice_recorder_start')),
    );

    expect(
      find.textContaining('Microphone access is blocked on this device.'),
      findsOneWidget,
    );
    expect(find.textContaining('device Settings'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('voice_recorder_start')),
      findsOneWidget,
    );
  });

  testWidgets(
    'records, plays back, re-records, and deletes one temporary clip',
    (tester) async {
      useTallViewport(tester);
      final recordingFactory = FakeVoiceRecordingServiceFactory();
      final audioFactory = FakeLessonAudioServiceFactory();
      final container = await pumpPlayer(
        tester,
        preferences: const LearnerPreferences(
          onboardingCompleted: true,
          recordVoiceConsent: true,
        ),
        recordingFactory: recordingFactory,
        audioFactory: audioFactory,
      );
      await advanceToStep(tester, container, 9);

      final recorder = recordingFactory.latest;
      final playback = audioFactory.latest;
      expect(recorder.hasPermissionCount, 0);
      expect(recorder.requestPermissionCount, 0);

      await tapFinder(
        tester,
        find.byKey(const ValueKey<String>('voice_recorder_start')),
      );
      expect(recorder.hasPermissionCount, 1);
      expect(recorder.requestPermissionCount, 0);
      expect(recorder.startCount, 1);
      expect(find.text('Recording… 0:00 / 0:20'), findsOneWidget);

      await tester.pump(const Duration(seconds: 3));
      expect(find.text('Recording… 0:03 / 0:20'), findsOneWidget);

      await tapWhileRecording(
        tester,
        find.byKey(const ValueKey<String>('voice_recorder_stop')),
      );
      await tester.pumpAndSettle();
      expect(recorder.stopCount, 1);
      expect(find.text('Temporary clip ready • 0:03'), findsOneWidget);
      expect(playback.fileLoadCount, 1);
      expect(playback.lastFilePath, '/tmp/speakmate_voice_temp.m4a');
      expect(playback.loadCount, 0);

      await tapFinder(
        tester,
        find.byKey(const ValueKey<String>('voice_recorder_play')),
      );
      expect(playback.playCount, 1);
      expect(find.text('Pause'), findsOneWidget);

      await tapFinder(tester, find.text('Pause'));
      expect(playback.playCount, 1);
      expect(find.text('Play'), findsOneWidget);

      await tapFinder(
        tester,
        find.byKey(const ValueKey<String>('voice_recorder_play')),
      );
      playback.emit(
        playback.state.copyWith(status: LessonAudioPlaybackStatus.completed),
      );
      await tester.pumpAndSettle();
      expect(find.text('Play Again'), findsOneWidget);
      await tapFinder(tester, find.text('Play Again'));
      expect(playback.replayCount, 1);
      expect(find.text('Pause'), findsOneWidget);

      await tapWhileRecording(
        tester,
        find.byKey(const ValueKey<String>('voice_recorder_record_again')),
      );
      expect(recorder.startCount, 2);
      expect(recorder.isRecording, isTrue);
      expect(find.textContaining('Recording…'), findsOneWidget);

      await tapWhileRecording(
        tester,
        find.byKey(const ValueKey<String>('voice_recorder_stop')),
      );
      await tester.pumpAndSettle();
      expect(recorder.stopCount, 2);
      expect(playback.fileLoadCount, 2);

      await tapFinder(
        tester,
        find.byKey(const ValueKey<String>('voice_recorder_delete')),
      );
      expect(find.text('Temporary clip deleted.'), findsOneWidget);
      expect(recorder.isRecording, isFalse);
      expect(recorder.discardCount, greaterThanOrEqualTo(3));
      expect(
        find.byKey(const ValueKey<String>('voice_recorder_start')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'hides recorder on the shadowing listen stage and deletes clips on stage and step changes',
    (tester) async {
      useTallViewport(tester);
      final recordingFactory = FakeVoiceRecordingServiceFactory();
      final container = await pumpPlayer(
        tester,
        preferences: const LearnerPreferences(
          onboardingCompleted: true,
          recordVoiceConsent: true,
        ),
        recordingFactory: recordingFactory,
      );
      await advanceToStep(tester, container, 7);

      expect(find.text('Stage 1 of 3'), findsOneWidget);
      expect(find.text('Optional voice playback'), findsNothing);
      expect(
        find.text(
          'Self-check only. No voice recording is on for this activity.',
        ),
        findsOneWidget,
      );
      expect(recordingFactory.instances, isEmpty);

      await tapText(tester, 'I listened and understood the exchange');
      await tapText(tester, 'Next Stage');
      expect(find.text('Chunk 1 of 3'), findsOneWidget);
      expect(find.text('Optional voice playback'), findsOneWidget);
      expect(recordingFactory.instances, hasLength(1));
      final firstRecorder = recordingFactory.instances.first;

      await tapFinder(
        tester,
        find.byKey(const ValueKey<String>('voice_recorder_start')),
      );
      await tapWhileRecording(
        tester,
        find.byKey(const ValueKey<String>('voice_recorder_stop')),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Temporary clip ready'), findsOneWidget);

      await tapText(tester, 'I said this chunk aloud');
      await tapText(tester, 'Next Chunk');

      expect(find.text('Chunk 2 of 3'), findsOneWidget);
      expect(recordingFactory.instances, hasLength(2));
      expect(firstRecorder.disposed, isTrue);
      expect(firstRecorder.disposeCount, 1);
      expect(firstRecorder.discardCount, greaterThanOrEqualTo(2));

      await tapFinder(
        tester,
        find.byKey(const ValueKey<String>('voice_recorder_start')),
      );
      final secondRecorder = recordingFactory.instances.last;
      expect(secondRecorder.isRecording, isTrue);

      container.read(lessonSessionProvider.notifier).advanceToNextStep(pack);
      await tester.pumpAndSettle();

      expect(find.text('Step 8 of 11'), findsOneWidget);
      expect(find.text('Optional voice playback'), findsNothing);
      expect(secondRecorder.disposed, isTrue);
      expect(secondRecorder.disposeCount, 1);
      expect(secondRecorder.isRecording, isFalse);
    },
  );

  testWidgets(
    'discards a temporary recording when the app backgrounds and on tab switch',
    (tester) async {
      useTallViewport(tester);
      final activityVisible = ValueNotifier<bool>(true);
      addTearDown(activityVisible.dispose);
      final recordingFactory = FakeVoiceRecordingServiceFactory();
      final container = await pumpPlayer(
        tester,
        preferences: const LearnerPreferences(
          onboardingCompleted: true,
          recordVoiceConsent: true,
        ),
        recordingFactory: recordingFactory,
        activityVisible: activityVisible,
      );
      await advanceToStep(tester, container, 9);

      final recorder = recordingFactory.latest;
      await tapFinder(
        tester,
        find.byKey(const ValueKey<String>('voice_recorder_start')),
      );
      expect(recorder.isRecording, isTrue);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      await tester.pumpAndSettle();
      expect(recorder.isRecording, isFalse);
      expect(recorder.discardCount, greaterThanOrEqualTo(1));

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Temporary recording was discarded when the app left the '
          'foreground.',
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('voice_recorder_start')),
        findsOneWidget,
      );

      await tapFinder(
        tester,
        find.byKey(const ValueKey<String>('voice_recorder_start')),
      );
      expect(recorder.isRecording, isTrue);

      activityVisible.value = false;
      await tester.pumpAndSettle();
      expect(recorder.isRecording, isFalse);
      expect(
        find.text(
          'Temporary recording was discarded when you left the activity.',
        ),
        findsOneWidget,
      );

      activityVisible.value = true;
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('voice_recorder_start')),
        findsOneWidget,
      );
    },
  );

  testWidgets('auto-stops a temporary recording at the 20-second limit', (
    tester,
  ) async {
    useTallViewport(tester);
    final recordingFactory = FakeVoiceRecordingServiceFactory();
    final container = await pumpPlayer(
      tester,
      preferences: const LearnerPreferences(
        onboardingCompleted: true,
        recordVoiceConsent: true,
      ),
      recordingFactory: recordingFactory,
    );
    await advanceToStep(tester, container, 9);

    await tapFinder(
      tester,
      find.byKey(const ValueKey<String>('voice_recorder_start')),
    );
    await tester.pump(const Duration(seconds: 20));
    await tester.pumpAndSettle();

    final recorder = recordingFactory.latest;
    expect(recorder.stopCount, 1);
    expect(recorder.isRecording, isFalse);
    expect(
      find.text('Stopped automatically at the 20-second limit.'),
      findsOneWidget,
    );
    expect(find.text('Temporary clip ready • 0:03'), findsOneWidget);
  });

  testWidgets(
    'shows friendly unsupported, start-error, and playback-error states',
    (tester) async {
      useTallViewport(tester);
      final unsupportedFactory = FakeVoiceRecordingServiceFactory(
        create: () => FakeVoiceRecordingService(
          supported: false,
          permission: VoiceRecordingPermissionStatus.unsupported,
          requestedPermission: VoiceRecordingPermissionStatus.unsupported,
        ),
      );
      final unsupportedContainer = await pumpPlayer(
        tester,
        preferences: const LearnerPreferences(
          onboardingCompleted: true,
          recordVoiceConsent: true,
        ),
        recordingFactory: unsupportedFactory,
      );
      await advanceToStep(tester, unsupportedContainer, 9);

      expect(
        find.text(
          'Voice recording is not available on this device or browser. You can '
          'keep using the self-check below.',
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('voice_recorder_start')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey<String>('speaking_confirm_a1_w1_d1_s09')),
        findsOneWidget,
      );

      // Fresh widget tree for start and playback error recovery.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      final recordingFactory = FakeVoiceRecordingServiceFactory(
        create: () => FakeVoiceRecordingService()..failStart = true,
      );
      final audioFactory = FakeLessonAudioServiceFactory();
      final container = await pumpPlayer(
        tester,
        preferences: const LearnerPreferences(
          onboardingCompleted: true,
          recordVoiceConsent: true,
        ),
        recordingFactory: recordingFactory,
        audioFactory: audioFactory,
      );
      await advanceToStep(tester, container, 9);

      await tapFinder(
        tester,
        find.byKey(const ValueKey<String>('voice_recorder_start')),
      );
      expect(
        find.text('Recording could not start. Please try again.'),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('voice_recorder_start')),
        findsOneWidget,
      );

      final recorder = recordingFactory.latest;
      recorder.failStart = false;
      await tapFinder(
        tester,
        find.byKey(const ValueKey<String>('voice_recorder_start')),
      );
      expect(recorder.isRecording, isTrue);

      final playback = audioFactory.latest;
      playback.failLoad = true;
      await tapWhileRecording(
        tester,
        find.byKey(const ValueKey<String>('voice_recorder_stop')),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Could not play the temporary clip. Please try again.'),
        findsOneWidget,
      );
      expect(find.text('Retry Playback'), findsOneWidget);

      playback.failLoad = false;
      await tapFinder(tester, find.text('Retry Playback'));
      expect(playback.fileLoadCount, 2);
      expect(
        find.text('Could not play the temporary clip. Please try again.'),
        findsNothing,
      );
      expect(
        tester
            .widget<ButtonStyleButton>(
              find.byKey(const ValueKey<String>('voice_recorder_play')),
            )
            .onPressed,
        isNotNull,
      );

      // A failed stop discards the broken clip and returns to idle.
      await tapFinder(
        tester,
        find.byKey(const ValueKey<String>('voice_recorder_record_again')),
      );
      expect(recorder.isRecording, isTrue);
      recorder.failStop = true;
      await tapWhileRecording(
        tester,
        find.byKey(const ValueKey<String>('voice_recorder_stop')),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Recording could not be saved. Please try again.'),
        findsOneWidget,
      );
      expect(recorder.isRecording, isFalse);
      expect(
        find.byKey(const ValueKey<String>('voice_recorder_start')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'hides and discards the recorder when the non-recording alternative is enabled',
    (tester) async {
      useTallViewport(tester);
      final recordingFactory = FakeVoiceRecordingServiceFactory();
      final container = await pumpPlayer(
        tester,
        preferences: const LearnerPreferences(
          onboardingCompleted: true,
          recordVoiceConsent: true,
        ),
        recordingFactory: recordingFactory,
      );
      await advanceToStep(tester, container, 6);

      expect(find.text('Optional voice playback'), findsOneWidget);
      await tapFinder(
        tester,
        find.byKey(const ValueKey<String>('voice_recorder_start')),
      );
      final recorder = recordingFactory.latest;
      expect(recorder.isRecording, isTrue);

      await tapText(tester, 'Use the non-recording alternative');
      await tester.pumpAndSettle();

      expect(find.text('Optional voice playback'), findsNothing);
      expect(recorder.isRecording, isFalse);
      expect(recorder.disposed, isTrue);
      expect(
        find.byKey(const ValueKey<String>('fallback_option_a1_w1_d1_s06_1')),
        findsOneWidget,
      );

      // Turning the alternative off mounts a fresh recorder.
      await tapText(tester, 'Use the non-recording alternative');
      await tester.pumpAndSettle();
      expect(find.text('Optional voice playback'), findsOneWidget);
      expect(recordingFactory.instances, hasLength(2));
    },
  );

  testWidgets('supports the non-recording speaking alternative', (
    tester,
  ) async {
    useTallViewport(tester);
    final container = await pumpPlayer(tester);
    final notifier = container.read(lessonSessionProvider.notifier);

    for (var i = 0; i < 5; i++) {
      notifier.advanceToNextStep(pack);
    }
    await tester.pumpAndSettle();

    expect(find.text('Step 6 of 11'), findsOneWidget);
    expect(find.text('Use the non-recording alternative'), findsOneWidget);

    await tapText(tester, 'Use the non-recording alternative');
    await tapFinder(
      tester,
      find.byKey(const ValueKey<String>('fallback_option_a1_w1_d1_s06_1')),
    );
    await tapText(tester, 'Check Answer');

    expect(find.text('Nicely done!'), findsOneWidget);
  });

  testWidgets('builds a sentence from the word bank in the chosen order', (
    tester,
  ) async {
    useTallViewport(tester);
    final container = await pumpPlayer(tester);
    final notifier = container.read(lessonSessionProvider.notifier);

    for (var i = 0; i < 7; i++) {
      notifier.advanceToNextStep(pack);
    }
    await tester.pumpAndSettle();

    expect(find.text('Step 8 of 11'), findsOneWidget);
    expect(find.text('Sentence Building'), findsOneWidget);

    for (final index in const <int>[1, 3, 4, 0, 2]) {
      await tapFinder(
        tester,
        find.byKey(ValueKey<String>('word_bank_a1_w1_d1_s08_$index')),
      );
    }
    await tapText(tester, 'Check Answer');

    expect(find.text('Nicely done!'), findsOneWidget);
  });

  testWidgets('shows and dismisses the course preview notice', (tester) async {
    useTallViewport(tester);
    final container = await pumpPlayer(tester);
    final notifier = container.read(lessonSessionProvider.notifier);

    notifier.openLessonFromCourseNode('a1_w1_d3');
    await tester.pumpAndSettle();

    expect(find.text('Course preview note'), findsOneWidget);
    expect(find.textContaining('You opened Week 1, Day 3'), findsOneWidget);

    await tapText(tester, 'Got it');
    expect(find.text('Course preview note'), findsNothing);
  });

  testWidgets('completes all activities and restarts from the summary', (
    tester,
  ) async {
    useTallViewport(tester);
    final container = await pumpPlayer(tester);
    final notifier = container.read(lessonSessionProvider.notifier);

    for (final step in pack.steps) {
      if (step.interactionType != ExerciseInteractionType.summaryReview) {
        submitCorrectAnswer(notifier, step);
      }
      notifier.advanceToNextStep(pack);
    }
    await tester.pumpAndSettle();

    expect(find.text('Lesson complete!'), findsOneWidget);
    expect(find.text('10 / 10 activities'), findsOneWidget);
    expect(find.text('11 steps'), findsOneWidget);
    expect(find.text('Nothing flagged'), findsOneWidget);
    expect(find.text('Key takeaways'), findsOneWidget);

    notifier.openLessonFromCourseNode('a1_w1_d3');
    await tester.pumpAndSettle();
    expect(find.text('Lesson complete!'), findsOneWidget);
    expect(find.text('Course preview note'), findsOneWidget);
    await tapText(tester, 'Got it');
    expect(find.text('Course preview note'), findsNothing);

    await tapText(tester, 'Practice Again');
    expect(find.text('Step 1 of 11'), findsOneWidget);
    expect(find.text('Lesson complete!'), findsNothing);
  });

  testWidgets('renders and answers at 320x568 with 1.8x text in dark mode', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.8;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpPlayer(tester, theme: AppTheme.dark());

    expect(find.text('Daily Lesson Player'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(LessonPlayerScreen)),
    );
    final notifier = container.read(lessonSessionProvider.notifier);

    for (var index = 0; index < pack.steps.length; index++) {
      final step = pack.steps[index];
      expect(find.text('Step ${index + 1} of 11'), findsOneWidget);
      expect(tester.takeException(), isNull);
      if (step.interactionType != ExerciseInteractionType.summaryReview) {
        submitCorrectAnswer(notifier, step);
      }
      notifier.advanceToNextStep(pack);
      await tester.pumpAndSettle();
    }

    expect(find.text('Lesson complete!'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tapText(tester, 'Practice Again');
    await tester.pumpAndSettle();
    expect(find.text('Step 1 of 11'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tapText(tester, 'Good morning!');
    await tapText(tester, 'Check Answer');

    expect(find.text('Nicely done!'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'renders and operates the recorder at 320x568 with 1.8x text in dark mode',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.8;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final container = await pumpPlayer(
        tester,
        theme: AppTheme.dark(),
        preferences: const LearnerPreferences(
          onboardingCompleted: true,
          recordVoiceConsent: true,
        ),
      );
      await advanceToStep(tester, container, 9);
      expect(find.text('Optional voice playback'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tapFinder(
        tester,
        find.byKey(const ValueKey<String>('voice_recorder_start')),
      );
      expect(find.textContaining('Recording…'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tapWhileRecording(
        tester,
        find.byKey(const ValueKey<String>('voice_recorder_stop')),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Temporary clip ready'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tapFinder(
        tester,
        find.byKey(const ValueKey<String>('voice_recorder_delete')),
      );
      expect(find.text('Temporary clip deleted.'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('voice_recorder_start')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'renders listening detail questions at 320x568 with 1.8x text in dark mode',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.8;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final container = await pumpPlayer(tester, theme: AppTheme.dark());
      final notifier = container.read(lessonSessionProvider.notifier);
      final listening = pack.steps[1];

      notifier.advanceToNextStep(pack);
      await tester.pumpAndSettle();
      expect(find.text('Question 1 of 3 • Main idea'), findsOneWidget);
      expect(tester.takeException(), isNull);

      notifier.selectOption(listening.correctOptionIndex!);
      notifier.checkCurrentStep(
        listening,
        preferences: const LearnerPreferences(onboardingCompleted: true),
      );
      await tester.pumpAndSettle();
      notifier.advanceToNextListeningQuestion(listening);
      await tester.pumpAndSettle();

      final firstDetail = listening.detailQuestions[0];
      expect(find.text('Question 2 of 3 • Detail'), findsOneWidget);
      expect(find.text(firstDetail.promptEn), findsOneWidget);
      expect(tester.takeException(), isNull);

      notifier.selectOption(firstDetail.correctOptionIndex);
      notifier.checkCurrentStep(
        listening,
        preferences: const LearnerPreferences(onboardingCompleted: true),
      );
      await tester.pumpAndSettle();
      notifier.advanceToNextListeningQuestion(listening);
      await tester.pumpAndSettle();

      final secondDetail = listening.detailQuestions[1];
      expect(find.text('Question 3 of 3 • Detail'), findsOneWidget);
      expect(find.text(secondDetail.promptEn), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'renders dictation and gap-fill items at 320x568 with 1.8x text in dark mode',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.8;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final container = await pumpPlayer(tester, theme: AppTheme.dark());
      final notifier = container.read(lessonSessionProvider.notifier);
      final dictation = pack.steps[2];

      notifier.advanceToNextStep(pack);
      notifier.advanceToNextStep(pack);
      await tester.pumpAndSettle();
      expect(find.text('Dictation 1 of 2'), findsOneWidget);
      expect(find.text(dictation.dictationItems[0].promptEn), findsOneWidget);
      expect(tester.takeException(), isNull);

      notifier.updateTextInput(dictation.dictationItems[0].canonicalAnswer);
      notifier.checkCurrentStep(
        dictation,
        preferences: const LearnerPreferences(onboardingCompleted: true),
      );
      await tester.pumpAndSettle();
      notifier.advanceToNextDictationItem(dictation);
      await tester.pumpAndSettle();

      expect(find.text('Gap-fill 2 of 2'), findsOneWidget);
      expect(find.text(dictation.dictationItems[1].promptEn), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'renders minimal-pair pronunciation items at 320x568 with 1.8x text in dark mode',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.8;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final container = await pumpPlayer(tester, theme: AppTheme.dark());
      final notifier = container.read(lessonSessionProvider.notifier);
      final pronunciation = pack.steps[4];

      for (var i = 0; i < 4; i++) {
        notifier.advanceToNextStep(pack);
      }
      await tester.pumpAndSettle();
      expect(find.text('Target sound 1 of 3'), findsOneWidget);
      expect(find.text('Sound focus: /f/'), findsOneWidget);
      expect(tester.takeException(), isNull);

      notifier.selectOption(
        pronunciation.pronunciationItems[0].correctOptionIndex,
      );
      notifier.checkCurrentStep(
        pronunciation,
        preferences: const LearnerPreferences(onboardingCompleted: true),
      );
      await tester.pumpAndSettle();
      notifier.advanceToNextPronunciationItem(pronunciation);
      await tester.pumpAndSettle();

      expect(find.text('Minimal pair 2 of 3'), findsOneWidget);
      expect(find.text('Meaning difference'), findsOneWidget);
      expect(
        find.text(pronunciation.pronunciationItems[1].promptEn),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'renders guided speaking stages at 320x568 with 1.8x text in dark mode',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.8;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final container = await pumpPlayer(tester, theme: AppTheme.dark());
      final notifier = container.read(lessonSessionProvider.notifier);
      final shadowing = pack.steps[6];

      for (var i = 0; i < 5; i++) {
        notifier.advanceToNextStep(pack);
      }
      await tester.pumpAndSettle();
      expect(find.text('Round 1 of 2'), findsOneWidget);
      expect(
        find.text(pack.steps[5].speakingStages[0].focusEn!),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);

      notifier.advanceToNextStep(pack);
      await tester.pumpAndSettle();
      expect(find.text('Stage 1 of 3'), findsOneWidget);
      expect(find.text(shadowing.speakingStages[0].titleEn), findsOneWidget);
      expect(tester.takeException(), isNull);

      notifier.markSpokeAloud(true);
      notifier.advanceToNextSpeakingStage(shadowing);
      await tester.pumpAndSettle();
      expect(find.text('Stage 2 of 3'), findsOneWidget);
      expect(find.text('Chunk 1 of 3'), findsOneWidget);
      expect(find.text(shadowing.practiceChunks[0]), findsOneWidget);
      expect(tester.takeException(), isNull);

      for (var i = 0; i < shadowing.practiceChunks.length - 1; i++) {
        notifier.markSpokeAloud(true);
        notifier.advanceToNextSpeakingChunk(shadowing);
        await tester.pumpAndSettle();
      }
      expect(find.text('Chunk 3 of 3'), findsOneWidget);
      expect(tester.takeException(), isNull);

      notifier.markSpokeAloud(true);
      notifier.advanceToNextSpeakingStage(shadowing);
      await tester.pumpAndSettle();
      expect(find.text('Stage 3 of 3'), findsOneWidget);
      expect(find.text('I shadowed the model'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

void submitCorrectAnswer(LessonSessionNotifier notifier, LessonStep step) {
  if (step.hasPronunciationItems) {
    for (var i = 0; i < step.pronunciationItems.length; i++) {
      if (i > 0) {
        notifier.advanceToNextPronunciationItem(step);
      }
      notifier.selectOption(step.pronunciationItems[i].correctOptionIndex);
      notifier.checkCurrentStep(
        step,
        preferences: const LearnerPreferences(onboardingCompleted: true),
      );
    }
    return;
  }

  if (step.hasDictationItems) {
    for (var i = 0; i < step.dictationItems.length; i++) {
      if (i > 0) {
        notifier.advanceToNextDictationItem(step);
      }
      notifier.updateTextInput(step.dictationItems[i].canonicalAnswer);
      notifier.checkCurrentStep(
        step,
        preferences: const LearnerPreferences(onboardingCompleted: true),
      );
    }
    return;
  }

  switch (step.interactionType) {
    case ExerciseInteractionType.singleChoice:
      notifier.selectOption(step.correctOptionIndex!);
    case ExerciseInteractionType.textInput:
      notifier.updateTextInput(step.canonicalAnswer!);
    case ExerciseInteractionType.wordOrder:
      final remaining = <int>[for (var i = 0; i < step.wordBank.length; i++) i];
      for (final word in step.canonicalAnswer!.split(' ')) {
        final index = remaining.firstWhere(
          (candidate) => step.wordBank[candidate] == word,
          orElse: () => throw StateError(
            'Word "$word" is missing from the word bank for ${step.id}.',
          ),
        );
        remaining.remove(index);
        notifier.toggleWordBankToken(index);
      }
    case ExerciseInteractionType.speakingPrompt:
      notifier.setNonRecordingMode(true);
      notifier.selectOption(step.nonRecordingFallback!.correctOptionIndex);
    case ExerciseInteractionType.summaryReview:
      return;
  }
  notifier.checkCurrentStep(
    step,
    preferences: const LearnerPreferences(onboardingCompleted: true),
  );
  for (final detailQuestion in step.detailQuestions) {
    notifier.advanceToNextListeningQuestion(step);
    notifier.selectOption(detailQuestion.correctOptionIndex);
    notifier.checkCurrentStep(
      step,
      preferences: const LearnerPreferences(onboardingCompleted: true),
    );
  }
}
