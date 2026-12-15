import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speakmate_ai/app/theme/app_spacing.dart';
import 'package:speakmate_ai/features/lessons/application/lesson_audio_providers.dart';
import 'package:speakmate_ai/features/lessons/domain/lesson_audio_service.dart';
import 'package:speakmate_ai/features/lessons/domain/lesson_models.dart';

class LessonAudioScriptCard extends ConsumerStatefulWidget {
  const LessonAudioScriptCard({
    super.key,
    required this.pack,
    required this.step,
    required this.transcriptRevealed,
    required this.showBangla,
  });

  final LessonPack pack;
  final LessonStep step;
  final bool transcriptRevealed;
  final bool showBangla;

  @override
  ConsumerState<LessonAudioScriptCard> createState() =>
      _LessonAudioScriptCardState();
}

class _LessonAudioScriptCardState extends ConsumerState<LessonAudioScriptCard> {
  late final LessonAudioService _service;
  StreamSubscription<LessonAudioState>? _subscription;
  LessonAudioState _audioState = const LessonAudioState();
  double? _dragFraction;

  AudioAssetRef? get _asset =>
      widget.pack.findAudioAsset(widget.step.audioAssetId);

  @override
  void initState() {
    super.initState();
    _service = ref.read(lessonAudioServiceFactoryProvider)();
    _audioState = _service.state;
    _subscription = _service.stateStream.listen(_handleAudioState);
    unawaited(_loadAsset());
  }

