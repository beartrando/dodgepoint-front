package org.beartrando.dodgepoint

import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "dodgepoint/device").setMethodCallHandler { call, result ->
            when (call.method) {
                // Google Play проверяет сборки на устройствах Firebase Test Lab (TASK-268).
                "isTestLab" -> result.success(Settings.System.getString(contentResolver, "firebase.test.lab") == "true")
                else -> result.notImplemented()
            }
        }
    }
}
