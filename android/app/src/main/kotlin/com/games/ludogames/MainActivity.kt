package com.games.ludogames

import androidx.core.content.pm.PackageInfoCompat
import android.content.Intent
import android.net.Uri
import com.google.android.play.core.appupdate.AppUpdateManagerFactory
import com.google.android.play.core.install.model.UpdateAvailability
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        if (!hasFocus) return
        val display = window.decorView.display ?: return
        val current = display.mode
        val rate = display.supportedModes
            .filter { it.physicalWidth == current.physicalWidth &&
                it.physicalHeight == current.physicalHeight && it.refreshRate <= 120.1f }
            .maxOfOrNull { it.refreshRate } ?: return
        if (rate > 60.1f && rate >= current.refreshRate && window.attributes.preferredRefreshRate != rate) {
            window.attributes = window.attributes.apply { preferredRefreshRate = rate }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.games.ludogames/play")
            .setMethodCallHandler { call, reply ->
                when (call.method) {
                    "available" -> {
                        val prefs = getSharedPreferences("play_gate", MODE_PRIVATE)
                        val installed = PackageInfoCompat.getLongVersionCode(packageManager.getPackageInfo(packageName, 0))
                        val cached = prefs.getInt("required", 0) > installed
                        AppUpdateManagerFactory.create(this).appUpdateInfo
                            .addOnSuccessListener { info ->
                                if (info.updateAvailability() == UpdateAvailability.UNKNOWN) {
                                    reply.success(cached)
                                    return@addOnSuccessListener
                                }
                                val available = info.updateAvailability() in listOf(
                                    UpdateAvailability.UPDATE_AVAILABLE,
                                    UpdateAvailability.DEVELOPER_TRIGGERED_UPDATE_IN_PROGRESS
                                ) && info.availableVersionCode() > installed
                                if (available) prefs.edit().putInt("required", info.availableVersionCode()).apply()
                                else prefs.edit().remove("required").apply()
                                reply.success(available)
                            }
                            .addOnFailureListener { reply.success(cached) }
                    }
                    "store" -> {
                        val market = Intent(Intent.ACTION_VIEW, Uri.parse("market://details?id=$packageName"))
                            .setPackage("com.android.vending")
                        val web = Intent(Intent.ACTION_VIEW, Uri.parse("https://play.google.com/store/apps/details?id=$packageName"))
                        reply.success(runCatching { startActivity(market) }
                            .recoverCatching { startActivity(web) }.isSuccess)
                    }
                    else -> reply.notImplemented()
                }
            }
    }
}
