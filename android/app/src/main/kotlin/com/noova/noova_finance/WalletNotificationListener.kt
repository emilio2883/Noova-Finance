package com.noova.noova_finance

import android.app.Notification
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import org.json.JSONArray
import org.json.JSONObject

/**
 * Captures Google Wallet payment notifications into a small persistent local
 * queue (SharedPreferences JSON). Only this package is read; everything stays
 * on device. Dart drains the queue via MethodChannel "noova/wallet_capture".
 */
class WalletNotificationListener : NotificationListenerService() {
    companion object {
        const val PREFS = "wallet_capture"
        const val KEY_EVENTS = "events"
        const val WALLET_PKG = "com.google.android.apps.walletnfcrel"
    }

    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        val notification = sbn ?: return
        if (notification.packageName != WALLET_PKG) return
        val extras = notification.notification?.extras ?: return
        val title = extras.getCharSequence(Notification.EXTRA_TITLE)?.toString() ?: ""
        val text = extras.getCharSequence(Notification.EXTRA_TEXT)?.toString()
            ?: extras.getCharSequence(Notification.EXTRA_BIG_TEXT)?.toString()
            ?: extras.getCharSequence(Notification.EXTRA_SUMMARY_TEXT)?.toString()
            ?: ""
        if (title.isBlank() && text.isBlank()) return

        val prefs = getSharedPreferences(PREFS, MODE_PRIVATE)
        val arr = try {
            JSONArray(prefs.getString(KEY_EVENTS, "[]"))
        } catch (e: Exception) {
            JSONArray()
        }
        val minute = notification.postTime / 60000
        val id = (title + "|" + text + "|" + minute).hashCode().toString()
        for (i in 0 until arr.length()) {
            if (arr.optJSONObject(i)?.optString("id") == id) return
        }
        val obj = JSONObject()
        obj.put("id", id)
        obj.put("title", title)
        obj.put("text", text)
        obj.put("timestamp", notification.postTime)
        arr.put(obj)
        while (arr.length() > 200) {
            // Keep the most recent 200 events.
            arr.remove(0)
        }
        prefs.edit().putString(KEY_EVENTS, arr.toString()).apply()
    }
}
