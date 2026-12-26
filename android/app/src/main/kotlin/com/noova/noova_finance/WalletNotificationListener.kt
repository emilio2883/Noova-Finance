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
 * Dedup is TIME-BOUNDED (spec 045): entries in the persistent "seen" set carry a
 * timestamp and expire after SEEN_TTL_MS. This still suppresses Wallet
 * re-posting/updating the same payment within seconds/minutes, but does NOT
 * permanently block a genuinely new payment whose notification text happens to
 * match an earlier one (same merchant+amount on another occasion) — the old
 * permanent content dedup made new captures disappear after the first identical
 * one, and it survived APK updates so the feature seemed "dead".
 */
class WalletNotificationListener : NotificationListenerService() {
    companion object {
        const val PREFS = "wallet_capture"
        const val KEY_EVENTS = "events"
        const val KEY_SEEN = "seen_ids"
        const val KEY_PKGS = "source_packages"
        const val KEY_CUSTOM_SOURCES = "custom_sources"
        const val KEY_LEARN_UNTIL = "learn_until"
        const val WALLET_PKG = "com.google.android.apps.walletnfcrel"
        const val MAX_SEEN = 600
        const val SEEN_TTL_MS = 30L * 60L * 1000L // 30 minutes
    }

    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        val notification = sbn ?: return
        val prefs = getSharedPreferences(PREFS, MODE_PRIVATE)
        // Watch-list of source packages (defaults to Google Wallet if unset).
        val allow = HashSet<String>()
        try {
            val arr = JSONArray(prefs.getString(KEY_PKGS, "[]"))
            for (i in 0 until arr.length()) allow.add(arr.optString(i))
        } catch (_: Exception) {
        }
        if (allow.isEmpty()) allow.add(WALLET_PKG)
        // "Aprender fuente": while the learn window is open, capture from ANY
        // package so the user can teach a bank/wallet not in the catalog.
        val learning = System.currentTimeMillis() < prefs.getLong(KEY_LEARN_UNTIL, 0L)
        if (!allow.contains(notification.packageName) && !learning) return
        val extras = notification.notification?.extras ?: return
        val title = extras.getCharSequence(Notification.EXTRA_TITLE)?.toString() ?: ""
        val text = extras.getCharSequence(Notification.EXTRA_TEXT)?.toString()
            ?: extras.getCharSequence(Notification.EXTRA_BIG_TEXT)?.toString()
            ?: extras.getCharSequence(Notification.EXTRA_SUMMARY_TEXT)?.toString()
            ?: ""
        if (title.isBlank() && text.isBlank()) return

        // Dedup ids: notification key + title + text, and a content-only id.
        // Wallet re-posts the same payment (possibly with a new key) when the
        // next one arrives; we suppress identical content only inside a short
        // window so a later, genuinely new identical-looking payment is kept.
        val contentId = title.trim() + "|" + text.trim()
        val dedupId = notification.key + "|" + contentId
        val now = System.currentTimeMillis()
        val rawSeen = try {
            JSONArray(prefs.getString(KEY_SEEN, "[]"))
        } catch (e: Exception) {
            JSONArray()
        }
        val fresh = JSONArray()
        var recentlySeen = false
        for (i in 0 until rawSeen.length()) {
            val entry = rawSeen.optString(i)
            val sep = entry.indexOf('|')
            val ts = if (sep > 0) entry.substring(0, sep).toLongOrNull() ?: 0L else 0L
            if (now - ts > SEEN_TTL_MS) continue // drop expired (also drops old-format entries)
            fresh.put(entry)
            val id = if (sep > 0) entry.substring(sep + 1) else entry
            if (id == dedupId || id == contentId) recentlySeen = true
        }
        if (recentlySeen) {
            prefs.edit().putString(KEY_SEEN, fresh.toString()).apply()
            return // same notification re-posted/updated within the window
        }
        fresh.put("$now|$dedupId")
        fresh.put("$now|$contentId")
        while (fresh.length() > MAX_SEEN) fresh.remove(0)
        prefs.edit().putString(KEY_SEEN, fresh.toString()).apply()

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
        obj.put("package", notification.packageName)
        obj.put("timestamp", notification.postTime)
        arr.put(obj)
        while (arr.length() > 200) {
            arr.remove(0)
        }
        prefs.edit().putString(KEY_EVENTS, arr.toString()).apply()
    }
}
