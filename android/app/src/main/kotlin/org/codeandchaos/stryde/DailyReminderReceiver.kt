package org.codeandchaos.stryde

import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import androidx.core.app.NotificationCompat

class DailyReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

        when (intent.action) {
            ACTION_REMINDER -> {
                val openIntent = Intent(context, MainActivity::class.java).apply {
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP
                    putExtra("stryde_action", "open_eod")
                }
                val openPi = PendingIntent.getActivity(
                    context,
                    2001,
                    openIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )

                val endDayIntent = Intent(context, MainActivity::class.java).apply {
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP
                    putExtra("stryde_action", "end_day")
                }
                val endDayPi = PendingIntent.getActivity(
                    context,
                    2002,
                    endDayIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )

                val notif = NotificationCompat.Builder(context, CHANNEL_ID)
                    .setSmallIcon(R.drawable.ic_stat_stryde)
                    .setColor(0xFF7FFA88.toInt())
                    .setContentTitle("Today's result is ready")
                    .setContentText("Tap to review your workout, meals, and water.")
                    .setPriority(NotificationCompat.PRIORITY_HIGH)
                    .setAutoCancel(true)
                    .setContentIntent(openPi)
                    .addAction(0, "End Day", endDayPi)
                    .build()

                nm.notify(NOTIF_ID, notif)
            }
            ACTION_END_DAY -> {
                nm.cancel(NOTIF_ID)
            }
        }
    }

    companion object {
        const val CHANNEL_ID = "stryde_daily_summary"
        const val NOTIF_ID = 7001
        const val ACTION_REMINDER = "org.codeandchaos.stryde.DAILY_REMINDER"
        const val ACTION_END_DAY = "org.codeandchaos.stryde.END_DAY_ACTION"
    }
}
