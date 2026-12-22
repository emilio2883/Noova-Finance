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
 *
 * Dedup uses a PERSISTENT "seen" set keyed by the notification key + title +
 * text. The seen set is NOT cleared when the queue is drained, so a notification
 * that Wallet re-posts/updates (same key/content) after an earlier drain is not
 * queued again — otherwise an already-approved capture would reappear each time
 * a new payment notification arrives.
 */
class WalletNotificationListener : NotificationListenerService() {
    companion object {
        const val PREFS = "wallet_capture"
        const val KEY_EVENTS = "events"
        const val KEY_SEEN = "seen_ids"
        const val WALLET_PKG = "com.google.android.apps.walletnfcrel"
        const val MAX_SEEN = 600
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

        // Dedup id: notification key + title + text. Wallet re-posts the same
        // payment when another arrives; the key can change but the title+text
        // stay the same, so we ALSO dedup on a content-only key (spec 043).
        val contentId = title.trim() + "|" + text.trim()
        val dedupId = notification.key + "|" + contentId
        val seen = try {
            JSONArray(prefs.getString(KEY_SEEN, "[]"))
        } catch (e: Exception) {
            JSONArray()
        }
        for (i in 0 until seen.length()) {
            val s = seen.optString(i)
            if (s == dedupId || s == contentId) return // already handled earlier
        }
        seen.put(dedupId)
        seen.put(contentId)
        while (seen.length() > MAX_SEEN) seen.remove(0)
        prefs.edit().putString(KEY_SEEN, seen.toString()).apply()

        // Append to the deliverable queue (cleared on drain).
        val arr = try {
            JSONArray(prefs.getString(KEY_EVENTS, "[]"))
        } catch (e: Exception) {
            JSONArray()
        }
        val obj = JSONObject()
        obj.put("id", dedupId.hashCode().toString())
        obj.put("title", title)
        obj.put("text", text)
        obj.put("timestamp", notification.postTime)
        arr.put(obj)
        while (arr.length() > 200) {
            arr.remove(0)
        }
        prefs.edit().putString(KEY_EVENTS, arr.toString()).apply()
    }
}