  @override
  void didUpdateWidget(covariant LessonAudioScriptCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.step.audioAssetId != widget.step.audioAssetId ||
        oldWidget.pack.id != widget.pack.id) {
      _dragFraction = null;
      unawaited(_loadAsset());
    }
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    unawaited(_service.dispose());
    super.dispose();
  }

  Future<void> _loadAsset() async {
    final asset = _asset;
    if (asset == null) {
      return;
    }
    await _service.load(asset.assetKey);
  }

  void _handleAudioState(LessonAudioState state) {
    if (!mounted) {
      return;
    }
    setState(() => _audioState = state);
  }

  void _togglePlayback() {
    if (_audioState.isPlaying) {
      unawaited(_service.pause());
    } else if (_audioState.isCompleted) {
      unawaited(_service.replay());
    } else {
      unawaited(_service.play());
    }
  }

  void _setSpeed(double speed) {
    unawaited(_service.setSpeed(speed));
  }

  void _seekTo(double fraction) {
    final duration = _audioState.duration;
    if (duration == null || duration == Duration.zero) {
      return;
    }
    setState(() => _dragFraction = null);
    unawaited(_service.seek(duration * fraction.clamp(0, 1)));
  }

  @override
  Widget build(BuildContext context) {
    final asset = _asset;
    if (asset == null) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final duration =
        _audioState.duration ?? Duration(milliseconds: asset.durationMs);
    final position = _dragFraction != null
        ? duration * _dragFraction!
        : _audioState.position;
    final transcriptAvailable =
        !widget.step.hideTranscriptUntilAnswered || widget.transcriptRevealed;
    final canControl =
        _audioState.isReady &&
        !_audioState.hasError &&
        duration > Duration.zero;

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
                    Icons.graphic_eq,
                    size: 22,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Listening clip', style: theme.textTheme.titleSmall),
                      const SizedBox(height: 2),
                      Text(
                        '${_formatDuration(duration)} • ${asset.locale}'
                        '${asset.supportsSlowPlayback ? ' • slow playback' : ''}',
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
            _PlaybackControls(
              state: _audioState,
              position: position,
              duration: duration,
              canControl: canControl,
              supportsSlowPlayback: asset.supportsSlowPlayback,
              onToggle: _togglePlayback,
              onReplay: () => unawaited(_service.replay()),
              onSpeedSelected: _setSpeed,
              onDragChanged: (fraction) =>
                  setState(() => _dragFraction = fraction),
              onDragEnd: _seekTo,
              onRetry: () => unawaited(_loadAsset()),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: Icon(
                    Icons.record_voice_over_outlined,
                    size: 16,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    'Internal sample audio for controls testing. Final voice and '
                    'accent review is still pending.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            if (!transcriptAvailable)
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ExcludeSemantics(
                        child: Icon(
                          Icons.visibility_off_outlined,
                          size: 20,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          widget.step.hasDetailQuestions
                              ? 'Transcript hidden until you answer all '
                                    '${widget.step.comprehensionQuestionCount} '
                                    'listening questions. Replay the clip as '
                                    'needed.'
                              : widget.step.hasDictationItems
                              ? 'Transcript hidden until you complete all '
                                    '${widget.step.dictationItems.length} '
                                    'dictation checks. Replay the clip as '
                                    'needed.'
                              : widget.step.hasPronunciationItems
                              ? 'Transcript hidden until you complete all '
                                    '${widget.step.pronunciationItems.length} '
                                    'pronunciation checks. Replay the clip as '
                                    'needed.'
                              : 'Transcript hidden until you answer. Listen for '
                                    'the main idea first, then compare your '
                                    'answer with the script.',
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              Text(
                'Transcript (English)',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(asset.transcriptEn, style: theme.textTheme.bodyMedium),
              if (widget.showBangla) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'বাংলা অর্থ',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  asset.translationBn,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.primary,
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _PlaybackControls extends StatelessWidget {
  const _PlaybackControls({
    required this.state,
    required this.position,
    required this.duration,
    required this.canControl,
    required this.supportsSlowPlayback,
    required this.onToggle,
    required this.onReplay,
    required this.onSpeedSelected,
    required this.onDragChanged,
    required this.onDragEnd,
    required this.onRetry,
  });

  final LessonAudioState state;
  final Duration position;
  final Duration duration;
  final bool canControl;
  final bool supportsSlowPlayback;
  final VoidCallback onToggle;
  final VoidCallback onReplay;
  final ValueChanged<double> onSpeedSelected;
  final ValueChanged<double> onDragChanged;
  final ValueChanged<double> onDragEnd;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isSlow = state.speed < 1.0;
    final fraction = duration == Duration.zero
        ? 0.0
        : (position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilledButton.tonalIcon(
              onPressed: canControl ? onToggle : null,
              icon: Icon(state.isPlaying ? Icons.pause : Icons.play_arrow),
              label: Text(
                state.isPlaying
                    ? 'Pause'
                    : state.isCompleted
                    ? 'Play Again'
                    : 'Play',
              ),
            ),
            OutlinedButton.icon(
              onPressed: canControl ? onReplay : null,
              icon: const Icon(Icons.replay, size: 18),
              label: const Text('Replay'),
            ),
            if (supportsSlowPlayback) ...[
              ChoiceChip(
                label: const Text('1×'),
                selected: !isSlow,
                onSelected: canControl ? (_) => onSpeedSelected(1.0) : null,
              ),
              ChoiceChip(
                label: const Text('Slow 0.75×'),
                selected: isSlow,
                onSelected: canControl ? (_) => onSpeedSelected(0.75) : null,
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          width: double.infinity,
          child: Slider(
            value: fraction,
            onChanged: canControl ? onDragChanged : null,
            onChangeEnd: canControl ? onDragEnd : null,
            semanticFormatterCallback: (value) =>
                '${_formatDuration(duration * value)} of '
                '${_formatDuration(duration)}',
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _formatDuration(position),
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            Text(
              _formatDuration(duration),
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        if (state.isLoading || state.hasError) ...[
          const SizedBox(height: AppSpacing.sm),
          if (state.isLoading)
            Row(
              children: [
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Text(
                    'Loading audio…',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    state.errorMessage ??
                        'Audio could not be loaded. Please try again.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.error,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                TextButton(onPressed: onRetry, child: const Text('Retry')),
              ],
            ),
        ],
      ],
    );
  }
}

String _formatDuration(Duration duration) {
  final totalSeconds = duration.inSeconds;
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;
  return '$minutes:${seconds.toString().padLeft(2, '0')}';
}
