package com.example.habitlog.usage

import android.Manifest
import android.app.Activity
import android.app.job.JobInfo
import android.app.job.JobScheduler
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class NativeUsageBridge(
    private val activity: Activity,
) : MethodChannel.MethodCallHandler, EventChannel.StreamHandler {

    companion object {
        const val METHOD_CHANNEL = "com.habitlog/native_usage"
        const val EVENT_CHANNEL = "com.habitlog/native_usage_events"
        const val PREFS_NAME = "habitlog_native_state"
        const val KEY_HABITS_JSON = "habits_json"
        const val KEY_POLICY_JSON = "policy_json"
        const val KEY_LAST_COMPLETED_MS = "last_completed_ms"
        const val KEY_LAST_SUGGESTED_MS = "last_suggested_ms"

        private const val JOB_ID = 1001
        private const val PERIODIC_INTERVAL_MS = 15L * 60L * 1000L
        private const val REQUEST_CODE_NOTIFICATIONS = 4201
    }

    private var eventSink: EventChannel.EventSink? = null
    private var pendingNotificationPermissionResult: MethodChannel.Result? = null
    private var pendingInitialHabitId: String? = extractSuggestedHabitId(activity.intent)

    fun register(flutterEngine: FlutterEngine) {
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        MethodChannel(messenger, METHOD_CHANNEL).setMethodCallHandler(this)
        EventChannel(messenger, EVENT_CHANNEL).setStreamHandler(this)
    }

    fun handleNewIntent(intent: Intent?) {
        val habitId = extractSuggestedHabitId(intent) ?: return
        val sink = eventSink
        if (sink != null) {
            sink.success(mapOf("type" to "notificationTapped", "habitId" to habitId))
        } else {
            pendingInitialHabitId = habitId
        }
    }

    fun handleRequestPermissionsResult(
        requestCode: Int,
        grantResults: IntArray,
    ): Boolean {
        if (requestCode != REQUEST_CODE_NOTIFICATIONS) {
            return false
        }
        val granted = grantResults.isNotEmpty() &&
            grantResults[0] == PackageManager.PERMISSION_GRANTED
        pendingNotificationPermissionResult?.success(granted)
        pendingNotificationPermissionResult = null
        return true
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        eventSink = events
    }

    override fun onCancel(arguments: Any?) {
        eventSink = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "getPlatformCapabilities" -> {
                result.success(
                    mapOf(
                        "platform" to "android",
                        "supportsUsageStats" to true,
                        "supportsBackgroundMonitor" to true,
                    ),
                )
            }

            "checkPermissions" -> {
                result.success(
                    mapOf(
                        "usageStatsGranted" to UsageStatsAnalyzer.hasUsageStatsPermission(activity),
                        "notificationsGranted" to NotificationHelper.hasNotificationPermission(activity),
                    ),
                )
            }

            "openUsageAccessSettings" -> {
                result.success(openUsageAccessSettings())
            }

            "openAppDetailsSettings" -> {
                result.success(openAppDetailsSettings())
            }

            "requestNotificationPermission" -> {
                requestNotificationPermission(result)
            }

            "getUsageSnapshot" -> {
                if (!UsageStatsAnalyzer.hasUsageStatsPermission(activity)) {
                    result.success(
                        mapOf(
                            "screenTimeTodayMinutes" to 0,
                            "recentWindowMinutes" to 0,
                            "continuousSessionMinutes" to 0,
                            "unlockCountLastHour" to 0,
                            "capturedAtMs" to System.currentTimeMillis(),
                            "source" to "unavailable",
                            "permissionStatus" to "denied",
                        ),
                    )
                    return
                }
                val metrics = UsageStatsAnalyzer.collectMetrics(activity)
                result.success(
                    mapOf(
                        "screenTimeTodayMinutes" to metrics.screenTimeTodayMinutes,
                        "recentWindowMinutes" to metrics.recentWindowMinutes,
                        "continuousSessionMinutes" to metrics.continuousSessionMinutes,
                        "unlockCountLastHour" to metrics.unlockCountLastHour,
                        "capturedAtMs" to metrics.capturedAtMs,
                        "source" to "androidUsageStats",
                        "permissionStatus" to "granted",
                    ),
                )
            }

            "syncState" -> {
                syncState(call)
                result.success(null)
            }

            "loadState" -> {
                result.success(loadState())
            }

            "setBackgroundMonitoring" -> {
                val enabled = call.argument<Boolean>("enabled") ?: false
                result.success(setBackgroundMonitoring(enabled))
            }

            "showSuggestionNotification" -> {
                val habitId = call.argument<String>("habitId") ?: ""
                val title = call.argument<String>("title") ?: "Sugestão do HabitLog"
                val body = call.argument<String>("body") ?: ""
                val posted = NotificationHelper.showSuggestionNotification(
                    context = activity,
                    habitId = habitId,
                    title = title,
                    body = body,
                )
                result.success(posted)
            }

            "consumeInitialLaunchSuggestion" -> {
                val id = pendingInitialHabitId
                pendingInitialHabitId = null
                result.success(id)
            }

            else -> result.notImplemented()
        }
    }

    private fun openUsageAccessSettings(): Boolean {
        val appSpecific = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS).apply {
            data = Uri.fromParts("package", activity.packageName, null)
        }
        return runCatching {
            activity.startActivity(appSpecific)
            true
        }.getOrElse {
            runCatching {
                activity.startActivity(Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS))
                true
            }.getOrDefault(false)
        }
    }

    private fun openAppDetailsSettings(): Boolean {
        val detailsIntent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
            data = Uri.fromParts("package", activity.packageName, null)
        }
        return runCatching {
            activity.startActivity(detailsIntent)
            true
        }.getOrDefault(false)
    }

    private fun requestNotificationPermission(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
            result.success(true)
            return
        }
        if (NotificationHelper.hasNotificationPermission(activity)) {
            result.success(true)
            return
        }
        pendingNotificationPermissionResult?.success(false)
        pendingNotificationPermissionResult = result
        activity.requestPermissions(
            arrayOf(Manifest.permission.POST_NOTIFICATIONS),
            REQUEST_CODE_NOTIFICATIONS,
        )
    }

    private fun syncState(call: MethodCall) {
        val prefs = activity.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val editor = prefs.edit()
        val habitsJson = call.argument<String>("habitsJson")
        val policyJson = call.argument<String>("policyJson")
        val lastCompletedMs = call.argument<Number>("lastHabitCompletedAtMs")?.toLong()
        val lastSuggestedMs = call.argument<Number>("lastSuggestedAtMs")?.toLong()

        if (habitsJson != null) {
            editor.putString(KEY_HABITS_JSON, habitsJson)
        }
        if (policyJson != null) {
            editor.putString(KEY_POLICY_JSON, policyJson)
        }
        if (lastCompletedMs != null) {
            editor.putLong(KEY_LAST_COMPLETED_MS, lastCompletedMs)
        } else {
            editor.remove(KEY_LAST_COMPLETED_MS)
        }
        if (lastSuggestedMs != null) {
            editor.putLong(KEY_LAST_SUGGESTED_MS, lastSuggestedMs)
        } else {
            editor.remove(KEY_LAST_SUGGESTED_MS)
        }
        editor.apply()
    }

    private fun loadState(): Map<String, Any?> {
        val prefs = activity.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val lastCompletedMs = prefs.getLong(KEY_LAST_COMPLETED_MS, -1L)
        val lastSuggestedMs = prefs.getLong(KEY_LAST_SUGGESTED_MS, -1L)
        return mapOf(
            "habitsJson" to prefs.getString(KEY_HABITS_JSON, null),
            "policyJson" to prefs.getString(KEY_POLICY_JSON, null),
            "lastHabitCompletedAtMs" to if (lastCompletedMs > 0L) lastCompletedMs else null,
            "lastSuggestedAtMs" to if (lastSuggestedMs > 0L) lastSuggestedMs else null,
        )
    }

    private fun setBackgroundMonitoring(enabled: Boolean): Boolean {
        val scheduler = activity.getSystemService(Context.JOB_SCHEDULER_SERVICE) as? JobScheduler
            ?: return false

        if (!enabled) {
            scheduler.cancel(JOB_ID)
            return true
        }

        val component = ComponentName(activity, UsageMonitorJobService::class.java)
        val jobInfo = JobInfo.Builder(JOB_ID, component)
            .setPeriodic(PERIODIC_INTERVAL_MS)
            .setPersisted(true)
            .build()

        return scheduler.schedule(jobInfo) == JobScheduler.RESULT_SUCCESS
    }

    private fun extractSuggestedHabitId(intent: Intent?): String? {
        val raw = intent?.getStringExtra(NotificationHelper.EXTRA_SUGGESTED_HABIT_ID)
        return if (raw.isNullOrEmpty()) null else raw
    }
}
