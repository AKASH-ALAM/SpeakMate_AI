package com.speakmate.speakmate_ai

import android.Manifest
import android.content.pm.PackageManager
import android.media.MediaRecorder
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import kotlin.math.max

class MainActivity : FlutterActivity() {
    private val recordingHandler = Handler(Looper.getMainLooper())
    private var channel: MethodChannel? = null
    private var recorder: MediaRecorder? = null
    private var activeClipFile: File? = null
    private var storedDurationMs: Long? = null
    private var recordingStartedAtMs: Long = 0L
    private var autoStopRunnable: Runnable? = null
    private var pendingPermissionResult: MethodChannel.Result? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        cleanupTemporaryRecordings()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val methodChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL_NAME,
        )
        channel = methodChannel
        methodChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "isSupported" -> result.success(true)
                "hasPermission" -> result.success(
                    if (hasRecordAudioPermission()) "granted" else "denied",
                )
                "requestPermission" -> requestRecordAudioPermission(result)
                "startRecording" -> startRecording(result)
                "stopRecording" -> stopRecording(result)
                "discardRecording" -> {
                    discardActiveRecording()
                    result.success(null)
                }
                "deleteAllTemporaryRecordings" -> deleteAllTemporaryRecordings(result)
                else -> result.notImplemented()
            }
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != REQUEST_RECORD_AUDIO) {
            return
        }
        val pending = pendingPermissionResult ?: return
        pendingPermissionResult = null
        val granted = grantResults.isNotEmpty() &&
            grantResults[0] == PackageManager.PERMISSION_GRANTED
        val status = when {
            granted -> "granted"
            shouldShowRequestPermissionRationale(Manifest.permission.RECORD_AUDIO) ->
                "denied"
            else -> "permanentlyDenied"
        }
        pending.success(status)
    }

    override fun onDestroy() {
        val pending = pendingPermissionResult
        pendingPermissionResult = null
        pending?.error(
            "permission_cancelled",
            "Microphone permission request was cancelled.",
            null,
        )
        discardActiveRecording()
        cleanupTemporaryRecordings()
        channel?.setMethodCallHandler(null)
        channel = null
        super.onDestroy()
    }

    private fun hasRecordAudioPermission(): Boolean {
        return checkSelfPermission(Manifest.permission.RECORD_AUDIO) ==
            PackageManager.PERMISSION_GRANTED
    }

    private fun requestRecordAudioPermission(result: MethodChannel.Result) {
        if (hasRecordAudioPermission()) {
            result.success("granted")
            return
        }
        if (pendingPermissionResult != null) {
            result.error(
                "permission_in_progress",
                "A microphone permission request is already in progress.",
                null,
            )
            return
        }
        pendingPermissionResult = result
        requestPermissions(
            arrayOf(Manifest.permission.RECORD_AUDIO),
            REQUEST_RECORD_AUDIO,
        )
    }

    private fun startRecording(result: MethodChannel.Result) {
        if (!hasRecordAudioPermission()) {
            result.error(
                "permission_denied",
                "Microphone permission is required to record.",
                null,
            )
            return
        }
        try {
            discardActiveRecording()
            val file = File(cacheDir, TEMP_FILE_NAME)
            if (file.exists()) {
                file.delete()
            }
            val newRecorder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                MediaRecorder(this)
            } else {
                @Suppress("DEPRECATION")
                MediaRecorder()
            }
            newRecorder.setAudioSource(MediaRecorder.AudioSource.MIC)
            newRecorder.setOutputFormat(MediaRecorder.OutputFormat.MPEG_4)
            newRecorder.setAudioEncoder(MediaRecorder.AudioEncoder.AAC)
            newRecorder.setAudioEncodingBitRate(96000)
            newRecorder.setAudioSamplingRate(44100)
            newRecorder.setOutputFile(file.absolutePath)
            newRecorder.prepare()
            newRecorder.start()
            recorder = newRecorder
            activeClipFile = file
            storedDurationMs = null
            recordingStartedAtMs = SystemClock.elapsedRealtime()
            val autoStop = Runnable {
                if (recorder === newRecorder) {
                    stopRecordingAndStore()
                }
            }
            autoStopRunnable = autoStop
            recordingHandler.postDelayed(autoStop, MAX_RECORDING_DURATION_MS + 1000L)
            result.success(null)
        } catch (_: Exception) {
            discardActiveRecording()
            result.error(
                "record_failed",
                "Recording could not start. Please try again.",
                null,
            )
        }
    }

    private fun stopRecording(result: MethodChannel.Result) {
        val file = activeClipFile
        val duration = storedDurationMs
        if (recorder == null && file != null && file.exists() && duration != null) {
            result.success(
                mapOf(
                    "path" to file.absolutePath,
                    "durationMs" to duration,
                ),
            )
            return
        }
        if (!stopRecordingAndStore()) {
            result.error(
                "stop_failed",
                "Recording could not be saved. Please try again.",
                null,
            )
            return
        }
        val storedFile = activeClipFile
        val storedDuration = storedDurationMs
        if (storedFile == null || !storedFile.exists() || storedDuration == null) {
            result.error(
                "stop_failed",
                "Recording could not be saved. Please try again.",
                null,
            )
            return
        }
        result.success(
            mapOf(
                "path" to storedFile.absolutePath,
                "durationMs" to storedDuration,
            ),
        )
    }

    private fun stopRecordingAndStore(): Boolean {
        cancelAutoStop()
        val currentRecorder = recorder
        if (currentRecorder == null) {
            val file = activeClipFile
            return file != null && file.exists() && storedDurationMs != null
        }
        recorder = null
        val duration = max(0L, SystemClock.elapsedRealtime() - recordingStartedAtMs)
        return try {
            currentRecorder.stop()
            storedDurationMs = duration
            currentRecorder.release()
            val file = activeClipFile
            file != null && file.exists()
        } catch (_: Exception) {
            try {
                currentRecorder.release()
            } catch (_: Exception) {
                // Recorder release is best-effort after a failed stop.
            }
            activeClipFile?.delete()
            activeClipFile = null
            storedDurationMs = null
            false
        }
    }

    private fun discardActiveRecording() {
        cancelAutoStop()
        val currentRecorder = recorder
        recorder = null
        if (currentRecorder != null) {
            try {
                currentRecorder.reset()
            } catch (_: Exception) {
                // Resetting an idle or failed recorder is best-effort.
            }
            try {
                currentRecorder.release()
            } catch (_: Exception) {
                // Recorder release is best-effort during cleanup.
            }
        }
        activeClipFile?.delete()
        activeClipFile = null
        storedDurationMs = null
        recordingStartedAtMs = 0L
    }

    private fun cancelAutoStop() {
        autoStopRunnable?.let { recordingHandler.removeCallbacks(it) }
        autoStopRunnable = null
    }

    private fun deleteAllTemporaryRecordings(result: MethodChannel.Result) {
        discardActiveRecording()
        val cache = applicationContext.cacheDir
        val remaining = cache.listFiles()?.filter { file ->
            file.isFile && file.name.startsWith(TEMP_FILE_PREFIX) && !file.delete()
        } ?: emptyList()
        if (remaining.isNotEmpty()) {
            result.error(
                "delete_failed",
                "Could not delete temporary recordings. Please try again.",
                null,
            )
            return
        }
        result.success(null)
    }

    private fun cleanupTemporaryRecordings() {
        try {
            applicationContext.cacheDir.listFiles()?.forEach { file ->
                if (file.isFile && file.name.startsWith(TEMP_FILE_PREFIX)) {
                    file.delete()
                }
            }
        } catch (_: Exception) {
            // Cache cleanup at startup is best-effort.
        }
    }

    companion object {
        private const val CHANNEL_NAME = "speakmate_ai/recording"
        private const val REQUEST_RECORD_AUDIO = 4105
        private const val MAX_RECORDING_DURATION_MS = 20000L
        private const val TEMP_FILE_PREFIX = "speakmate_voice_"
        private const val TEMP_FILE_NAME = "speakmate_voice_temp.m4a"
    }
}
