package org.codeandchaos.stryde

import android.app.AlarmManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import android.provider.Settings
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject
import java.io.File
import java.io.FileOutputStream
import java.net.HttpURLConnection
import java.net.URL
import java.util.Calendar
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val channelName = "org.codeandchaos.stryde/device"
    private var launchAction: String? = null
    private lateinit var deviceChannel: MethodChannel
    private val ioExecutor = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())
    private var pendingApkFile: File? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        ensureChannel()
        launchAction = intent?.getStringExtra("stryde_action")

        deviceChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
        deviceChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "scheduleDailySummary" -> {
                    val hour = call.argument<Int>("hour") ?: 22
                    val minute = call.argument<Int>("minute") ?: 0
                    val enabled = call.argument<Boolean>("enabled") ?: true
                    scheduleDailyReminder(this, hour, minute, enabled)
                    result.success(true)
                }
                "scheduleSundayCheckIn" -> {
                    val enabled = call.argument<Boolean>("enabled") ?: true
                    scheduleSundayReminder(this, enabled)
                    result.success(true)
                }
                "updateWidget" -> {
                    val prefs = getSharedPreferences(StrydeWidgetProvider.PREFS_NAME, Context.MODE_PRIVATE)
                    prefs.edit()
                        .putInt("dayNum", call.argument<Int>("dayNum") ?: 1)
                        .putInt("done", call.argument<Int>("done") ?: 0)
                        .putInt("total", call.argument<Int>("total") ?: 12)
                        .putBoolean("dayStarted", call.argument<Boolean>("dayStarted") ?: false)
                        .putInt("steps", call.argument<Int>("steps") ?: 0)
                        .putInt("stepsTarget", call.argument<Int>("stepsTarget") ?: 8000)
                        .putInt("cal", call.argument<Int>("cal") ?: 0)
                        .putInt("calTarget", call.argument<Int>("calTarget") ?: 2200)
                        .putInt("protein", call.argument<Int>("protein") ?: 0)
                        .putInt("proteinTarget", call.argument<Int>("proteinTarget") ?: 148)
                        .putInt("waterMl", call.argument<Int>("waterMl") ?: 0)
                        .putInt("waterTargetMl", call.argument<Int>("waterTargetMl") ?: 3000)
                        .apply()
                    StrydeWidgetProvider.updateAll(this)
                    result.success(true)
                }
                "consumeWidgetWater" -> {
                    val prefs = getSharedPreferences(StrydeWidgetProvider.PREFS_NAME, Context.MODE_PRIVATE)
                    val pending = prefs.getInt("pendingWaterMl", 0)
                    if (pending > 0) {
                        prefs.edit().putInt("pendingWaterMl", 0).apply()
                    }
                    result.success(pending)
                }
                "vibrate" -> {
                    val ms = (call.argument<Int>("ms") ?: 120).toLong()
                    triggerVibration(ms)
                    result.success(true)
                }
                "consumeLaunchAction" -> {
                    val action = launchAction
                    launchAction = null
                    result.success(action)
                }
                "getAppVersion" -> {
                    result.success(installedVersionName())
                }
                "checkForUpdate" -> {
                    val repo = call.argument<String>("repo") ?: "codeandchaos-studio/STRYDE"
                    ioExecutor.execute {
                        val response = fetchLatestRelease(repo)
                        mainHandler.post { result.success(response) }
                    }
                }
                "downloadAndInstallUpdate" -> {
                    val url = call.argument<String>("url") ?: ""
                    if (url.isBlank()) {
                        result.success(mapOf("status" to "error", "message" to "Missing download link"))
                        return@setMethodCallHandler
                    }
                    ioExecutor.execute {
                        val res = downloadUpdateApk(url)
                        mainHandler.post { result.success(res) }
                    }
                }
                "installPendingUpdate" -> {
                    val f = pendingApkFile ?: File(cacheDir, "updates/stryde-update.apk")
                    val status = launchPackageInstaller(f)
                    result.success(status)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        launchAction = intent.getStringExtra("stryde_action")
    }

    override fun onDestroy() {
        ioExecutor.shutdownNow()
        super.onDestroy()
    }

    private fun installedVersionName(): String {
        return try {
            val info = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                packageManager.getPackageInfo(packageName, PackageManager.PackageInfoFlags.of(0))
            } else {
                @Suppress("DEPRECATION")
                packageManager.getPackageInfo(packageName, 0)
            }
            info.versionName ?: "1.0.0"
        } catch (_: Exception) {
            "1.0.0"
        }
    }

    private fun isNewerVersion(remote: String, current: String): Boolean {
        val rParts = remote.trim().removePrefix("v").removePrefix("V").split(".").map { it.filter { c -> c.isDigit() }.toIntOrNull() ?: 0 }
        val cParts = current.trim().removePrefix("v").removePrefix("V").split(".").map { it.filter { c -> c.isDigit() }.toIntOrNull() ?: 0 }
        val maxLen = maxOf(rParts.size, cParts.size)
        for (i in 0 until maxLen) {
            val r = if (i < rParts.size) rParts[i] else 0
            val c = if (i < cParts.size) cParts[i] else 0
            if (r > c) return true
            if (r < c) return false
        }
        return false
    }

    private fun fetchLatestRelease(repo: String): Map<String, Any> {
        return try {
            val conn = (URL("https://api.github.com/repos/$repo/releases/latest").openConnection() as HttpURLConnection).apply {
                requestMethod = "GET"
                connectTimeout = 7000
                readTimeout = 7000
                setRequestProperty("Accept", "application/vnd.github+json")
                setRequestProperty("User-Agent", "STRYDE-Android")
            }
            val code = conn.responseCode
            if (code !in 200..299) {
                return mapOf("available" to false, "ok" to false)
            }
            val body = conn.inputStream.bufferedReader().use { it.readText() }
            conn.disconnect()

            val json = JSONObject(body)
            val tag = json.optString("tag_name", "").trim()
            val current = installedVersionName()
            if (tag.isBlank() || !isNewerVersion(tag, current)) {
                return mapOf("available" to false, "ok" to true)
            }

            val assets = json.optJSONArray("assets")
            val isArm64 = Build.SUPPORTED_ABIS.any { it == "arm64-v8a" }
            var armUrl = ""
            var universalUrl = ""
            if (assets != null) {
                for (i in 0 until assets.length()) {
                    val asset = assets.optJSONObject(i) ?: continue
                    val name = asset.optString("name", "")
                    val url = asset.optString("browser_download_url", "")
                    if (!name.endsWith(".apk", ignoreCase = true) || url.isBlank()) continue
                    if (name.contains("arm64-v8a", ignoreCase = true)) {
                        armUrl = url
                    } else if (universalUrl.isBlank()) {
                        universalUrl = url
                    }
                }
            }
            val downloadUrl = if (isArm64 && armUrl.isNotBlank()) armUrl else (universalUrl.ifBlank { armUrl })
            if (downloadUrl.isBlank()) {
                return mapOf("available" to false, "ok" to true)
            }
            mapOf("available" to true, "ok" to true, "downloadUrl" to downloadUrl)
        } catch (_: Exception) {
            mapOf("available" to false, "ok" to false)
        }
    }

    private fun openFollowRedirects(urlStr: String): HttpURLConnection {
        var current = urlStr
        var redirects = 0
        while (redirects < 6) {
            val conn = (URL(current).openConnection() as HttpURLConnection).apply {
                instanceFollowRedirects = false
                connectTimeout = 15000
                readTimeout = 30000
                setRequestProperty("User-Agent", "STRYDE-Android")
            }
            val code = conn.responseCode
            if (code in 300..399) {
                val loc = conn.getHeaderField("Location") ?: return conn
                conn.disconnect()
                current = loc
                redirects += 1
            } else {
                return conn
            }
        }
        return URL(current).openConnection() as HttpURLConnection
    }

    private fun downloadUpdateApk(urlStr: String): Map<String, Any> {
        return try {
            val dir = File(cacheDir, "updates")
            if (!dir.exists()) dir.mkdirs()
            val outFile = File(dir, "stryde-update.apk")
            if (outFile.exists()) outFile.delete()

            val conn = openFollowRedirects(urlStr)
            if (conn.responseCode !in 200..299) {
                conn.disconnect()
                return mapOf("status" to "error", "message" to "Could not download update.")
            }

            val totalBytes = conn.contentLengthLong
            var downloaded = 0L
            var lastPct = -1

            conn.inputStream.use { input ->
                FileOutputStream(outFile).use { output ->
                    val buf = ByteArray(16 * 1024)
                    while (true) {
                        val read = input.read(buf)
                        if (read <= 0) break
                        output.write(buf, 0, read)
                        downloaded += read
                        if (totalBytes > 0) {
                            val pct = ((downloaded * 100) / totalBytes).toInt().coerceIn(0, 100)
                            if (pct != lastPct) {
                                lastPct = pct
                                mainHandler.post {
                                    deviceChannel.invokeMethod("onUpdateProgress", mapOf("percent" to pct))
                                }
                            }
                        }
                    }
                    output.flush()
                }
            }
            conn.disconnect()
            pendingApkFile = outFile

            val installStatus = launchPackageInstaller(outFile)
            mapOf("status" to installStatus)
        } catch (_: Exception) {
            mapOf("status" to "error", "message" to "Download failed. Please try again.")
        }
    }

    private fun launchPackageInstaller(apkFile: File): String {
        if (!apkFile.exists() || apkFile.length() == 0L) return "error"
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && !packageManager.canRequestPackageInstalls()) {
                val settingsIntent = Intent(
                    Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                    Uri.parse("package:$packageName")
                ).apply {
                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                }
                startActivity(settingsIntent)
                return "permission_needed"
            }

            val uri = FileProvider.getUriForFile(this, "$packageName.fileprovider", apkFile)
            val installIntent = Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(uri, "application/vnd.android.package-archive")
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            startActivity(installIntent)
            "installing"
        } catch (_: Exception) {
            "error"
        }
    }

    private fun ensureChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                DailyReminderReceiver.CHANNEL_ID,
                "Daily Summary",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "Daily workout and nutrition wrap-up reminder"
            }
            val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            nm.createNotificationChannel(channel)

            val sundayChannel = NotificationChannel(
                SundayCheckInReceiver.CHANNEL_ID,
                "Sunday Body Check-In",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "Weekly Sunday progress photo and measurement reminder"
            }
            nm.createNotificationChannel(sundayChannel)
        }
    }

    private fun triggerVibration(ms: Long) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val vm = getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as VibratorManager
            vm.defaultVibrator.vibrate(VibrationEffect.createOneShot(ms, VibrationEffect.DEFAULT_AMPLITUDE))
        } else {
            @Suppress("DEPRECATION")
            val v = getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                v.vibrate(VibrationEffect.createOneShot(ms, VibrationEffect.DEFAULT_AMPLITUDE))
            } else {
                @Suppress("DEPRECATION")
                v.vibrate(ms)
            }
        }
    }

    companion object {
        fun scheduleDailyReminder(context: Context, hour: Int, minute: Int, enabled: Boolean) {
            val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val intent = Intent(context, DailyReminderReceiver::class.java).apply {
                action = DailyReminderReceiver.ACTION_REMINDER
            }
            val pi = PendingIntent.getBroadcast(
                context,
                1001,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            am.cancel(pi)
            if (!enabled) return

            val cal = Calendar.getInstance().apply {
                set(Calendar.HOUR_OF_DAY, hour)
                set(Calendar.MINUTE, minute)
                set(Calendar.SECOND, 0)
                set(Calendar.MILLISECOND, 0)
                if (before(Calendar.getInstance())) {
                    add(Calendar.DAY_OF_YEAR, 1)
                }
            }

            am.setInexactRepeating(
                AlarmManager.RTC_WAKEUP,
                cal.timeInMillis,
                AlarmManager.INTERVAL_DAY,
                pi
            )
        }

        fun scheduleSundayReminder(context: Context, enabled: Boolean) {
            val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val intent = Intent(context, SundayCheckInReceiver::class.java).apply {
                action = SundayCheckInReceiver.ACTION_SUNDAY_REMINDER
            }
            val pi = PendingIntent.getBroadcast(
                context,
                1002,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            am.cancel(pi)
            if (!enabled) return

            val cal = Calendar.getInstance().apply {
                set(Calendar.DAY_OF_WEEK, Calendar.SUNDAY)
                set(Calendar.HOUR_OF_DAY, 10)
                set(Calendar.MINUTE, 0)
                set(Calendar.SECOND, 0)
                set(Calendar.MILLISECOND, 0)
                if (before(Calendar.getInstance())) {
                    add(Calendar.DAY_OF_YEAR, 7)
                }
            }

            am.setInexactRepeating(
                AlarmManager.RTC_WAKEUP,
                cal.timeInMillis,
                AlarmManager.INTERVAL_DAY * 7,
                pi
            )
        }
    }
}
