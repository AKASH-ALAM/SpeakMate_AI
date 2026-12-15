import 'dart:async';

import 'package:speakmate_ai/core/voice/voice_recording_service.dart';

class FakeVoiceRecordingServiceFactory {
  FakeVoiceRecordingServiceFactory({this.create});

  final FakeVoiceRecordingService Function()? create;
  final List<FakeVoiceRecordingService> instances =
      <FakeVoiceRecordingService>[];

  FakeVoiceRecordingService get latest => instances.last;

  VoiceRecordingService call() {
    final service = create?.call() ?? FakeVoiceRecordingService();
    instances.add(service);
    return service;
  }
}

class FakeVoiceRecordingService implements VoiceRecordingService {
  FakeVoiceRecordingService({
    this.supported = true,
    this.permission = VoiceRecordingPermissionStatus.granted,
    this.requestedPermission = VoiceRecordingPermissionStatus.granted,
    this.clipDuration = const Duration(seconds: 3),
    this.clipPath = '/tmp/speakmate_voice_temp.m4a',
  });

  bool supported;
  VoiceRecordingPermissionStatus permission;
  VoiceRecordingPermissionStatus requestedPermission;
  Duration clipDuration;
  String clipPath;
  bool failStart = false;
  bool failStop = false;
  bool failDeleteAll = false;

  int isSupportedCount = 0;
  int hasPermissionCount = 0;
  int requestPermissionCount = 0;
  int startCount = 0;
  int stopCount = 0;
  int discardCount = 0;
  int deleteAllCount = 0;
  int disposeCount = 0;
  bool isRecording = false;
  bool disposed = false;

  @override
  Future<bool> isSupported() async {
    isSupportedCount++;
    return supported;
  }

  @override
  Future<VoiceRecordingPermissionStatus> hasPermission() async {
    hasPermissionCount++;
    return supported ? permission : VoiceRecordingPermissionStatus.unsupported;
  }

  @override
  Future<VoiceRecordingPermissionStatus> requestPermission() async {
    requestPermissionCount++;
    if (!supported) {
      return VoiceRecordingPermissionStatus.unsupported;
    }
    return requestedPermission;
  }

  @override
  Future<void> startRecording() async {
    startCount++;
    if (failStart) {
      throw const VoiceRecordingException(
        'Recording could not start. Please try again.',
      );
    }
    isRecording = true;
  }

  @override
  Future<VoiceRecordingClip> stopRecording() async {
    stopCount++;
    if (failStop) {
      isRecording = false;
      throw const VoiceRecordingException(
        'Recording could not be saved. Please try again.',
      );
    }
    isRecording = false;
    return VoiceRecordingClip(filePath: clipPath, duration: clipDuration);
  }

  @override
  Future<void> discardRecording() async {
    discardCount++;
    isRecording = false;
  }

  @override
  Future<void> deleteAllTemporaryRecordings() async {
    deleteAllCount++;
    if (failDeleteAll) {
      throw const VoiceRecordingException(
        'Could not delete temporary recordings. Please try again.',
      );
    }
    isRecording = false;
  }

  @override
  Future<void> dispose() async {
    if (disposed) {
      return;
    }
    disposeCount++;
    disposed = true;
    await discardRecording();
  }
}
