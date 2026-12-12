package com.hesba.hesba

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
import org.json.JSONObject
import java.util.Calendar

/**
 * Home screen widget: what can be spent today, plus a quick-add button.
 *
 * Flutter sends a snapshot with one entry per remaining day of the cycle,
 * already formatted in the app's language. Every draw picks the entry whose
 * date is today, so a late or missed redraw can't leave it a day off. It is
 * redrawn just after midnight (inexact alarm), after a reboot, an app update
 * or a time or time zone change, and when the app's data changes.
 */
class HesbaWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        renderAll(context)
    }

    override fun onEnabled(context: Context) {
        renderAll(context)
    }

    override fun onDisabled(context: Context) {
        context.getSystemService(AlarmManager::class.java)?.cancel(midnightPending(context))
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        when (intent.action) {
            ACTION_MIDNIGHT,
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_MY_PACKAGE_REPLACED,
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED -> renderAll(context)
        }
    }

    companion object {
        private const val PREFS = "hesba_widget"
        private const val SNAPSHOT = "snapshot"
        private const val ACTION_MIDNIGHT = "com.hesba.hesba.WIDGET_MIDNIGHT"

        fun save(context: Context, snapshot: String) {
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
                .edit().putString(SNAPSHOT, snapshot).apply()
            renderAll(context)
        }

        fun renderAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, HesbaWidget::class.java))
            if (ids.isEmpty()) return
            val views = render(context)
            for (id in ids) manager.updateAppWidget(id, views)
            scheduleMidnight(context)
        }

        private fun render(context: Context): RemoteViews {
            val views = RemoteViews(context.packageName, R.layout.hesba_widget)
            val raw = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
                .getString(SNAPSHOT, null)
            val snapshot = try {
                raw?.let { JSONObject(it) }
            } catch (_: Exception) {
                null
            }
            val today = Reminders.today()
            val entry = snapshot?.let { pick(it, today) }

            views.setTextViewText(R.id.widget_label, snapshot?.optString("label") ?: "")
            if (entry != null) {
                views.setTextViewText(R.id.widget_amount, entry.optString("amount"))
                views.setTextViewText(R.id.widget_detail, entry.optString("detail"))
                views.setTextColor(
                    R.id.widget_amount,
                    context.getColor(
                        if (entry.optBoolean("warn")) R.color.widget_warning else R.color.widget_primary,
                    ),
                )
            } else {
                // No cycle, or salary day came: setting up needs the app.
                views.setTextViewText(R.id.widget_amount, "")
                views.setTextViewText(
                    R.id.widget_detail,
                    snapshot?.optString("endText") ?: context.getString(R.string.app_widget_name),
                )
            }
            views.setContentDescription(R.id.widget_add, snapshot?.optString("quickAdd") ?: "")

            val open = PendingIntent.getActivity(
                context,
                10,
                Intent(context, MainActivity::class.java)
                    .setAction(Intent.ACTION_MAIN)
                    .addCategory(Intent.CATEGORY_LAUNCHER)
                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            val add = PendingIntent.getActivity(
                context,
                11,
                Intent(context, MainActivity::class.java)
                    .setAction(MainActivity.QUICK_ADD)
                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            views.setOnClickPendingIntent(R.id.widget_root, open)
            views.setOnClickPendingIntent(R.id.widget_add, if (entry != null) add else open)
            return views
        }

        /** Today's entry by date; none on or after the salary date. */
        private fun pick(snapshot: JSONObject, today: String): JSONObject? {
            val salary = snapshot.optString("salaryDate", "")
            if (salary.isNotEmpty() && today >= salary) return null
            val days = snapshot.optJSONArray("days") ?: return null
            for (i in 0 until days.length()) {
                val day = days.getJSONObject(i)
                if (day.optString("date") == today) return day
            }
            return null
        }

        private fun midnightPending(context: Context): PendingIntent = PendingIntent.getBroadcast(
            context,
            12,
            Intent(context, HesbaWidget::class.java).setAction(ACTION_MIDNIGHT),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        /** Inexact, so no exact-alarm permission; the draw compares dates anyway. */
        private fun scheduleMidnight(context: Context) {
            val alarms = context.getSystemService(AlarmManager::class.java) ?: return
            val next = Calendar.getInstance().apply {
                add(Calendar.DAY_OF_MONTH, 1)
                set(Calendar.HOUR_OF_DAY, 0)
                set(Calendar.MINUTE, 0)
                set(Calendar.SECOND, 30)
                set(Calendar.MILLISECOND, 0)
            }
            alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, next.timeInMillis, midnightPending(context))
        }
    }
}
