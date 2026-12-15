import AVFoundation
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let voiceRecordingHandler = VoiceRecordingHandler()
  private var recordingChannel: FlutterMethodChannel?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    VoiceRecordingHandler.cleanupTemporaryRecordings()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let channel = FlutterMethodChannel(
      name: "speakmate_ai/recording",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else {
        result(FlutterError(code: "unavailable", message: "Recording is unavailable.", details: nil))
        return
      }
      self.voiceRecordingHandler.handle(call, result: result)
    }
    recordingChannel = channel
  }
}

private final class VoiceRecordingHandler: NSObject {
  private static let tempFilePrefix = "speakmate_voice_"
  private static let tempFileName = "speakmate_voice_temp.m4a"

  private var recorder: AVAudioRecorder?
  private var activeClipURL: URL?
  private var storedDurationMs: Int?
  private var recordingGeneration = 0

  override init() {
    super.init()
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(handleDidEnterBackground),
      name: UIApplication.didEnterBackgroundNotification,
      object: nil
    )
  }

  deinit {
    NotificationCenter.default.removeObserver(self)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "isSupported":
      result(true)
    case "hasPermission":
      result(currentPermissionStatus())
    case "requestPermission":
      requestPermission(result: result)
    case "startRecording":
      startRecording(result: result)
    case "stopRecording":
      stopRecording(result: result)
    case "discardRecording":
      discardRecording()
      result(nil)
    case "deleteAllTemporaryRecordings":
      deleteAllTemporaryRecordings(result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func currentPermissionStatus() -> String {
    switch AVAudioSession.sharedInstance().recordPermission {
    case .granted:
      return "granted"
    case .denied, .undetermined:
      return "denied"
    @unknown default:
      return "denied"
    }
  }

  private func requestPermission(result: @escaping FlutterResult) {
    let session = AVAudioSession.sharedInstance()
    switch session.recordPermission {
    case .granted:
      result("granted")
    case .denied:
      result("permanentlyDenied")
    case .undetermined:
      session.requestRecordPermission { granted in
        DispatchQueue.main.async {
          result(granted ? "granted" : "permanentlyDenied")
        }
      }
    @unknown default:
      result("denied")
    }
  }

  private func startRecording(result: @escaping FlutterResult) {
    guard currentPermissionStatus() == "granted" else {
      result(FlutterError(
        code: "permission_denied",
        message: "Microphone permission is required to record.",
        details: nil
      ))
      return
    }
    discardRecording()
    guard let url = Self.temporaryRecordingURL() else {
      result(FlutterError(
        code: "record_failed",
        message: "Recording could not start. Please try again.",
        details: nil
      ))
      return
    }
    do {
      let session = AVAudioSession.sharedInstance()
      try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
      try session.setActive(true)
      let settings: [String: Any] = [
        AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
        AVSampleRateKey: 44100.0,
        AVNumberOfChannelsKey: 1,
        AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue,
      ]
      let newRecorder = try AVAudioRecorder(url: url, settings: settings)
      guard newRecorder.prepareToRecord(), newRecorder.record() else {
        throw NSError(domain: "SpeakMateRecording", code: 1)
      }
      recorder = newRecorder
      activeClipURL = url
      storedDurationMs = nil
      recordingGeneration += 1
      let generation = recordingGeneration
      DispatchQueue.main.asyncAfter(deadline: .now() + 21.0) { [weak self] in
        guard let self = self,
              self.recordingGeneration == generation,
              let active = self.recorder,
              active.isRecording else {
          return
        }
        _ = self.finishRecordingIfNeeded()
      }
      result(nil)
    } catch {
      discardRecording()
      result(FlutterError(
        code: "record_failed",
        message: "Recording could not start. Please try again.",
        details: nil
      ))
    }
  }

  private func stopRecording(result: @escaping FlutterResult) {
    guard let url = activeClipURL else {
      result(FlutterError(
        code: "no_recording",
        message: "No recording is available.",
        details: nil
      ))
      return
    }
    guard let durationMs = finishRecordingIfNeeded(),
          FileManager.default.fileExists(atPath: url.path) else {
      discardRecording()
      result(FlutterError(
        code: "stop_failed",
        message: "Recording could not be saved. Please try again.",
        details: nil
      ))
      return
    }
    result([
      "path": url.path,
      "durationMs": durationMs,
    ])
  }

  private func finishRecordingIfNeeded() -> Int? {
    recordingGeneration += 1
    if let active = recorder {
      let durationMs = max(0, Int((active.currentTime * 1000.0).rounded()))
      if active.isRecording {
        active.stop()
      }
      recorder = nil
      storedDurationMs = durationMs
      deactivateAudioSession()
      return durationMs
    }
    return storedDurationMs
  }

  private func discardRecording() {
    recordingGeneration += 1
    if let active = recorder {
      if active.isRecording {
        active.stop()
      }
      recorder = nil
    }
    deactivateAudioSession()
    storedDurationMs = nil
    if let url = activeClipURL {
      try? FileManager.default.removeItem(at: url)
    }
    activeClipURL = nil
  }

  private func deactivateAudioSession() {
    try? AVAudioSession.sharedInstance().setActive(
      false,
      options: .notifyOthersOnDeactivation
    )
  }

  private func deleteAllTemporaryRecordings(result: @escaping FlutterResult) {
    discardRecording()
    let remaining = Self.deleteTemporaryRecordingFiles()
    if remaining {
      result(FlutterError(
        code: "delete_failed",
        message: "Could not delete temporary recordings. Please try again.",
        details: nil
      ))
      return
    }
    result(nil)
  }

  @objc private func handleDidEnterBackground() {
    discardRecording()
  }

  private static func temporaryRecordingURL() -> URL? {
    FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)
      .first?
      .appendingPathComponent(tempFileName)
  }

  static func cleanupTemporaryRecordings() {
    _ = deleteTemporaryRecordingFiles()
  }

  /// Deletes temporary clips and returns whether any clip file remains.
  private static func deleteTemporaryRecordingFiles() -> Bool {
    guard let cacheDirectory = FileManager.default.urls(
      for: .cachesDirectory,
      in: .userDomainMask
    ).first else {
      return false
    }
    guard let files = try? FileManager.default.contentsOfDirectory(
      at: cacheDirectory,
      includingPropertiesForKeys: nil
    ) else {
      return false
    }
    var hasRemaining = false
    for file in files where file.lastPathComponent.hasPrefix(tempFilePrefix) {
      guard FileManager.default.fileExists(atPath: file.path) else {
        continue
      }
      do {
        try FileManager.default.removeItem(at: file)
      } catch {
        hasRemaining = true
      }
    }
    return hasRemaining
  }
}
