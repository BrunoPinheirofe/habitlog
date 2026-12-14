import '../../habits/domain/habit.dart';
import 'suggestion_policy.dart';
import 'task_suggestion.dart';
import 'usage_snapshot.dart';

/// Pure domain evaluator that decides whether to suggest a pending [Habit].
class SuggestionEngine {
  const SuggestionEngine();

  /// Evaluates telemetry, pending habits, idle duration and cooldown.
  TaskSuggestion? evaluate({
    required UsageSnapshot snapshot,
    required List<Habit> habits,
    required SuggestionPolicy policy,
    required DateTime now,
    DateTime? lastHabitCompletedAt,
    DateTime? lastSuggestedAt,
    int rotationIndex = 0,
    bool ignoreCooldown = false,
  }) {
    final pending = habits.where((habit) => !habit.isCompleted).toList();
    if (pending.isEmpty) {
      return null;
    }

    if (!snapshot.hasUsableTelemetry) {
      return null;
    }

    final hasHighUsage =
        snapshot.continuousSessionMinutes >= policy.highUsageThresholdMinutes ||
        snapshot.recentWindowMinutes >= policy.highUsageThresholdMinutes;
    if (!hasHighUsage) {
      return null;
    }

    final int? idleMinutes = lastHabitCompletedAt == null
        ? null
        : now.difference(lastHabitCompletedAt).inMinutes;
    if (idleMinutes != null && idleMinutes < policy.idleSinceLastHabitMinutes) {
      return null;
    }

    if (!ignoreCooldown && lastSuggestedAt != null) {
      final elapsedSinceLastSuggestion = now
          .difference(lastSuggestedAt)
          .inMinutes;
      if (elapsedSinceLastSuggestion < policy.cooldownMinutes) {
        return null;
      }
    }

    final safeIndex = rotationIndex % pending.length;
    return TaskSuggestion(
      habit: pending[safeIndex],
      continuousSessionMinutes: snapshot.continuousSessionMinutes,
      recentWindowMinutes: snapshot.recentWindowMinutes,
      idleMinutes: idleMinutes,
      generatedAt: now,
      isSimulated: snapshot.source == UsageSource.simulated,
    );
  }
}
