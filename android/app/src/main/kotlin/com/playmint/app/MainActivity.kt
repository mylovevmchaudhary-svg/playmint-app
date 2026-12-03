package com.playmint.app

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val shareChannel = "com.playmint.app/share"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, shareChannel)
            .setMethodCallHandler { call, result ->
                if (call.method == "shareText") {
                    val text = call.argument<String>("text")
                    val subject = call.argument<String>("subject") ?: "Join me on PlayMint!"
                    if (text.isNullOrBlank()) {
                        result.error("INVALID_ARGS", "Share text cannot be empty.", null)
                    } else {
                        val sendIntent = Intent().apply {
                            action = Intent.ACTION_SEND
                            putExtra(Intent.EXTRA_SUBJECT, subject)
                            putExtra(Intent.EXTRA_TEXT, text)
                            type = "text/plain"
                        }
                        val chooser = Intent.createChooser(sendIntent, "Share via")
                        startActivity(chooser)
                        result.success(true)
                    }
                } else {
                    result.notImplemented()
                }
            }
    }
}
