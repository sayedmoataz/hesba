package com.hesba.hesba

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** The reminder alarms, and the system events after which it is re-armed. */
class ReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            Reminders.ACTION_FIRE -> Reminders.fire(context)
            CategoryReminders.ACTION_FIRE ->
                CategoryReminders.fire(context, intent.getIntExtra(CategoryReminders.EXTRA_ID, -1))
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_MY_PACKAGE_REPLACED,
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED -> {
                Reminders.schedule(context)
                CategoryReminders.scheduleAll(context)
            }
        }
    }
}
