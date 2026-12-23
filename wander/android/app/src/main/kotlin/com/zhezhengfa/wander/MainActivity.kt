package com.zhezhengfa.wander

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            TTS_SETTINGS_CHANNEL,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                METHOD_OPEN_TTS_SETTINGS -> {
                    result.success(openTtsSettings())
                }

                else -> result.notImplemented()
            }
        }
    }

    private fun openTtsSettings(): Boolean {
        // 部分厂商没有公开该常量，直接使用系统 TTS 设置页的 action。
        val ttsIntent = Intent("com.android.settings.TTS_SETTINGS")
        try {
            startActivity(ttsIntent)
            return true
        } catch (_: ActivityNotFoundException) {
            // 部分厂商没有独立 TTS 设置页，退回当前应用的系统设置页。
        }

        return try {
            val appDetails = Intent(
                Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                Uri.fromParts("package", packageName, null),
            )
            startActivity(appDetails)
            true
        } catch (_: ActivityNotFoundException) {
            false
        }
    }

    private companion object {
        const val TTS_SETTINGS_CHANNEL = "wander/tts_settings"
        const val METHOD_OPEN_TTS_SETTINGS = "openTtsSettings"
    }
}
