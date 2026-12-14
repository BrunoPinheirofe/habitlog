import '../../habits/domain/habit.dart';

/// Output produced by [SuggestionEngine] when high phone usage and idle time align.
class TaskSuggestion {
  const TaskSuggestion({
    required this.habit,
    required this.continuousSessionMinutes,
    required this.recentWindowMinutes,
    required this.idleMinutes,
    required this.generatedAt,
    required this.isSimulated,
  });

  final Habit habit;
  final int continuousSessionMinutes;
  final int recentWindowMinutes;
  final int? idleMinutes;
  final DateTime generatedAt;
  final bool isSimulated;

  /// Dominant active usage duration in minutes for display purposes.
  int get highlightedUsageMinutes =>
      continuousSessionMinutes >= recentWindowMinutes
      ? continuousSessionMinutes
      : recentWindowMinutes;
}
