package com.noova.noova_finance

import android.content.Intent
import android.content.pm.ApplicationInfo
import android.os.Bundle
import android.provider.Settings
import android.view.WindowManager
import androidx.core.app.NotificationManagerCompat
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray

class MainActivity : FlutterFragmentActivity() {
    private val channelName = "noova/wallet_capture"

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Production privacy: block screenshots/recording in release builds.
        // Debug builds allow capture for store screenshots and QA evidence.
        val isDebuggable = (applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE) != 0
        if (!isDebuggable) {
            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isPermissionGranted" -> {
                        val granted = NotificationManagerCompat
                            .getEnabledListenerPackages(this)
                            .contains(packageName)
                        result.success(granted)
                    }
                    "openSettings" -> {
                        try {
                            startActivity(Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS)
                                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                            result.success(null)
                        } catch (e: Exception) {
                            result.error("open_settings_failed", e.message, null)
                        }
                    }
                    "drainQueue" -> result.success(drainQueue())
                    "setSourcePackages" -> {
                        val pkgs = call.argument<List<String>>("packages") ?: emptyList()
                        val arr = JSONArray()
                        for (p in pkgs) arr.put(p)
                        getSharedPreferences(WalletNotificationListener.PREFS, MODE_PRIVATE)
                            .edit()
                            .putString(WalletNotificationListener.KEY_PKGS, arr.toString())
                            .apply()
                        result.success(null)
                    }
                    "startLearn" -> {
                        val seconds = (call.argument<Int>("seconds") ?: 60).toLong()
                        getSharedPreferences(WalletNotificationListener.PREFS, MODE_PRIVATE)
                            .edit()
                            .putLong(
                                WalletNotificationListener.KEY_LEARN_UNTIL,
                                System.currentTimeMillis() + seconds * 1000L
                            )
                            .apply()
                        result.success(null)
                    }
                    "stopLearn" -> {
                        getSharedPreferences(WalletNotificationListener.PREFS, MODE_PRIVATE)
                            .edit()
                            .putLong(WalletNotificationListener.KEY_LEARN_UNTIL, 0L)
                            .apply()
                        result.success(null)
                    }
                    "getCustomSources" -> {
                        val s = getSharedPreferences(WalletNotificationListener.PREFS, MODE_PRIVATE)
                            .getString(WalletNotificationListener.KEY_CUSTOM_SOURCES, "[]") ?: "[]"
                        result.success(s)
                    }
                    "setCustomSources" -> {
                        val list = call.argument<List<*>>("sources") ?: emptyList<Any>()
                        val arr = JSONArray()
                        for (item in list) {
                            val m = item as? Map<*, *> ?: continue
                            val o = org.json.JSONObject()
                            o.put("package", (m["package"] ?: "").toString())
                            o.put("label", (m["label"] ?: "").toString())
                            arr.put(o)
                        }
                        getSharedPreferences(WalletNotificationListener.PREFS, MODE_PRIVATE)
                            .edit()
                            .putString(WalletNotificationListener.KEY_CUSTOM_SOURCES, arr.toString())
                            .apply()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun drainQueue(): List<Map<String, Any>> {
        val prefs = getSharedPreferences(WalletNotificationListener.PREFS, MODE_PRIVATE)
        val out = ArrayList<Map<String, Any>>()
        val raw = prefs.getString(WalletNotificationListener.KEY_EVENTS, "[]") ?: "[]"
        try {
            val arr = JSONArray(raw)
            for (i in 0 until arr.length()) {
                val o = arr.optJSONObject(i) ?: continue
                out.add(mapOf(
                    "title" to o.optString("title"),
                    "text" to o.optString("text"),
                    "package" to o.optString("package"),
                    "timestamp" to o.optLong("timestamp")
                ))
            }
        } catch (_: Exception) {
        }
        prefs.edit().putString(WalletNotificationListener.KEY_EVENTS, "[]").apply()
        return out
    }
}
