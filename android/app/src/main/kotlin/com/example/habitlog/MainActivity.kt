package com.example.habitlog

import android.content.Intent
import com.example.habitlog.usage.NativeUsageBridge
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var nativeUsageBridge: NativeUsageBridge? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val bridge = NativeUsageBridge(this)
        bridge.register(flutterEngine)
        nativeUsageBridge = bridge
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        nativeUsageBridge?.handleNewIntent(intent)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        val handled = nativeUsageBridge?.handleRequestPermissionsResult(
            requestCode = requestCode,
            grantResults = grantResults,
        ) ?: false
        if (!handled) {
            super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        }
    }
}
