//package com.inchperfy.work4me
//
//import io.flutter.embedding.android.FlutterFragmentActivity
//
//class MainActivity: FlutterFragmentActivity()


package com.inchperfy.work4me

import android.content.pm.PackageInfo
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "app_info"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "getVersion" -> {
                    val pInfo: PackageInfo = packageManager.getPackageInfo(packageName, 0)
                    result.success(pInfo.versionName)
                }

                "getBuildNumber" -> {
                    val pInfo: PackageInfo = packageManager.getPackageInfo(packageName, 0)
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                        result.success(pInfo.longVersionCode.toString())
                    } else {
                        result.success(pInfo.versionCode.toString())
                    }
                }

                else -> result.notImplemented()
            }
        }
    }
}
