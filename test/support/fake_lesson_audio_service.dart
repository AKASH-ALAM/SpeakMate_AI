import 'dart:async';

import 'package:speakmate_ai/features/lessons/domain/lesson_audio_service.dart';

class FakeLessonAudioServiceFactory {
  FakeLessonAudioServiceFactory({this.create});

  final FakeLessonAudioService Function()? create;
  final List<FakeLessonAudioService> instances = <FakeLessonAudioService>[];

  FakeLessonAudioService get latest => instances.last;

  LessonAudioService call() {
    final service = create?.call() ?? FakeLessonAudioService();
    instances.add(service);
    return service;
  }
}

class FakeLessonAudioService implements LessonAudioService {
  FakeLessonAudioService({
    this.autoReadyOnLoad = true,
    this.loadedState = const LessonAudioState(
      status: LessonAudioPlaybackStatus.paused,
      duration: Duration(seconds: 12),
    ),
  });

  final bool autoReadyOnLoad;
  final LessonAudioState loadedState;
  final StreamController<LessonAudioState> _controller =
      StreamController<LessonAudioState>.broadcast();

  LessonAudioState _state = const LessonAudioState(
    status: LessonAudioPlaybackStatus.loading,
  );
  bool disposed = false;
  bool failLoad = false;
  int loadCount = 0;
  int playCount = 0;
  int pauseCount = 0;
  int replayCount = 0;
  String? lastAssetKey;
  String? lastFilePath;
  int fileLoadCount = 0;
  final List<Duration> seeks = <Duration>[];
  final List<double> speeds = <double>[];

  @override
  LessonAudioState get state => _state;

  @override
  Stream<LessonAudioState> get stateStream => _controller.stream;

  @override
  Future<void> load(String assetKey) async {
    loadCount++;
    lastAssetKey = assetKey;
    lastFilePath = null;
    emit(const LessonAudioState(status: LessonAudioPlaybackStatus.loading));
    if (failLoad) {
      emit(
        const LessonAudioState(
          status: LessonAudioPlaybackStatus.error,
          errorMessage: 'Audio could not be loaded. Please try again.',
        ),
      );
      return;
    }
    if (autoReadyOnLoad) {
      emit(loadedState);
    }
  }

  @override
  Future<void> loadFile(String filePath) async {
    fileLoadCount++;
    lastFilePath = filePath;
    lastAssetKey = null;
    emit(const LessonAudioState(status: LessonAudioPlaybackStatus.loading));
    if (failLoad) {
      emit(
        const LessonAudioState(
          status: LessonAudioPlaybackStatus.error,
          errorMessage: 'Audio could not be loaded. Please try again.',
        ),
      );
      return;
    }
    if (autoReadyOnLoad) {
      emit(loadedState);
    }
  }

  @override
  Future<void> play() async {
    playCount++;
    emit(_state.copyWith(status: LessonAudioPlaybackStatus.playing));
  }

  @override
  Future<void> pause() async {
    pauseCount++;
    emit(_state.copyWith(status: LessonAudioPlaybackStatus.paused));
  }

  @override
  Future<void> replay() async {
    replayCount++;
    emit(
      _state.copyWith(
        status: LessonAudioPlaybackStatus.playing,
        position: Duration.zero,
      ),
    );
  }

  @override
  Future<void> seek(Duration position) async {
    seeks.add(position);
    emit(_state.copyWith(position: position));
  }

  @override
  Future<void> setSpeed(double speed) async {
    speeds.add(speed);
    emit(_state.copyWith(speed: speed));
  }

  @override
  Future<void> dispose() async {
    if (disposed) {
      return;
    }
    disposed = true;
    await _controller.close();
  }

  void emit(LessonAudioState state) {
    _state = state;
    if (!_controller.isClosed) {
      _controller.add(state);
    }
  }
}
