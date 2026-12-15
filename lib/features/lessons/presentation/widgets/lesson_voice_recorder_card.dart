import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speakmate_ai/app/theme/app_spacing.dart';
import 'package:speakmate_ai/core/voice/platform_voice_recording_service.dart';
import 'package:speakmate_ai/core/voice/voice_recording_service.dart';
import 'package:speakmate_ai/features/lessons/application/lesson_audio_providers.dart';
import 'package:speakmate_ai/features/lessons/domain/lesson_audio_service.dart';

enum _RecorderPhase {
  probing,
  unsupported,
  idle,
  requestingPermission,
  starting,
  recording,
  stopping,
  deleting,
  ready,
}

/// Optional, consent-gated recorder for a single speaking attempt.
///
/// The learner must explicitly tap Start Recording before microphone
/// permission is requested. A temporary clip stays in the platform cache only
/// for immediate playback and is discarded whenever this card is disposed.
class LessonVoiceRecorderCard extends ConsumerStatefulWidget {
  const LessonVoiceRecorderCard({super.key});

  @override
  ConsumerState<LessonVoiceRecorderCard> createState() =>
      _LessonVoiceRecorderCardState();
}

class _LessonVoiceRecorderCardState
    extends ConsumerState<LessonVoiceRecorderCard>
    with WidgetsBindingObserver {
  late final VoiceRecordingService _recordingService;
  late final LessonAudioService _playbackService;
  StreamSubscription<LessonAudioState>? _playbackSubscription;

  _RecorderPhase _phase = _RecorderPhase.probing;
  LessonAudioState _playbackState = const LessonAudioState();
  VoiceRecordingClip? _clip;
  String? _message;
  bool _messageIsError = false;
  Duration _elapsed = Duration.zero;
  Timer? _elapsedTimer;
  int _opToken = 0;
  bool _isDisposed = false;
  bool _supported = true;
  bool _isAppPaused = false;
  bool _isScreenActive = true;
  bool _backgroundCleanupInProgress = false;

  @override
  void initState() {
    super.initState();
    _recordingService = ref.read(voiceRecordingServiceFactoryProvider)();
    _playbackService = ref.read(lessonAudioServiceFactoryProvider)();
    _playbackState = _playbackService.state;
    _playbackSubscription = _playbackService.stateStream.listen(
      _handlePlaybackState,
    );
    WidgetsBinding.instance.addObserver(this);
    unawaited(_probeSupport());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final screenActive = TickerMode.valuesOf(context).enabled;
    if (screenActive == _isScreenActive) {
      return;
    }
    _isScreenActive = screenActive;
    if (!screenActive) {
      unawaited(
        _discardActiveTemporaryClip(
          'Temporary recording was discarded when you left the activity.',
        ),
      );
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _isAppPaused = false;
      return;
    }
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      _isAppPaused = true;
      unawaited(
        _discardActiveTemporaryClip(
          'Temporary recording was discarded when the app left the '
          'foreground.',
        ),
      );
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _opToken++;
    _cancelElapsedTimer();
    WidgetsBinding.instance.removeObserver(this);
    final subscription = _playbackSubscription;
    _playbackSubscription = null;
    if (subscription != null) {
      unawaited(subscription.cancel());
    }
    unawaited(_recordingService.dispose());
    unawaited(_playbackService.dispose());
    super.dispose();
  }

  bool _isCurrentOp(int token) => mounted && !_isDisposed && token == _opToken;

  void _cancelElapsedTimer() {
    _elapsedTimer?.cancel();
    _elapsedTimer = null;
  }

  void _handlePlaybackState(LessonAudioState state) {
    if (!mounted || _isDisposed) {
      return;
    }
    setState(() {
      _playbackState = state;
    });
  }

  Future<void> _probeSupport() async {
    var supported = false;
    try {
      supported = await _recordingService.isSupported();
    } catch (_) {
      supported = false;
    }
    if (!mounted || _isDisposed) {
      return;
    }
    setState(() {
      _supported = supported;
      if (_phase == _RecorderPhase.probing) {
        _phase = supported ? _RecorderPhase.idle : _RecorderPhase.unsupported;
      }
    });
  }

  Future<void> _startRecording() async {
    final canStart =
        _phase == _RecorderPhase.idle || _phase == _RecorderPhase.ready;
    if (!canStart || _isAppPaused || !_isScreenActive) {
      return;
    }

    final token = ++_opToken;
    _cancelElapsedTimer();
    setState(() {
      _phase = _RecorderPhase.requestingPermission;
      _clip = null;
      _elapsed = Duration.zero;
      _message = null;
      _messageIsError = false;
    });

    try {
      await _playbackService.pause();
      await _recordingService.discardRecording();
      if (!_isCurrentOp(token)) {
        return;
      }

      var permission = await _recordingService.hasPermission();
      if (!_isCurrentOp(token)) {
        return;
      }
      if (permission == VoiceRecordingPermissionStatus.unsupported) {
        _markUnsupported();
        return;
      }
      if (permission != VoiceRecordingPermissionStatus.granted) {
        permission = await _recordingService.requestPermission();
        if (!_isCurrentOp(token)) {
          return;
        }
      }
      if (permission == VoiceRecordingPermissionStatus.unsupported) {
        _markUnsupported();
        return;
      }
      if (permission != VoiceRecordingPermissionStatus.granted) {
        final permanentlyDenied =
            permission == VoiceRecordingPermissionStatus.permanentlyDenied;
        setState(() {
          _phase = _RecorderPhase.idle;
          _message = permanentlyDenied
              ? 'Microphone access is blocked on this device. Enable it in '
                    'your device Settings to record, or keep using the '
                    'self-check.'
              : 'Microphone permission was denied. You can try again or keep '
                    'using the self-check and non-recording alternative.';
          _messageIsError = true;
        });
        return;
      }

      if (_isAppPaused || !_isScreenActive) {
        await _safeDiscard();
        if (_isCurrentOp(token)) {
          _resetAfterBackgroundDiscard(
            _isAppPaused
                ? 'Temporary recording was discarded when the app left the '
                      'foreground.'
                : 'Temporary recording was discarded when you left the '
                      'activity.',
          );
        }
        return;
      }

      setState(() {
        _phase = _RecorderPhase.starting;
      });
      await _recordingService.startRecording();
      if (!_isCurrentOp(token)) {
        unawaited(_safeDiscard());
        return;
      }
      if (_isAppPaused || !_isScreenActive) {
        await _safeDiscard();
        _resetAfterBackgroundDiscard(
          'Temporary recording was discarded when the app left the '
          'foreground.',
        );
        return;
      }

      setState(() {
        _phase = _RecorderPhase.recording;
        _elapsed = Duration.zero;
        _message = null;
        _messageIsError = false;
      });
      _elapsedTimer = Timer.periodic(
        const Duration(milliseconds: 250),
        (_) => _tickRecording(),
      );
    } on VoiceRecordingException catch (error) {
      if (!_isCurrentOp(token)) {
        return;
      }
      await _safeDiscard();
      if (!_isCurrentOp(token)) {
        return;
      }
      setState(() {
        _phase = _RecorderPhase.idle;
        _message = error.message;
        _messageIsError = true;
      });
    } catch (_) {
      if (!_isCurrentOp(token)) {
        return;
      }
      await _safeDiscard();
      if (!_isCurrentOp(token)) {
        return;
      }
      setState(() {
        _phase = _RecorderPhase.idle;
        _message = 'Recording could not start. Please try again.';
        _messageIsError = true;
      });
    }
  }

  void _tickRecording() {
    if (!mounted || _isDisposed || _phase != _RecorderPhase.recording) {
      return;
    }
    final next = _elapsed + const Duration(milliseconds: 250);
    if (next >= kMaxVoiceRecordingDuration) {
      setState(() {
        _elapsed = kMaxVoiceRecordingDuration;
      });
      unawaited(_stopRecording(autoStopped: true));
      return;
    }
    setState(() {
      _elapsed = next;
    });
  }

  Future<void> _stopRecording({bool autoStopped = false}) async {
    if (_phase != _RecorderPhase.recording) {
      return;
    }
    final token = ++_opToken;
    _cancelElapsedTimer();
    setState(() {
      _phase = _RecorderPhase.stopping;
    });

    try {
      final clip = await _recordingService.stopRecording();
      if (!_isCurrentOp(token)) {
        return;
      }
      setState(() {
        _clip = clip;
        _phase = _RecorderPhase.ready;
        _message = autoStopped
            ? 'Stopped automatically at the 20-second limit.'
            : null;
        _messageIsError = false;
      });
      unawaited(_playbackService.loadFile(clip.filePath));
    } on VoiceRecordingException catch (error) {
      if (!_isCurrentOp(token)) {
        return;
      }
      await _safeDiscard();
      if (!_isCurrentOp(token)) {
        return;
      }
      setState(() {
        _phase = _RecorderPhase.idle;
        _clip = null;
        _elapsed = Duration.zero;
        _message = error.message;
        _messageIsError = true;
      });
    } catch (_) {
      if (!_isCurrentOp(token)) {
        return;
      }
      await _safeDiscard();
      if (!_isCurrentOp(token)) {
        return;
      }
      setState(() {
        _phase = _RecorderPhase.idle;
        _clip = null;
        _elapsed = Duration.zero;
        _message = 'Recording could not be saved. Please try again.';
        _messageIsError = true;
      });
    }
  }

  Future<void> _cancelRecording() async {
    if (_phase != _RecorderPhase.recording) {
      return;
    }
    final token = ++_opToken;
    _cancelElapsedTimer();
    setState(() {
      _phase = _RecorderPhase.deleting;
    });
    await _safeDiscard();
    if (!_isCurrentOp(token)) {
      return;
    }
    setState(() {
      _phase = _supported ? _RecorderPhase.idle : _RecorderPhase.unsupported;
      _clip = null;
      _elapsed = Duration.zero;
      _message = 'Recording discarded.';
      _messageIsError = false;
    });
  }

  Future<void> _deleteClip() async {
    if (_phase != _RecorderPhase.ready) {
      return;
    }
    final token = ++_opToken;
    setState(() {
      _phase = _RecorderPhase.deleting;
      _message = null;
      _messageIsError = false;
    });
    try {
      await _playbackService.pause();
    } catch (_) {
      // Playback cleanup is best-effort; the clip file is still discarded.
    }
    await _safeDiscard();
    if (!_isCurrentOp(token)) {
      return;
    }
    setState(() {
      _phase = _supported ? _RecorderPhase.idle : _RecorderPhase.unsupported;
      _clip = null;
      _elapsed = Duration.zero;
      _message = 'Temporary clip deleted.';
      _messageIsError = false;
    });
  }

  void _togglePlayback() {
    if (_clip == null || _playbackState.isLoading || _playbackState.hasError) {
      return;
    }
    if (_playbackState.isPlaying) {
      unawaited(_playbackService.pause());
    } else if (_playbackState.isCompleted) {
      unawaited(_playbackService.replay());
    } else {
      unawaited(_playbackService.play());
    }
  }

  void _retryPlayback() {
    final clip = _clip;
    if (clip == null) {
      return;
    }
    unawaited(_playbackService.loadFile(clip.filePath));
  }

  Future<void> _discardActiveTemporaryClip(String message) async {
    if (_backgroundCleanupInProgress) {
      return;
    }
    final isActive =
        _phase == _RecorderPhase.requestingPermission ||
        _phase == _RecorderPhase.starting ||
        _phase == _RecorderPhase.recording ||
        _phase == _RecorderPhase.stopping ||
        _phase == _RecorderPhase.deleting ||
        _phase == _RecorderPhase.ready;
    if (!isActive) {
      return;
    }
    _backgroundCleanupInProgress = true;
    final token = ++_opToken;
    _cancelElapsedTimer();
    try {
      try {
        await _playbackService.pause();
      } catch (_) {
        // Pausing playback is best-effort during inactivity cleanup.
      }
      await _safeDiscard();
      if (!_isCurrentOp(token)) {
        return;
      }
      _resetAfterBackgroundDiscard(message);
    } finally {
      _backgroundCleanupInProgress = false;
    }
  }

  void _resetAfterBackgroundDiscard(String message) {
    if (!mounted || _isDisposed) {
      return;
    }
    setState(() {
      _phase = _supported ? _RecorderPhase.idle : _RecorderPhase.unsupported;
      _clip = null;
      _elapsed = Duration.zero;
      _message = message;
      _messageIsError = false;
    });
  }

  void _markUnsupported() {
    if (!mounted || _isDisposed) {
      return;
    }
    _supported = false;
    setState(() {
      _phase = _RecorderPhase.unsupported;
      _clip = null;
      _elapsed = Duration.zero;
      _message = null;
      _messageIsError = false;
    });
  }

  Future<void> _safeDiscard() async {
    try {
      await _recordingService.discardRecording();
    } catch (_) {
      // Discard is best-effort from error and disposal paths.
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final message = _message;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: Icon(
                    Icons.mic_none_outlined,
                    size: 22,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Optional voice playback',
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Record a temporary clip of this attempt and listen '
                        'back. Clips stay on this device, are never uploaded, '
                        'and are deleted when you change stage or leave the '
                        'lesson.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            _buildBody(theme, colorScheme),
            if (message != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Semantics(
                liveRegion: true,
                child: Text(
                  message,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: _messageIsError
                        ? colorScheme.error
                        : colorScheme.primary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBody(ThemeData theme, ColorScheme colorScheme) {
    return switch (_phase) {
      _RecorderPhase.probing => const _ProgressRow(
        label: 'Checking recording support…',
      ),
      _RecorderPhase.unsupported => Text(
        'Voice recording is not available on this device or browser. You can '
        'keep using the self-check below.',
        style: theme.textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),
      _RecorderPhase.requestingPermission => const _ProgressRow(
        label: 'Requesting microphone permission…',
      ),
      _RecorderPhase.starting => const _ProgressRow(
        label: 'Starting recording…',
      ),
      _RecorderPhase.stopping => const _ProgressRow(
        label: 'Saving temporary clip…',
      ),
      _RecorderPhase.deleting => const _ProgressRow(
        label: 'Updating temporary clip…',
      ),
      _RecorderPhase.idle => Align(
        alignment: Alignment.centerLeft,
        child: FilledButton.tonalIcon(
          key: const ValueKey<String>('voice_recorder_start'),
          onPressed: () => unawaited(_startRecording()),
          icon: const Icon(Icons.mic_none),
          label: const Text('Start Recording'),
        ),
      ),
      _RecorderPhase.recording => _buildRecordingControls(theme, colorScheme),
      _RecorderPhase.ready => _buildReadyControls(theme, colorScheme),
    };
  }

  Widget _buildRecordingControls(ThemeData theme, ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            ExcludeSemantics(
              child: Icon(
                Icons.fiber_manual_record,
                size: 16,
                color: colorScheme.error,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                'Recording… ${_formatDuration(_elapsed)} / 0:20',
                style: theme.textTheme.titleSmall,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            FilledButton.tonalIcon(
              key: const ValueKey<String>('voice_recorder_stop'),
              onPressed: () => unawaited(_stopRecording()),
              icon: const Icon(Icons.stop_circle_outlined),
              label: const Text('Stop Recording'),
            ),
            OutlinedButton.icon(
              key: const ValueKey<String>('voice_recorder_cancel'),
              onPressed: () => unawaited(_cancelRecording()),
              icon: const Icon(Icons.close),
              label: const Text('Cancel Recording'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildReadyControls(ThemeData theme, ColorScheme colorScheme) {
    final clip = _clip;
    if (clip == null) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Temporary clip ready • ${_formatDuration(clip.duration)}',
          style: theme.textTheme.titleSmall,
        ),
        if (_playbackState.isLoading) ...[
          const SizedBox(height: AppSpacing.sm),
          const _ProgressRow(label: 'Loading temporary clip…'),
        ],
        if (_playbackState.hasError) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Could not play the temporary clip. Please try again.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.error,
            ),
          ),
          TextButton(
            onPressed: _retryPlayback,
            child: const Text('Retry Playback'),
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            FilledButton.tonalIcon(
              key: const ValueKey<String>('voice_recorder_play'),
              onPressed: _playbackState.isLoading || _playbackState.hasError
                  ? null
                  : _togglePlayback,
              icon: Icon(
                _playbackState.isPlaying ? Icons.pause : Icons.play_arrow,
              ),
              label: Text(
                _playbackState.isPlaying
                    ? 'Pause'
                    : _playbackState.isCompleted
                    ? 'Play Again'
                    : 'Play',
              ),
            ),
            OutlinedButton.icon(
              key: const ValueKey<String>('voice_recorder_record_again'),
              onPressed: () => unawaited(_startRecording()),
              icon: const Icon(Icons.mic_none),
              label: const Text('Record Again'),
            ),
            OutlinedButton.icon(
              key: const ValueKey<String>('voice_recorder_delete'),
              onPressed: () => unawaited(_deleteClip()),
              icon: const Icon(Icons.delete_outline, size: 18),
              label: const Text('Delete'),
            ),
          ],
        ),
      ],
    );
  }
}

class _ProgressRow extends StatelessWidget {
  const _ProgressRow({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        const SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

String _formatDuration(Duration duration) {
  final totalSeconds = duration.inSeconds.clamp(0, 20);
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;
  return '$minutes:${seconds.toString().padLeft(2, '0')}';
}
