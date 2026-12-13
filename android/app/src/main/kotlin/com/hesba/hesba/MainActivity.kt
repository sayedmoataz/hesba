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
 * - hesba/files: saving and opening a backup file with the system picker.
 */
class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null
    private var pending: String? = null
    private var permissionResult: MethodChannel.Result? = null
    private var fileResult: MethodChannel.Result? = null
    private var pendingText: String? = null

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
        MethodChannel(messenger, FILES_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "save" -> saveFile(
                    call.argument<String>("name") ?: "hesba-backup.json",
                    call.argument<String>("text") ?: "",
                    result,
                )
                "open" -> openFile(result)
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

    /** Asks where to save [text] with the system's file picker. */
    private fun saveFile(name: String, text: String, result: MethodChannel.Result) {
        // Never write a backup that restoring would refuse.
        if (text.toByteArray(Charsets.UTF_8).size > MAX_FILE_BYTES) {
            result.error("tooLarge", null, null)
            return
        }
        if (fileResult != null) {
            result.error("busy", "A file picker is already open", null)
            return
        }
        fileResult = result
        pendingText = text
        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("application/json")
            .putExtra(Intent.EXTRA_TITLE, name)
        startPicker(intent, SAVE_REQUEST)
    }

    /** Lets the user pick a file and reads it as text. */
    private fun openFile(result: MethodChannel.Result) {
        if (fileResult != null) {
            result.error("busy", "A file picker is already open", null)
            return
        }
        fileResult = result
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("*/*")
            .putExtra(Intent.EXTRA_MIME_TYPES, arrayOf("application/json", "text/plain", "application/octet-stream"))
        startPicker(intent, OPEN_REQUEST)
    }

    private fun startPicker(intent: Intent, request: Int) {
        try {
            @Suppress("DEPRECATION")
            startActivityForResult(intent, request)
        } catch (e: Exception) {
            finishFile { it.error("unavailable", e.message, null) }
        }
    }

    private fun finishFile(reply: (MethodChannel.Result) -> Unit) {
        val r = fileResult ?: return
        fileResult = null
        pendingText = null
        reply(r)
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != SAVE_REQUEST && requestCode != OPEN_REQUEST) return
        val uri = data?.data
        if (resultCode != RESULT_OK || uri == null) {
            // Cancelled: false for save, null for open.
            finishFile { it.success(if (requestCode == SAVE_REQUEST) false else null) }
            return
        }
        val text = pendingText
        Thread {
            try {
                if (requestCode == SAVE_REQUEST) {
                    contentResolver.openOutputStream(uri, "wt")!!.use { out ->
                        out.write((text ?: "").toByteArray(Charsets.UTF_8))
                    }
                    runOnUiThread { finishFile { it.success(true) } }
                } else {
                    val read = contentResolver.openInputStream(uri)!!.use { input ->
                        readAtMost(input, MAX_FILE_BYTES)?.toString(Charsets.UTF_8)
                    }
                    runOnUiThread {
                        finishFile {
                            if (read == null) it.error("tooLarge", null, null) else it.success(read)
                        }
                    }
                }
            } catch (e: Exception) {
                runOnUiThread { finishFile { it.error("io", e.message, null) } }
            }
        }.start()
    }

    /** The whole stream, or null once it passes [limit] bytes. */
    private fun readAtMost(input: java.io.InputStream, limit: Int): ByteArray? {
        val out = java.io.ByteArrayOutputStream()
        val buffer = ByteArray(64 * 1024)
        while (true) {
            val n = input.read(buffer)
            if (n < 0) return out.toByteArray()
            if (out.size() + n > limit) return null
            out.write(buffer, 0, n)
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
        private const val FILES_CHANNEL = "hesba/files"
        private const val SAVE_REQUEST = 7101
        private const val OPEN_REQUEST = 7102
        private const val MAX_FILE_BYTES = 64 * 1024 * 1024
        private const val PERMISSION_REQUEST = 7001
    }
}
