package org.codeandchaos.stryde

import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import androidx.core.app.NotificationCompat

class SundayCheckInReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != ACTION_SUNDAY_REMINDER) return
        val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

        val openIntent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP
            putExtra("stryde_action", "open_body")
        }
        val openPi = PendingIntent.getActivity(
            context,
            3001,
            openIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val notif = NotificationCompat.Builder(context, CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_stat_stryde)
            .setColor(0xFF7FFA88.toInt())
            .setContentTitle("Sunday Body Check-In")
            .setContentText("Upload Front, Back, and Side photos plus Chest and Waist sizes.")
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setAutoCancel(true)
            .setContentIntent(openPi)
            .build()

        nm.notify(NOTIF_ID, notif)
    }

    companion object {
        const val CHANNEL_ID = "stryde_sunday_checkin"
        const val NOTIF_ID = 7002
        const val ACTION_SUNDAY_REMINDER = "org.codeandchaos.stryde.SUNDAY_CHECKIN_REMINDER"
    }
}
