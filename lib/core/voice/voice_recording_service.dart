import 'package:flutter/foundation.dart';

/// Maximum length of one optional temporary speaking clip.
const Duration kMaxVoiceRecordingDuration = Duration(seconds: 20);

enum VoiceRecordingPermissionStatus {
  granted,
  denied,
  permanentlyDenied,
  unsupported,
}

@immutable
class VoiceRecordingClip {
  const VoiceRecordingClip({required this.filePath, required this.duration});

  final String filePath;
  final Duration duration;
}

class VoiceRecordingException implements Exception {
  const VoiceRecordingException(this.message);

  final String message;

  @override
  String toString() => 'VoiceRecordingException: $message';
}

/// Optional, consent-gated microphone recording boundary.
///
/// Implementations keep at most one temporary local clip for immediate
/// playback. They must never upload or persist recordings across sessions,
/// and must delete temporary files when asked to discard or clear them.
abstract interface class VoiceRecordingService {
  Future<bool> isSupported();

  Future<VoiceRecordingPermissionStatus> hasPermission();

  Future<VoiceRecordingPermissionStatus> requestPermission();

  Future<void> startRecording();

  Future<VoiceRecordingClip> stopRecording();

  Future<void> discardRecording();

  Future<void> deleteAllTemporaryRecordings();

  Future<void> dispose();
}
