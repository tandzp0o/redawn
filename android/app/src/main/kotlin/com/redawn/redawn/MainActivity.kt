package com.redawn.redawn

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    companion object {
        private const val LAUNCHER_CHANNEL = "com.redawn.app/launcher"
        private const val UPDATER_CHANNEL = "com.redawn.app/updater"
        private const val OVERLAY_CACHED_TAG = "myCachedEngine"
    }

    private var overlayChannelBound = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        registerLauncherChannel(flutterEngine)
        registerUpdaterChannel(flutterEngine)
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

    private fun registerUpdaterChannel(engine: FlutterEngine) {
        val appCtx = applicationContext
        val pkgName = packageName
        MethodChannel(engine.dartExecutor.binaryMessenger, UPDATER_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getSupportedAbis" -> {
                        result.success(Build.SUPPORTED_ABIS.toList())
                    }
                    "canInstallPackages" -> {
                        val canInstall = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            appCtx.packageManager.canRequestPackageInstalls()
                        } else {
                            true
                        }
                        result.success(canInstall)
                    }
                    "installApk" -> {
                        val apkPath = call.argument<String>("path")
                        if (apkPath.isNullOrBlank()) {
                            result.error("INVALID_PATH", "APK path is empty", null)
                            return@setMethodCallHandler
                        }
                        val apkFile = File(apkPath)
                        if (!apkFile.exists()) {
                            result.error("NOT_FOUND", "APK file not found: $apkPath", null)
                            return@setMethodCallHandler
                        }

                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
                            !appCtx.packageManager.canRequestPackageInstalls()
                        ) {
                            val permIntent = Intent(
                                Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                                Uri.parse("package:$pkgName")
                            ).apply {
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            appCtx.startActivity(permIntent)
                            result.success("needs_permission")
                            return@setMethodCallHandler
                        }

                        try {
                            val contentUri = FileProvider.getUriForFile(
                                appCtx,
                                "$pkgName.updater.fileprovider",
                                apkFile
                            )
                            val installIntent = Intent(Intent.ACTION_VIEW).apply {
                                setDataAndType(
                                    contentUri,
                                    "application/vnd.android.package-archive"
                                )
                                addFlags(
                                    Intent.FLAG_GRANT_READ_URI_PERMISSION or
                                        Intent.FLAG_ACTIVITY_NEW_TASK
                                )
                            }
                            appCtx.startActivity(installIntent)
                            result.success("started")
                        } catch (e: Exception) {
                            result.error("INSTALL_FAILED", e.message, null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
