import 'package:flutter/foundation.dart';

/// The lifecycle of a lesson audio clip as seen by the player UI.
enum LessonAudioPlaybackStatus {
  idle,
  loading,
  playing,
  paused,
  completed,
  error,
}

@immutable
class LessonAudioState {
  const LessonAudioState({
    this.status = LessonAudioPlaybackStatus.idle,
    this.position = Duration.zero,
    this.duration,
    this.speed = 1.0,
    this.errorMessage,
  });

  final LessonAudioPlaybackStatus status;
  final Duration position;
  final Duration? duration;
  final double speed;
  final String? errorMessage;

  bool get isPlaying => status == LessonAudioPlaybackStatus.playing;
  bool get isLoading => status == LessonAudioPlaybackStatus.loading;
  bool get isCompleted => status == LessonAudioPlaybackStatus.completed;
  bool get hasError => status == LessonAudioPlaybackStatus.error;
  bool get isReady =>
      status == LessonAudioPlaybackStatus.playing ||
      status == LessonAudioPlaybackStatus.paused ||
      status == LessonAudioPlaybackStatus.completed;

  LessonAudioState copyWith({
    LessonAudioPlaybackStatus? status,
    Duration? position,
    Duration? duration,
    double? speed,
    String? errorMessage,
  }) {
    return LessonAudioState(
      status: status ?? this.status,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      speed: speed ?? this.speed,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

/// A replaceable playback boundary so lesson content does not depend on a
/// particular audio provider. Implementations own one clip at a time.
abstract interface class LessonAudioService {
  LessonAudioState get state;

  Stream<LessonAudioState> get stateStream;

  Future<void> load(String assetKey);

  Future<void> loadFile(String filePath);

  Future<void> play();

  Future<void> pause();

  Future<void> replay();

  Future<void> seek(Duration position);

  Future<void> setSpeed(double speed);

  Future<void> dispose();
}
