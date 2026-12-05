package com.noova.noova_finance

import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity

class MainActivity: FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Global FLAG_SECURE: block screenshots and hide the app-switcher
        // thumbnail for the whole app, set natively so it covers the first
        // frame/splash before Dart runs (spec 011 / ADR-011 D4).
        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
    }
}
