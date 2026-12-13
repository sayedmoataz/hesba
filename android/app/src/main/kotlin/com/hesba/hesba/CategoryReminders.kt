package com.hesba.hesba

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.os.Build
import org.json.JSONArray
import org.json.JSONObject
import java.util.Calendar

/**
 * Reminders to log one category, each at its own time on chosen weekdays.
 * Every reminder keeps one inexact alarm for its next time. When it goes
 * off, the notification shows only if that category wasn't logged today;
 * tapping it opens quick add with the category picked. Flutter sends the
 * list (already translated) and today's logged categories; the alarms are
 * re-armed after reboots, app updates and time changes by [ReminderReceiver].
 */
object CategoryReminders {
    private const val PREFS = "hesba_category_reminders"
    private const val ALARMS = "alarms"
    private const val ARMED = "armed"
    private const val LOGGED_DAY = "logged_day"
    private const val LOGGED_IDS = "logged_ids"
    private const val LAST_SEEN = "last_seen"
    private const val SHOWN_PREFIX = "shown_"

    const val ACTION_FIRE = "com.hesba.hesba.CATEGORY_REMINDER"
    const val EXTRA_ID = "reminder_id"
    const val EXTRA_CATEGORY = "category_id"
    private const val CHANNEL_ID = "category_reminders"

    /** After this many days without opening the app, reminders stop. */
    private const val MAX_IDLE_DAYS = 7

    private data class Alarm(
        val id: Int,
        val categoryId: Int,
        val minuteOfDay: Int,
        val weekdays: Int,
        val title: String,
        val body: String,
    )

    private fun prefs(context: Context): SharedPreferences =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    /** [alarms] are maps with id, categoryId, minuteOfDay, weekdays, title, body. */
    fun configure(context: Context, alarms: List<Map<String, Any?>>) {
        cancelArmed(context)
        val json = JSONArray()
        for (a in alarms) {
            json.put(
                JSONObject()
                    .put("id", (a["id"] as Number).toInt())
                    .put("categoryId", (a["categoryId"] as Number).toInt())
                    .put("minuteOfDay", (a["minuteOfDay"] as Number).toInt())
                    .put("weekdays", (a["weekdays"] as Number).toInt())
                    .put("title", a["title"] as? String ?: "")
                    .put("body", a["body"] as? String ?: ""),
            )
        }
        prefs(context).edit()
            .putString(ALARMS, json.toString())
            .putString(LAST_SEEN, Reminders.today())
            .apply()
        scheduleAll(context)
    }

    /** [day] is yyyy-MM-dd; only today's value matters. */
    fun setLogged(context: Context, day: String, categoryIds: List<Int>) {
        prefs(context).edit()
            .putString(LOGGED_DAY, day)
            .putString(LOGGED_IDS, categoryIds.joinToString(","))
            .putString(LAST_SEEN, Reminders.today())
            .apply()
    }

    private fun alarms(context: Context): List<Alarm> {
        val text = prefs(context).getString(ALARMS, null) ?: return emptyList()
        return try {
            val json = JSONArray(text)
            (0 until json.length()).map { i ->
                val o = json.getJSONObject(i)
                Alarm(
                    o.getInt("id"),
                    o.getInt("categoryId"),
                    o.getInt("minuteOfDay"),
                    o.getInt("weekdays"),
                    o.optString("title"),
                    o.optString("body"),
                )
            }
        } catch (_: Exception) {
            emptyList()
        }
    }

    /** Arms every reminder's next time. */
    fun scheduleAll(context: Context) {
        val all = alarms(context)
        for (a in all) schedule(context, a)
        prefs(context).edit().putString(ARMED, all.joinToString(",") { "${it.id}" }).apply()
    }

    private fun cancelArmed(context: Context) {
        val alarmManager = context.getSystemService(AlarmManager::class.java) ?: return
        val armed = prefs(context).getString(ARMED, null).orEmpty()
        for (id in armed.split(",").mapNotNull { it.toIntOrNull() }) {
            alarmManager.cancel(firePending(context, id))
        }
        prefs(context).edit().remove(ARMED).apply()
    }

    /** Monday is bit 0, Sunday bit 6. */
    private fun isOn(alarm: Alarm, day: Calendar): Boolean {
        val mondayFirst = (day.get(Calendar.DAY_OF_WEEK) + 5) % 7
        return alarm.weekdays and (1 shl mondayFirst) != 0
    }

    private fun schedule(context: Context, alarm: Alarm) {
        val alarmManager = context.getSystemService(AlarmManager::class.java) ?: return
        if (alarm.weekdays and 0x7f == 0) return
        val now = Calendar.getInstance()
        val next = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, alarm.minuteOfDay / 60)
            set(Calendar.MINUTE, alarm.minuteOfDay % 60)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }
        while (!next.after(now) || !isOn(alarm, next)) next.add(Calendar.DAY_OF_MONTH, 1)
        // Inexact: no exact-alarm permission needed; may come a little late.
        alarmManager.setAndAllowWhileIdle(
            AlarmManager.RTC_WAKEUP,
            next.timeInMillis,
            firePending(context, alarm.id),
        )
    }

    /** Reminder [id] went off: notify unless its category was logged today. */
    fun fire(context: Context, id: Int) {
        val alarm = alarms(context).firstOrNull { it.id == id } ?: return
        val p = prefs(context)
        val today = Reminders.today()
        val idle = Reminders.daysSince(p.getString(LAST_SEEN, null)) > MAX_IDLE_DAYS
        val logged = p.getString(LOGGED_DAY, null) == today &&
            p.getString(LOGGED_IDS, null).orEmpty().split(",")
                .any { it.toIntOrNull() == alarm.categoryId }
        val shown = p.getString(SHOWN_PREFIX + id, null) == today
        // Not checked against today's weekday: the alarm was armed for a
        // chosen day, and Doze may deliver it just after midnight.
        if (!idle && !logged && !shown) {
            show(context, alarm)
            p.edit().putString(SHOWN_PREFIX + id, today).apply()
        }
        if (!idle) schedule(context, alarm) // Opening the app re-arms it.
    }

    private fun firePending(context: Context, id: Int): PendingIntent = PendingIntent.getBroadcast(
        context,
        id,
        Intent(context, ReminderReceiver::class.java)
            .setAction(ACTION_FIRE)
            .setData(Uri.parse("hesba://category-reminder/$id"))
            .putExtra(EXTRA_ID, id),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    private fun show(context: Context, alarm: Alarm) {
        val manager = context.getSystemService(NotificationManager::class.java) ?: return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.createNotificationChannel(
                NotificationChannel(
                    CHANNEL_ID,
                    context.getString(R.string.category_reminder_channel),
                    NotificationManager.IMPORTANCE_DEFAULT,
                ),
            )
        }
        // Tapping it opens quick add with the category picked.
        val open = PendingIntent.getActivity(
            context,
            NOTIFICATION_BASE + alarm.id,
            Intent(context, MainActivity::class.java)
                .setAction(MainActivity.QUICK_ADD)
                .setData(Uri.parse("hesba://quick-add/${alarm.categoryId}"))
                .putExtra(EXTRA_CATEGORY, alarm.categoryId)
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
            .setContentTitle(alarm.title)
            .setContentText(alarm.body)
            .setStyle(Notification.BigTextStyle().bigText(alarm.body))
            .setContentIntent(open)
            .setAutoCancel(true)
            .build()
        try {
            manager.notify(NOTIFICATION_BASE + alarm.id, notification)
        } catch (_: SecurityException) {
            // Notifications were turned off for the app.
        }
    }

    private const val NOTIFICATION_BASE = 2000
}
