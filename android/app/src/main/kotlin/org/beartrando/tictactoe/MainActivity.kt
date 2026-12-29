package org.beartrando.dodgepoint

import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var pcm: PcmOutput? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "dodgepoint/device").setMethodCallHandler { call, result ->
            when (call.method) {
                // Google Play проверяет сборки на устройствах Firebase Test Lab (TASK-268).
                "isTestLab" -> result.success(Settings.System.getString(contentResolver, "firebase.test.lab") == "true")
                else -> result.notImplemented()
            }
        }

        // Адаптивная музыка (TASK-279).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "dodgepoint/pcm").setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "open" -> { pcm?.close(); pcm = null; pcm = PcmOutput(call.arguments as Int); result.success(null) }
                    "write" -> { pcm?.write(call.arguments as ByteArray); result.success(null) }
                    "queued" -> result.success(pcm?.queued() ?: 0)
                    "pause" -> { pcm?.pause(call.arguments as Boolean); result.success(null) }
                    "close" -> { pcm?.close(); pcm = null; result.success(null) }
                    else -> result.notImplemented()
                }
            } catch (error: RuntimeException) {
                result.error("pcm", error.message, null)
            }
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        pcm?.close()
        pcm = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
