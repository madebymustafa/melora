package com.example.audiobook

import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Single activity. Extends AudioServiceActivity so playback keeps running in
 * the background with media notification and lock-screen controls.
 *
 * Debug launch extras (read by `LaunchArguments` in lib/main.dart):
 *   adb shell am start -n com.example.audiobook/.MainActivity --es screen home --es theme dark
 *   adb shell am start -n com.example.audiobook/.MainActivity --ez gallery true
 */
class MainActivity : AudioServiceActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "audiobook/launch").setMethodCallHandler { call, result ->
            if (call.method == "arguments") {
                val extras = intent?.extras
                result.success(
                    mapOf(
                        "screen" to extras?.getString("screen"),
                        "theme" to extras?.getString("theme"),
                        "gallery" to (extras?.getBoolean("gallery", false) ?: false),
                    )
                )
            } else {
                result.notImplemented()
            }
        }
    }
}
