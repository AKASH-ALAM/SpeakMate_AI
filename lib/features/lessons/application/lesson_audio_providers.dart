import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speakmate_ai/features/lessons/data/just_audio_lesson_audio_service.dart';
import 'package:speakmate_ai/features/lessons/domain/lesson_audio_service.dart';

typedef LessonAudioServiceFactory = LessonAudioService Function();

/// Each listening card owns one service instance so switching steps stops and
/// disposes the previous clip. Widget tests override this with a fake factory.
final lessonAudioServiceFactoryProvider = Provider<LessonAudioServiceFactory>(
  (ref) => JustAudioLessonAudioService.new,
);
