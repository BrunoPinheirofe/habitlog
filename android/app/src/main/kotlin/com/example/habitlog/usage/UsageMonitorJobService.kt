package com.example.habitlog.usage

import android.app.job.JobParameters
import android.app.job.JobService
import android.content.Context
import org.json.JSONArray
import org.json.JSONObject
import java.util.concurrent.Executors

class UsageMonitorJobService : JobService() {
    private val executor = Executors.newSingleThreadExecutor()

    override fun onStartJob(params: JobParameters?): Boolean {
        executor.execute {
            try {
                evaluateAndNotify()
            } finally {
                jobFinished(params, false)
            }
        }
        return true
    }

    override fun onStopJob(params: JobParameters?): Boolean = true

    override fun onDestroy() {
        executor.shutdownNow()
        super.onDestroy()
    }

    private fun evaluateAndNotify() {
        if (!UsageStatsAnalyzer.hasUsageStatsPermission(this)) return
        if (!NotificationHelper.hasNotificationPermission(this)) return

        val prefs = getSharedPreferences(NativeUsageBridge.PREFS_NAME, Context.MODE_PRIVATE)
        val habitsJson = prefs.getString(NativeUsageBridge.KEY_HABITS_JSON, null) ?: return
        val policyJson = prefs.getString(NativeUsageBridge.KEY_POLICY_JSON, null)
        val lastCompletedMs = prefs.getLong(NativeUsageBridge.KEY_LAST_COMPLETED_MS, -1L)
        val lastSuggestedMs = prefs.getLong(NativeUsageBridge.KEY_LAST_SUGGESTED_MS, -1L)

        val policy = policyJson?.let { runCatching { JSONObject(it) }.getOrNull() }
        val highUsageThreshold = policy?.optInt("highUsageThresholdMinutes", 25) ?: 25
        val idleThresholdMinutes = policy?.optInt("idleSinceLastHabitMinutes", 60) ?: 60
        val cooldownMinutes = policy?.optInt("cooldownMinutes", 45) ?: 45

        val nowMs = System.currentTimeMillis()
        if (lastSuggestedMs > 0L && (nowMs - lastSuggestedMs) < cooldownMinutes * 60_000L) {
            return
        }
        if (lastCompletedMs > 0L && (nowMs - lastCompletedMs) < idleThresholdMinutes * 60_000L) {
            return
        }

        val metrics = UsageStatsAnalyzer.collectMetrics(this, nowMs)
        val hasHighUsage = metrics.continuousSessionMinutes >= highUsageThreshold ||
            metrics.recentWindowMinutes >= highUsageThreshold
        if (!hasHighUsage) {
            return
        }

        val nextPending = pickNextPendingHabit(habitsJson) ?: return
        val activeMinutes = maxOf(metrics.continuousSessionMinutes, metrics.recentWindowMinutes)
        val posted = NotificationHelper.showSuggestionNotification(
            context = this,
            habitId = nextPending.first,
            title = "Hora de uma pausa produtiva",
            body = "Você usou o celular por $activeMinutes min. Que tal: ${nextPending.second}?",
        )

        if (posted) {
            prefs.edit().putLong(NativeUsageBridge.KEY_LAST_SUGGESTED_MS, nowMs).apply()
        }
    }

    private fun pickNextPendingHabit(habitsJson: String): Pair<String, String>? {
        val array = runCatching { JSONArray(habitsJson) }.getOrNull() ?: return null
        for (i in 0 until array.length()) {
            val obj = array.optJSONObject(i) ?: continue
            val isCompleted = obj.optBoolean("isCompleted", false)
            if (!isCompleted) {
                val id = obj.optString("id")
                val name = obj.optString("name")
                if (id.isNotEmpty() && name.isNotEmpty()) {
                    return id to name
                }
            }
        }
        return null
    }
}
