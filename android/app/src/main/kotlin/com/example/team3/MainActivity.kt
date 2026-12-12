package com.example.team3

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Ивази фон дар видеозанг (BackgroundEffects.kt).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "team3/call_background")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "set" -> result.success(
                        BackgroundEffects.set(
                            call.argument<String>("trackId") ?: "",
                            call.argument<String>("mode") ?: "none",
                        )
                    )
                    else -> result.notImplemented()
                }
            }
    }
}
