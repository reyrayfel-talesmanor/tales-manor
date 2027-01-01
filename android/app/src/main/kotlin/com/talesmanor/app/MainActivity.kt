package com.talesmanor.app

import android.os.Build
import android.os.Bundle
import android.view.KeyEvent
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugins.googlemobileads.GoogleMobileAdsPlugin

/**
 * MainActivity TALES MANOR.
 *
 * Kompatibel dengan ponsel Android dan Amazon Fire TV / Android TV:
 * - Layar TV dijaga tetap menyala saat membaca.
 * - Tombol remote (D-pad, SELECT/OK, BACK, ENTER, CENTER) diteruskan ke
 *   Flutter; Flutter memetakan KEYCODE_DPAD_* ke DirectionalFocusIntent
 *   dan KEYCODE_DPAD_CENTER/ENTER ke ActivateIntent.
 * - Tidak ada penanganan tombol yang menelan event, sehingga navigasi
 *   fokus bawaan Flutter tetap bekerja.
 */
class MainActivity : FlutterActivity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // TV: jangan biarkan layar mati saat pengguna membaca.
        if (isTelevision()) {
            window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        }
    }

    private fun isTelevision(): Boolean {
        val pm = packageManager
        val hasLeanback = pm.hasSystemFeature("android.software.leanback")
        val hasTelevision = pm.hasSystemFeature("android.hardware.type.television")
        val isFireTv = Build.MODEL?.uppercase()?.startsWith("AFT") == true
        return hasLeanback || hasTelevision || isFireTv
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Laporkan apakah perangkat ini TV (Fire TV / Android TV) ke Dart.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "talesmanor/tv")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isTv" -> result.success(isTelevision())
                    "hasTouch" -> result.success(
                        packageManager.hasSystemFeature("android.hardware.touchscreen")
                    )
                    else -> result.notImplemented()
                }
            }

        GoogleMobileAdsPlugin.registerNativeAdFactory(
            flutterEngine,
            "talesManorNative",
            ListTileNativeAdFactory(this)
        )
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        GoogleMobileAdsPlugin.unregisterNativeAdFactory(
            flutterEngine,
            "talesManorNative"
        )
        super.cleanUpFlutterEngine(flutterEngine)
    }

    /**
     * Teruskan tombol remote ke Flutter. Mengembalikan false agar Flutter
     * tetap memproses event (fokus, aktivasi, back).
     */
    override fun dispatchKeyEvent(event: KeyEvent): Boolean {
        return super.dispatchKeyEvent(event)
    }
}
