package com.hesba.hesba

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Passes app shortcut launches ("Add expense") to Flutter over the
 * hesba/launch channel: the launch that started the app is taken once with
 * takeLaunchAction, later ones arrive as launchAction calls.
 */
class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null
    private var pending: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        // Not on a restore: the shortcut was already handled then.
        if (savedInstanceState == null) pending = actionOf(intent)
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).apply {
            setMethodCallHandler { call, result ->
                if (call.method == "takeLaunchAction") {
                    result.success(pending)
                    pending = null
                } else {
                    result.notImplemented()
                }
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        val action = actionOf(intent) ?: return
        val ch = channel
        if (ch == null) pending = action else ch.invokeMethod("launchAction", action)
    }

    private fun actionOf(intent: Intent?): String? =
        if (intent?.action == QUICK_ADD) "quickAdd" else null

    companion object {
        private const val CHANNEL = "hesba/launch"
        private const val QUICK_ADD = "com.hesba.hesba.QUICK_ADD"
    }
}
