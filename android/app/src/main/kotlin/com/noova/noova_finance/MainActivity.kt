package com.noova.noova_finance

import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity

// FlutterFragmentActivity (no FlutterActivity): local_auth monta el
// BiometricPrompt del SO sobre un FragmentActivity; con FlutterActivity lanza
// `no_fragment_activity` en runtime (ADR-012 / plan 012 D6).
class MainActivity: FlutterFragmentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Global FLAG_SECURE: block screenshots and hide the app-switcher
        // thumbnail for the whole app, set natively so it covers the first
        // frame/splash before Dart runs (spec 011 / ADR-011 D4).
        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
    }
}
