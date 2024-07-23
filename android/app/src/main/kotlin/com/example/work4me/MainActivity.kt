package com.example.work4me

import io.flutter.embedding.android.FlutterFragmentActivity
import android.os.Bundle
import com.qoreid.qoreidsdk.QoreidsdkPlugin;

class MainActivity: FlutterFragmentActivity(
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        QoreidsdkPlugin.initialize(this)
    }
)
