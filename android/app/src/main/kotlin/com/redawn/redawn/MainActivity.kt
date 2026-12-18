package com.redawn.redawn

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val LAUNCHER_CHANNEL = "com.redawn.app/launcher"
        private const val OVERLAY_CACHED_TAG = "myCachedEngine"
    }

    private var overlayChannelBound = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        registerLauncherChannel(flutterEngine)
        bindOverlayLauncherIfReady()
    }

    override fun onResume() {
        super.onResume()
        bindOverlayLauncherIfReady()
    }

    private fun bindOverlayLauncherIfReady() {
        if (overlayChannelBound) return
        val overlayEngine = FlutterEngineCache.getInstance().get(OVERLAY_CACHED_TAG) ?: return
        registerLauncherChannel(overlayEngine)
        overlayChannelBound = true
    }

    private fun registerLauncherChannel(engine: FlutterEngine) {
        val appCtx = applicationContext
        val pkgName = packageName
        MethodChannel(engine.dartExecutor.binaryMessenger, LAUNCHER_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "bringToFront") {
                    val launchIntent =
                        appCtx.packageManager.getLaunchIntentForPackage(pkgName)
                            ?: Intent(appCtx, MainActivity::class.java)
                    launchIntent.addFlags(
                        Intent.FLAG_ACTIVITY_NEW_TASK or
                            Intent.FLAG_ACTIVITY_REORDER_TO_FRONT or
                            Intent.FLAG_ACTIVITY_SINGLE_TOP
                    )
                    appCtx.startActivity(launchIntent)
                    result.success(true)
                } else {
                    result.notImplemented()
                }
            }
    }
}
