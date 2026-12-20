package com.bunleng.daybook

import android.app.ActivityManager
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.os.Build
import android.os.Process
import android.speech.SpeechRecognizer
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.TimeZone

class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        engine.platformViewsController.registry.registerViewFactory(
            "daybook/tabs", DaybookTabsFactory(engine.dartExecutor.binaryMessenger)
        )
        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        MethodChannel(engine.dartExecutor.binaryMessenger, "daybook/device")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "offlineSpeech" -> result.success(Build.VERSION.SDK_INT >= 31 &&
                        SpeechRecognizer.isOnDeviceRecognitionAvailable(this))
                    "resources" -> {
                        val ram = ActivityManager.MemoryInfo()
                        getSystemService(ActivityManager::class.java).getMemoryInfo(ram)
                        val cm = getSystemService(ConnectivityManager::class.java)
                        val caps = cm.getNetworkCapabilities(cm.activeNetwork)
                        result.success(mapOf(
                            "supported" to (Process.is64Bit() && Build.SUPPORTED_64_BIT_ABIS.contains("arm64-v8a")),
                            "free" to filesDir.usableSpace,
                            "ram" to ram.availMem,
                            "wifi" to (caps?.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) == true)
                        ))
                    }
                    "timeZone" -> result.success(TimeZone.getDefault().id)
                    "privateScreen" -> {
                        if (call.arguments == true) {
                            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        } else {
                            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
