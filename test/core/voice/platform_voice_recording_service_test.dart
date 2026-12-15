import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:speakmate_ai/core/voice/platform_voice_recording_service.dart';
import 'package:speakmate_ai/core/voice/voice_recording_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const testChannel = MethodChannel('speakmate_ai/recording_test');

  void setHandler(Future<Object?> Function(MethodCall call) handler) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(testChannel, handler);
  }

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(testChannel, null);
  });

  test('maps native support and permission statuses', () async {
    setHandler((call) async {
      return switch (call.method) {
        'isSupported' => true,
        'hasPermission' => 'granted',
        'requestPermission' => 'permanentlyDenied',
        _ => null,
      };
    });

    final service = PlatformVoiceRecordingService(channel: testChannel);

    expect(await service.isSupported(), isTrue);
    expect(
      await service.hasPermission(),
      VoiceRecordingPermissionStatus.granted,
    );
    expect(
      await service.requestPermission(),
      VoiceRecordingPermissionStatus.permanentlyDenied,
    );
  });

  test('accepts boolean permission values and maps denial states', () async {
    var granted = false;
    setHandler((call) async {
      return switch (call.method) {
        'hasPermission' => granted,
        'requestPermission' => granted ? true : 'denied',
        _ => null,
      };
    });

    final service = PlatformVoiceRecordingService(channel: testChannel);

    expect(
      await service.hasPermission(),
      VoiceRecordingPermissionStatus.denied,
    );
    expect(
      await service.requestPermission(),
      VoiceRecordingPermissionStatus.denied,
    );

    granted = true;
    expect(
      await service.hasPermission(),
      VoiceRecordingPermissionStatus.granted,
    );
    expect(
      await service.requestPermission(),
      VoiceRecordingPermissionStatus.granted,
    );
  });

  test('starts, stops, and returns a validated temporary clip', () async {
    final calls = <String>[];
    setHandler((call) async {
      calls.add(call.method);
      if (call.method == 'stopRecording') {
        return <String, Object?>{
          'path': '/tmp/speakmate_voice_temp.m4a',
          'durationMs': 3250.4,
        };
      }
      return null;
    });

    final service = PlatformVoiceRecordingService(channel: testChannel);
    await service.startRecording();
    final clip = await service.stopRecording();

    expect(calls, <String>['startRecording', 'stopRecording']);
    expect(clip.filePath, '/tmp/speakmate_voice_temp.m4a');
    expect(clip.duration, const Duration(milliseconds: 3250));
  });

  test('rejects malformed stopRecording payloads safely', () async {
    setHandler((call) async {
      if (call.method == 'stopRecording') {
        return <String, Object?>{'path': '', 'durationMs': 'bad'};
      }
      return null;
    });

    final service = PlatformVoiceRecordingService(channel: testChannel);

    await expectLater(
      service.stopRecording(),
      throwsA(
        isA<VoiceRecordingException>().having(
          (error) => error.message,
          'message',
          'Recording could not be saved. Please try again.',
        ),
      ),
    );
  });

  test('maps missing platform implementation to unsupported safely', () async {
    const missingChannel = MethodChannel('speakmate_ai/recording_missing');
    final service = PlatformVoiceRecordingService(channel: missingChannel);

    expect(await service.isSupported(), isFalse);
    expect(
      await service.hasPermission(),
      VoiceRecordingPermissionStatus.unsupported,
    );
    expect(
      await service.requestPermission(),
      VoiceRecordingPermissionStatus.unsupported,
    );
    await service.discardRecording();
    await service.deleteAllTemporaryRecordings();
    await expectLater(
      service.startRecording(),
      throwsA(isA<VoiceRecordingException>()),
    );
    await expectLater(
      service.stopRecording(),
      throwsA(isA<VoiceRecordingException>()),
    );
  });

  test('maps platform errors to friendly recording exceptions', () async {
    setHandler((call) async {
      if (call.method == 'hasPermission') {
        throw PlatformException(code: 'permission_error');
      }
      if (call.method == 'requestPermission') {
        throw PlatformException(code: 'permission_cancelled');
      }
      if (call.method == 'startRecording') {
        throw PlatformException(
          code: 'record_failed',
          message: 'Recording could not start. Please try again.',
        );
      }
      if (call.method == 'discardRecording') {
        throw PlatformException(code: 'discard_failed');
      }
      if (call.method == 'deleteAllTemporaryRecordings') {
        throw PlatformException(code: 'delete_failed');
      }
      return null;
    });

    final service = PlatformVoiceRecordingService(channel: testChannel);

    await expectLater(
      service.hasPermission(),
      throwsA(
        isA<VoiceRecordingException>().having(
          (error) => error.message,
          'message',
          'Could not check microphone permission. Please try again.',
        ),
      ),
    );
    expect(
      await service.requestPermission(),
      VoiceRecordingPermissionStatus.denied,
    );
    await expectLater(
      service.startRecording(),
      throwsA(
        isA<VoiceRecordingException>().having(
          (error) => error.message,
          'message',
          'Recording could not start. Please try again.',
        ),
      ),
    );
    // Best-effort cleanup paths do not throw.
    await service.discardRecording();
    await expectLater(
      service.deleteAllTemporaryRecordings(),
      throwsA(isA<VoiceRecordingException>()),
    );
  });

  test('dispose discards once and prevents further operations', () async {
    var discardCalls = 0;
    setHandler((call) async {
      if (call.method == 'discardRecording') {
        discardCalls++;
      }
      if (call.method == 'hasPermission') {
        return 'granted';
      }
      return null;
    });

    final service = PlatformVoiceRecordingService(channel: testChannel);
    await service.dispose();
    await service.dispose();

    expect(discardCalls, 1);
    expect(
      await service.hasPermission(),
      VoiceRecordingPermissionStatus.unsupported,
    );
    expect(
      await service.requestPermission(),
      VoiceRecordingPermissionStatus.unsupported,
    );
    await expectLater(
      service.startRecording(),
      throwsA(isA<VoiceRecordingException>()),
    );
  });
}
