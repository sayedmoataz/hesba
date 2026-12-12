package com.hesba.hesba

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.os.Build
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale
import java.util.concurrent.TimeUnit

/**
 * The end-of-day reminder. One inexact alarm is kept for the next reminder
 * time; when it goes off, the notification shows only if nothing was logged
 * today, and the next one is armed. Flutter keeps the settings and today's
 * "logged" state in [prefs]; the alarm is re-armed after reboots, app
 * updates and time or time zone changes by [ReminderReceiver].
 */
object Reminders {
    private const val PREFS = "hesba_reminder"
    private const val ENABLED = "enabled"
    private const val MINUTE = "minute_of_day"
    private const val TITLE = "title"
    private const val BODY = "body"
    private const val LOGGED_DAY = "logged_day"
    private const val LAST_SEEN = "last_seen"
    private const val LAST_SHOWN = "last_shown"

    const val ACTION_FIRE = "com.hesba.hesba.REMINDER"
    private const val CHANNEL_ID = "daily_reminder"
    private const val NOTIFICATION_ID = 1001

    /** After this many days without opening the app, reminders stop. */
    private const val MAX_IDLE_DAYS = 7

    private fun prefs(context: Context): SharedPreferences =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    fun today(): String =
        SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Calendar.getInstance().time)

    fun configure(context: Context, enabled: Boolean, minute: Int, title: String, body: String) {
        prefs(context).edit()
            .putBoolean(ENABLED, enabled)
            .putInt(MINUTE, minute)
            .putString(TITLE, title)
            .putString(BODY, body)
            .putString(LAST_SEEN, today())
            .apply()
        schedule(context)
    }

    /** [day] is yyyy-MM-dd; only today's value matters. */
    fun setLogged(context: Context, day: String, logged: Boolean) {
        val p = prefs(context)
        val editor = p.edit().putString(LAST_SEEN, today())
        if (logged) {
            editor.putString(LOGGED_DAY, day)
        } else if (p.getString(LOGGED_DAY, null) == day) {
            editor.remove(LOGGED_DAY)
        }
        editor.apply()
    }

    /** Arms the alarm for the next reminder time, or cancels it when off. */
    fun schedule(context: Context) {
        val alarms = context.getSystemService(AlarmManager::class.java) ?: return
        val pending = firePending(context)
        val p = prefs(context)
        if (!p.getBoolean(ENABLED, false)) {
            alarms.cancel(pending)
            return
        }
        val minute = p.getInt(MINUTE, 21 * 60)
        val next = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, minute / 60)
            set(Calendar.MINUTE, minute % 60)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }
        if (!next.after(Calendar.getInstance())) next.add(Calendar.DAY_OF_MONTH, 1)
        // Inexact: no exact-alarm permission needed; may come a little late.
        alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, next.timeInMillis, pending)
    }

    /** The alarm went off: notify if today is empty, then arm the next one. */
    fun fire(context: Context) {
        val p = prefs(context)
        if (!p.getBoolean(ENABLED, false)) return
        val today = today()
        val idleDays = daysSince(p.getString(LAST_SEEN, null))
        if (idleDays > MAX_IDLE_DAYS) return // Opening the app re-arms it.
        if (p.getString(LOGGED_DAY, null) != today && p.getString(LAST_SHOWN, null) != today) {
            show(context, p.getString(TITLE, null) ?: "Hesba", p.getString(BODY, null) ?: "")
            p.edit().putString(LAST_SHOWN, today).apply()
        }
        schedule(context)
    }

    private fun daysSince(day: String?): Long {
        if (day == null) return 0
        val then = SimpleDateFormat("yyyy-MM-dd", Locale.US).parse(day) ?: return 0
        val start = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }
        return TimeUnit.MILLISECONDS.toDays(start.timeInMillis - then.time)
    }

    private fun firePending(context: Context): PendingIntent = PendingIntent.getBroadcast(
        context,
        0,
        Intent(context, ReminderReceiver::class.java).setAction(ACTION_FIRE),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    private fun show(context: Context, title: String, body: String) {
        val manager = context.getSystemService(NotificationManager::class.java) ?: return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.createNotificationChannel(
                NotificationChannel(
                    CHANNEL_ID,
                    context.getString(R.string.reminder_channel),
                    NotificationManager.IMPORTANCE_DEFAULT,
                ),
            )
        }
        // Tapping it opens quick add, like the app icon shortcut.
        val open = PendingIntent.getActivity(
            context,
            1,
            Intent(context, MainActivity::class.java)
                .setAction(MainActivity.QUICK_ADD)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(context, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context)
        }
        val notification = builder
            .setSmallIcon(R.drawable.ic_stat_hesba)
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(Notification.BigTextStyle().bigText(body))
            .setContentIntent(open)
            .setAutoCancel(true)
            .build()
        try {
            manager.notify(NOTIFICATION_ID, notification)
        } catch (_: SecurityException) {
            // Notifications were turned off for the app.
        }
    }
}
