package com.climatica

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import com.tiktok.TikTokBusinessSdk
import com.tiktok.TikTokBusinessSdk.TTConfig
import com.tiktok.TikTokBusinessSdk.LogLevel
import com.tiktok.TikTokBusinessSdk.TTInitCallback
import org.json.JSONObject
import android.util.Log

class MainActivity : FlutterActivity() {
  private val TIKTOK_CHANNEL = "com.climatica/tiktok_sdk"
  private val BACKGROUND_CHANNEL = "android_app_retain"
  private val TAG = "TIKTOK_DEBUG"

  override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)

    // Background Channel
    MethodChannel(
      flutterEngine.dartExecutor.binaryMessenger,
      BACKGROUND_CHANNEL
    ).setMethodCallHandler { call, result ->
      if (call.method == "sendToBackground") {
        moveTaskToBack(true)
        result.success(null)
      } else {
        result.notImplemented()
      }
    }

    // TikTok Events Channel
    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, TIKTOK_CHANNEL)
      .setMethodCallHandler { call, result ->

        when (call.method) {

          "setup_android" -> {

            val tiktokAppId = call.argument<String>("TikTokAndroidAppId")
            val accessToken = call.argument<String>("TikTokAndroidAccessToken")

            try {

              val config = TTConfig(applicationContext, accessToken)
                .setAppId("com.climatica")
                .setTTAppId(tiktokAppId)

              TikTokBusinessSdk.initializeSdk(config, object : TTInitCallback {
                override fun success() {
                  TikTokBusinessSdk.startTrack()
                  result.success(true)
                }

                override fun fail(code: Int, msg: String?) {
                  result.error("INIT_FAILED", msg, null)
                }
              })

            } catch (e: Exception) {
              result.error("SDK_ERROR", e.message, null)
            }
          }

          "sendEvent" -> {
            val eventName = call.argument<String>("eventName")
            val properties = call.argument<Map<String, Any>>("properties")

            if (eventName != null) {
              val json = JSONObject(properties ?: emptyMap<String, Any>())
              TikTokBusinessSdk.trackEvent(eventName, json)
              result.success(true)
            } else {
              result.error("EVENT_ERROR", "Event name null", null)
            }
          }

          else -> result.notImplemented()
        }
      }
  }
}
