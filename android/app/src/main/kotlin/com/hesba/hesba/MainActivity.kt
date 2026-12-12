package com.hesba.hesba

import android.Manifest
import android.app.NotificationManager
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Bridges to Flutter:
 * - hesba/launch: app shortcut and reminder taps ("Add expense"). The
 *   launch that started the app is taken once with takeLaunchAction, later
 *   ones arrive as launchAction calls.
 * - hesba/reminder: the end-of-day reminder (see [Reminders]) and the
 *   category reminders (see [CategoryReminders]).
 * - hesba/widget: what the home screen widget shows (see [HesbaWidget]).
 */
class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null
    private var pending: String? = null
    private var permissionResult: MethodChannel.Result? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        // Not on a restore: the shortcut was already handled then.
        if (savedInstanceState == null) pending = actionOf(intent)
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        channel = MethodChannel(messenger, LAUNCH_CHANNEL).apply {
            setMethodCallHandler { call, result ->
                if (call.method == "takeLaunchAction") {
                    result.success(pending)
                    pending = null
                } else {
                    result.notImplemented()
                }
            }
        }
        MethodChannel(messenger, REMINDER_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "configure" -> {
                    Reminders.configure(
                        applicationContext,
                        call.argument<Boolean>("enabled") ?: false,
                        call.argument<Int>("minuteOfDay") ?: 21 * 60,
                        call.argument<String>("title") ?: "",
                        call.argument<String>("body") ?: "",
                    )
                    result.success(null)
                }
                "setLogged" -> {
                    Reminders.setLogged(
                        applicationContext,
                        call.argument<String>("day") ?: "",
                        call.argument<Boolean>("logged") ?: false,
                    )
                    result.success(null)
                }
                "configureCategories" -> {
                    CategoryReminders.configure(
                        applicationContext,
                        call.argument<List<Map<String, Any?>>>("alarms") ?: emptyList(),
                    )
                    result.success(null)
                }
                "setLoggedCategories" -> {
                    CategoryReminders.setLogged(
                        applicationContext,
                        call.argument<String>("day") ?: "",
                        call.argument<List<Int>>("categoryIds") ?: emptyList(),
                    )
                    result.success(null)
                }
                "requestPermission" -> requestNotificationPermission(result)
                else -> result.notImplemented()
            }
        }
        MethodChannel(messenger, WIDGET_CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "update") {
                HesbaWidget.save(applicationContext, call.argument<String>("snapshot") ?: "")
                result.success(null)
            } else {
                result.notImplemented()
            }
        }
    }

    private fun notificationsEnabled(): Boolean =
        getSystemService(NotificationManager::class.java)?.areNotificationsEnabled() ?: false

    private fun requestNotificationPermission(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU ||
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) ==
            PackageManager.PERMISSION_GRANTED
        ) {
            result.success(notificationsEnabled())
            return
        }
        permissionResult?.success(false)
        permissionResult = result
        requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), PERMISSION_REQUEST)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != PERMISSION_REQUEST) return
        val granted = grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED
        permissionResult?.success(granted)
        permissionResult = null
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        val action = actionOf(intent) ?: return
        val ch = channel
        if (ch == null) pending = action else ch.invokeMethod("launchAction", action)
    }

    /** "quickAdd", or "quickAdd:<id>" from a category reminder. */
    private fun actionOf(intent: Intent?): String? {
        if (intent?.action != QUICK_ADD) return null
        val category = intent.getIntExtra(CategoryReminders.EXTRA_CATEGORY, -1)
        return if (category > 0) "quickAdd:$category" else "quickAdd"
    }

    companion object {
        const val QUICK_ADD = "com.hesba.hesba.QUICK_ADD"
        private const val LAUNCH_CHANNEL = "hesba/launch"
        private const val REMINDER_CHANNEL = "hesba/reminder"
        private const val WIDGET_CHANNEL = "hesba/widget"
        private const val PERMISSION_REQUEST = 7001
    }
}
