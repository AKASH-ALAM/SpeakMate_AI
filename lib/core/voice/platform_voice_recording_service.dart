import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speakmate_ai/core/voice/voice_recording_service.dart';

typedef VoiceRecordingServiceFactory = VoiceRecordingService Function();

/// Creates a recording service per UI owner. Widget tests override this with a
/// fake factory so no platform microphone channel is touched.
final voiceRecordingServiceFactoryProvider =
    Provider<VoiceRecordingServiceFactory>(
      (ref) => PlatformVoiceRecordingService.new,
    );

class PlatformVoiceRecordingService implements VoiceRecordingService {
  PlatformVoiceRecordingService({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('speakmate_ai/recording');

  final MethodChannel _channel;
  bool _isDisposed = false;

  @override
  Future<bool> isSupported() async {
    if (_isDisposed) {
      return false;
    }
    try {
      final supported = await _channel.invokeMethod<bool>('isSupported');
      return supported ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<VoiceRecordingPermissionStatus> hasPermission() async {
    if (_isDisposed) {
      return VoiceRecordingPermissionStatus.unsupported;
    }
    try {
      final raw = await _channel.invokeMethod<Object?>('hasPermission');
      return _parsePermissionStatus(raw) ??
          (throw const VoiceRecordingException(
            'Could not check microphone permission. Please try again.',
          ));
    } on MissingPluginException {
      return VoiceRecordingPermissionStatus.unsupported;
    } on PlatformException {
      throw const VoiceRecordingException(
        'Could not check microphone permission. Please try again.',
      );
    }
  }

  @override
  Future<VoiceRecordingPermissionStatus> requestPermission() async {
    if (_isDisposed) {
      return VoiceRecordingPermissionStatus.unsupported;
    }
    try {
      final raw = await _channel.invokeMethod<Object?>('requestPermission');
      return _parsePermissionStatus(raw) ??
          (throw const VoiceRecordingException(
            'Microphone permission could not be requested.',
          ));
    } on MissingPluginException {
      return VoiceRecordingPermissionStatus.unsupported;
    } on PlatformException catch (error) {
      if (error.code == 'permission_cancelled') {
        return VoiceRecordingPermissionStatus.denied;
      }
      throw VoiceRecordingException(
        error.message ?? 'Microphone permission could not be requested.',
      );
    }
  }

  @override
  Future<void> startRecording() async {
    if (_isDisposed) {
      throw const VoiceRecordingException(
        'Recording is not available right now. Please try again.',
      );
    }
    try {
      await _channel.invokeMethod<void>('startRecording');
    } on MissingPluginException {
      throw const VoiceRecordingException(
        'Voice recording is not available on this device or browser.',
      );
    } on PlatformException catch (error) {
      throw VoiceRecordingException(
        error.message ?? 'Recording could not start. Please try again.',
      );
    }
  }

  @override
  Future<VoiceRecordingClip> stopRecording() async {
    if (_isDisposed) {
      throw const VoiceRecordingException(
        'Recording is not available right now. Please try again.',
      );
    }
    try {
      final raw = await _channel.invokeMethod<Object?>('stopRecording');
      if (raw is! Map<Object?, Object?>) {
        throw const VoiceRecordingException(
          'Recording could not be saved. Please try again.',
        );
      }
      final path = raw['path'];
      final durationMs = raw['durationMs'];
      if (path is! String || path.trim().isEmpty || durationMs is! num) {
        throw const VoiceRecordingException(
          'Recording could not be saved. Please try again.',
        );
      }
      return VoiceRecordingClip(
        filePath: path,
        duration: Duration(milliseconds: durationMs.round().clamp(0, 1 << 31)),
      );
    } on MissingPluginException {
      throw const VoiceRecordingException(
        'Voice recording is not available on this device or browser.',
      );
    } on PlatformException catch (error) {
      throw VoiceRecordingException(
        error.message ?? 'Recording could not be saved. Please try again.',
      );
    }
  }

  @override
  Future<void> discardRecording() async {
    if (_isDisposed) {
      return;
    }
    await _discardPlatformRecording();
  }

  Future<void> _discardPlatformRecording() async {
    try {
      await _channel.invokeMethod<void>('discardRecording');
    } on MissingPluginException {
      // No platform recorder on this target; nothing to discard.
    } on PlatformException {
      // Cleanup is best-effort from disposal/navigation paths.
    }
  }

  @override
  Future<void> deleteAllTemporaryRecordings() async {
    if (_isDisposed) {
      return;
    }
    try {
      await _channel.invokeMethod<void>('deleteAllTemporaryRecordings');
    } on MissingPluginException {
      // No platform recorder on this target; nothing to delete.
    } on PlatformException {
      throw const VoiceRecordingException(
        'Could not delete temporary recordings. Please try again.',
      );
    }
  }

  @override
  Future<void> dispose() async {
    if (_isDisposed) {
      return;
    }
    _isDisposed = true;
    await _discardPlatformRecording();
  }
}

VoiceRecordingPermissionStatus? _parsePermissionStatus(Object? raw) {
  return switch (raw) {
    'granted' || true => VoiceRecordingPermissionStatus.granted,
    'denied' || false => VoiceRecordingPermissionStatus.denied,
    'permanentlyDenied' => VoiceRecordingPermissionStatus.permanentlyDenied,
    'unsupported' => VoiceRecordingPermissionStatus.unsupported,
    _ => null,
  };
}
