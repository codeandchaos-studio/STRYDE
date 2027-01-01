package org.codeandchaos.stryde

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
import java.util.Locale

class StrydeWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateOne(context, appWidgetManager, appWidgetId)
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        if (intent.action == ACTION_ADD_WATER) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val currentWater = prefs.getInt("waterMl", 0)
            val pendingWater = prefs.getInt("pendingWaterMl", 0)
            prefs.edit()
                .putInt("waterMl", (currentWater + 250).coerceAtMost(12000))
                .putInt("pendingWaterMl", pendingWater + 250)
                .apply()
            updateAll(context)
        }
    }

    companion object {
        const val PREFS_NAME = "stryde_widget_prefs"
        const val ACTION_ADD_WATER = "org.codeandchaos.stryde.WIDGET_ADD_WATER"

        fun updateAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, StrydeWidgetProvider::class.java))
            for (id in ids) {
                updateOne(context, manager, id)
            }
        }

        private fun updateOne(context: Context, manager: AppWidgetManager, id: Int) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val dayNum = prefs.getInt("dayNum", 1)
            val done = prefs.getInt("done", 0)
            val total = prefs.getInt("total", 12)
            val started = prefs.getBoolean("dayStarted", false)
            val steps = prefs.getInt("steps", 0)
            val stepsTarget = prefs.getInt("stepsTarget", 8000)
            val cal = prefs.getInt("cal", 0)
            val calTarget = prefs.getInt("calTarget", 2200)
            val protein = prefs.getInt("protein", 0)
            val proteinTarget = prefs.getInt("proteinTarget", 148)
            val waterMl = prefs.getInt("waterMl", 0)
            val waterTargetMl = prefs.getInt("waterTargetMl", 3000)

            val views = RemoteViews(context.packageName, R.layout.stryde_widget)
            views.setTextViewText(R.id.wDayText, "D$dayNum")
            views.setTextViewText(R.id.wDoneText, "$done/$total")
            views.setTextViewText(
                R.id.wStepsVal,
                String.format(Locale.US, "%.1fk/%.1fk", steps / 1000.0, stepsTarget / 1000.0)
            )
            views.setTextViewText(R.id.wCalVal, "$cal/$calTarget")
            views.setTextViewText(R.id.wProtVal, "$protein/${proteinTarget}g")
            views.setTextViewText(
                R.id.wWaterVal,
                String.format(Locale.US, "%.1f/%.1fL", waterMl / 1000.0, waterTargetMl / 1000.0)
            )
            views.setTextViewText(
                R.id.wStartBtn,
                if (started) "Resume Day $dayNum" else "Start Day $dayNum"
            )

            val addWaterIntent = Intent(context, StrydeWidgetProvider::class.java).apply {
                action = ACTION_ADD_WATER
            }
            val addWaterPi = PendingIntent.getBroadcast(
                context,
                4001,
                addWaterIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.wAddWaterBtn, addWaterPi)

            val startIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP
                putExtra("stryde_action", "start_guided")
            }
            val startPi = PendingIntent.getActivity(
                context,
                4002,
                startIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.wStartBtn, startPi)

            val rootIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP
            }
            val rootPi = PendingIntent.getActivity(
                context,
                4003,
                rootIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widgetRoot, rootPi)

            manager.updateAppWidget(id, views)
        }
    }
}
