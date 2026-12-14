package com.example.habitlog.usage

import android.app.AppOpsManager
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.os.Build
import android.os.Process
import java.util.Calendar
import kotlin.math.max
import kotlin.math.min

data class UsageMetrics(
    val screenTimeTodayMinutes: Int,
    val recentWindowMinutes: Int,
    val continuousSessionMinutes: Int,
    val unlockCountLastHour: Int,
    val capturedAtMs: Long,
)

object UsageStatsAnalyzer {
    private const val ONE_HOUR_MS = 60L * 60L * 1000L
    private const val MAX_SESSION_GAP_MS = 2L * 60L * 1000L
    private const val MIN_CONTINUOUS_END_RECENCY_MS = 2L * 60L * 1000L

    private val eventResumed: Int
        get() = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            UsageEvents.Event.ACTIVITY_RESUMED
        } else {
            1
        }

    private val eventPaused: Int
        get() = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            UsageEvents.Event.ACTIVITY_PAUSED
        } else {
            2
        }

    private const val EVENT_SCREEN_INTERACTIVE = 15
    private const val EVENT_SCREEN_NON_INTERACTIVE = 16
    private const val EVENT_KEYGUARD_HIDDEN = 18

    fun hasUsageStatsPermission(context: Context): Boolean {
        val appOps = context.getSystemService(Context.APP_OPS_SERVICE) as? AppOpsManager
            ?: return false
        val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            appOps.unsafeCheckOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                context.packageName,
            )
        } else {
            @Suppress("DEPRECATION")
            appOps.checkOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                context.packageName,
            )
        }
        return mode == AppOpsManager.MODE_ALLOWED
    }

    fun collectMetrics(context: Context, nowMs: Long = System.currentTimeMillis()): UsageMetrics {
        val manager = context.getSystemService(Context.USAGE_STATS_SERVICE) as? UsageStatsManager
            ?: return UsageMetrics(0, 0, 0, 0, nowMs)

        val dayStartMs = startOfDayMs(nowMs)
        val oneHourAgoMs = nowMs - ONE_HOUR_MS
        val queryStartMs = min(dayStartMs, oneHourAgoMs)

        val events = manager.queryEvents(queryStartMs, nowMs)
        val intervals = mutableListOf<Pair<Long, Long>>()
        var activeStartMs: Long? = null
        var screenInteractive = false
        var unlockCountLastHour = 0

        val event = UsageEvents.Event()
        while (events.hasNextEvent()) {
            events.getNextEvent(event)
            val timestamp = event.timeStamp
            if (timestamp > nowMs) continue

            when (event.eventType) {
                EVENT_SCREEN_INTERACTIVE -> {
                    screenInteractive = true
                    if (activeStartMs == null) {
                        activeStartMs = timestamp
                    }
                    if (timestamp >= oneHourAgoMs) {
                        unlockCountLastHour++
                    }
                }

                EVENT_KEYGUARD_HIDDEN -> {
                    if (timestamp >= oneHourAgoMs) {
                        unlockCountLastHour++
                    }
                    if (activeStartMs == null) {
                        activeStartMs = timestamp
                    }
                }

                EVENT_SCREEN_NON_INTERACTIVE -> {
                    screenInteractive = false
                    val start = activeStartMs
                    if (start != null && timestamp > start) {
                        intervals.add(start to timestamp)
                    }
                    activeStartMs = null
                }

                eventResumed -> {
                    if (event.packageName != context.packageName && activeStartMs == null) {
                        activeStartMs = timestamp
                        screenInteractive = true
                    }
                }

                eventPaused -> {
                    if (!screenInteractive) {
                        val start = activeStartMs
                        if (start != null && timestamp > start) {
                            intervals.add(start to timestamp)
                        }
                        activeStartMs = null
                    }
                }
            }
        }

        val openStart = activeStartMs
        if (openStart != null && nowMs > openStart) {
            intervals.add(openStart to nowMs)
        }

        val merged = mergeIntervals(intervals)
        val screenTimeTodayMs = sumOverlap(merged, dayStartMs, nowMs)
        val recentWindowMs = sumOverlap(merged, oneHourAgoMs, nowMs)
        val continuousMs = computeContinuousSessionMs(merged, nowMs)

        return UsageMetrics(
            screenTimeTodayMinutes = (screenTimeTodayMs / 60_000L).toInt(),
            recentWindowMinutes = (recentWindowMs / 60_000L).toInt(),
            continuousSessionMinutes = (continuousMs / 60_000L).toInt(),
            unlockCountLastHour = unlockCountLastHour,
            capturedAtMs = nowMs,
        )
    }

    private fun mergeIntervals(raw: List<Pair<Long, Long>>): List<Pair<Long, Long>> {
        if (raw.isEmpty()) return emptyList()
        val sorted = raw.sortedBy { it.first }
        val merged = mutableListOf<Pair<Long, Long>>()
        var currentStart = sorted[0].first
        var currentEnd = sorted[0].second

        for (i in 1 until sorted.size) {
            val (nextStart, nextEnd) = sorted[i]
            if (nextStart <= currentEnd) {
                currentEnd = max(currentEnd, nextEnd)
            } else {
                merged.add(currentStart to currentEnd)
                currentStart = nextStart
                currentEnd = nextEnd
            }
        }
        merged.add(currentStart to currentEnd)
        return merged
    }

    private fun sumOverlap(
        intervals: List<Pair<Long, Long>>,
        windowStartMs: Long,
        windowEndMs: Long,
    ): Long {
        var total = 0L
        for ((start, end) in intervals) {
            val clampedStart = max(start, windowStartMs)
            val clampedEnd = min(end, windowEndMs)
            if (clampedEnd > clampedStart) {
                total += (clampedEnd - clampedStart)
            }
        }
        return total
    }

    private fun computeContinuousSessionMs(
        merged: List<Pair<Long, Long>>,
        nowMs: Long,
    ): Long {
        if (merged.isEmpty()) return 0L
        val last = merged.last()
        if (nowMs - last.second > MIN_CONTINUOUS_END_RECENCY_MS) {
            return 0L
        }

        var sessionStart = last.first
        val sessionEnd = last.second
        for (i in merged.size - 2 downTo 0) {
            val prev = merged[i]
            val gap = sessionStart - prev.second
            if (gap <= MAX_SESSION_GAP_MS) {
                sessionStart = prev.first
            } else {
                break
            }
        }
        return max(0L, sessionEnd - sessionStart)
    }

    private fun startOfDayMs(nowMs: Long): Long {
        val calendar = Calendar.getInstance().apply {
            timeInMillis = nowMs
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }
        return calendar.timeInMillis
    }
}
