import 'dart:async';

import 'package:just_audio/just_audio.dart';
import 'package:speakmate_ai/features/lessons/domain/lesson_audio_service.dart';

class JustAudioLessonAudioService implements LessonAudioService {
  JustAudioLessonAudioService({AudioPlayer? player})
    : _player = player ?? AudioPlayer() {
    _subscriptions.add(_player.playerStateStream.listen(_handlePlayerState));
    _subscriptions.add(
      _player.positionStream.listen((position) {
        if (!_hasError) {
          _emit(_state.copyWith(position: position));
        }
      }),
    );
    _subscriptions.add(
      _player.durationStream.listen((duration) {
        if (duration != null && !_hasError) {
          _emit(_state.copyWith(duration: duration));
        }
      }),
    );
    _subscriptions.add(
      _player.speedStream.listen((speed) {
        if (!_hasError) {
          _emit(_state.copyWith(speed: speed));
        }
      }),
    );
    _subscriptions.add(
      _player.playbackEventStream.listen(
        (_) {},
        onError: (Object error, StackTrace stackTrace) => _fail(),
      ),
    );
  }

  final AudioPlayer _player;
  final StreamController<LessonAudioState> _controller =
      StreamController<LessonAudioState>.broadcast();
  final List<StreamSubscription<Object?>> _subscriptions =
      <StreamSubscription<Object?>>[];

  LessonAudioState _state = const LessonAudioState();
  bool _hasError = false;
  bool _isDisposed = false;

  @override
  LessonAudioState get state => _state;

  @override
  Stream<LessonAudioState> get stateStream => _controller.stream;

  @override
  Future<void> load(String assetKey) =>
      _loadSource(() => _player.setAsset('assets/$assetKey'));

  @override
  Future<void> loadFile(String filePath) =>
      _loadSource(() => _player.setFilePath(filePath));

  Future<void> _loadSource(Future<Duration?> Function() setSource) async {
    _hasError = false;
    _emit(const LessonAudioState(status: LessonAudioPlaybackStatus.loading));
    try {
      await _player.pause();
      await _player.setSpeed(1.0);
      final duration = await setSource();
      _state = LessonAudioState(
        status: LessonAudioPlaybackStatus.paused,
        duration: duration ?? _player.duration,
        speed: _player.speed,
      );
      _emit(_state);
    } catch (_) {
      _fail();
    }
  }

  @override
  Future<void> play() async {
    if (_hasError) {
      return;
    }
    try {
      if (_state.isCompleted) {
        await _player.seek(Duration.zero);
      }
      _startPlayback();
    } catch (_) {
      _fail();
    }
  }

  @override
  Future<void> pause() async {
    try {
      await _player.pause();
    } catch (_) {
      // Pausing is best-effort; a disposal race should not surface an error.
    }
  }

  @override
  Future<void> replay() async {
    if (_hasError) {
      return;
    }
    try {
      await _player.seek(Duration.zero);
      _startPlayback();
    } catch (_) {
      _fail();
    }
  }

  @override
  Future<void> seek(Duration position) async {
    if (_hasError) {
      return;
    }
    final duration = _state.duration;
    final clamped = duration == null
        ? position
        : Duration(
            milliseconds: position.inMilliseconds.clamp(
              0,
              duration.inMilliseconds,
            ),
          );
    try {
      await _player.seek(clamped);
    } catch (_) {
      // Seeking can fail while a source is changing; keep the last good state.
    }
  }

  @override
  Future<void> setSpeed(double speed) async {
    if (_hasError) {
      return;
    }
    try {
      await _player.setSpeed(speed.clamp(0.5, 1.5));
    } catch (_) {
      // Keep the current speed if the platform rejects a rate change.
    }
  }

  @override
  Future<void> dispose() async {
    if (_isDisposed) {
      return;
    }
    _isDisposed = true;
    _hasError = true;
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
    await _controller.close();
    await _player.dispose();
  }

  void _startPlayback() {
    unawaited(
      _player.play().then<void>(
        (_) {},
        onError: (Object error, StackTrace stackTrace) => _fail(),
      ),
    );
  }

  void _handlePlayerState(PlayerState playerState) {
    if (_hasError || _isDisposed) {
      return;
    }

    final status = switch (playerState.processingState) {
      ProcessingState.idle => LessonAudioPlaybackStatus.idle,
      ProcessingState.loading ||
      ProcessingState.buffering => LessonAudioPlaybackStatus.loading,
      ProcessingState.ready =>
        playerState.playing
            ? LessonAudioPlaybackStatus.playing
            : LessonAudioPlaybackStatus.paused,
      ProcessingState.completed => LessonAudioPlaybackStatus.completed,
    };
    _emit(_state.copyWith(status: status));
  }

  void _fail() {
    if (_isDisposed) {
      return;
    }
    _hasError = true;
    _emit(
      const LessonAudioState(
        status: LessonAudioPlaybackStatus.error,
        errorMessage: 'Audio could not be loaded. Please try again.',
      ),
    );
  }

  void _emit(LessonAudioState state) {
    if (_isDisposed) {
      return;
    }
    _state = state;
    _controller.add(state);
  }
}
