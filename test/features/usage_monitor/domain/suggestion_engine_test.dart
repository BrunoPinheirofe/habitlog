import 'package:flutter_test/flutter_test.dart';
import 'package:habitlog/features/habits/domain/habit.dart';
import 'package:habitlog/features/usage_monitor/domain/suggestion_engine.dart';
import 'package:habitlog/features/usage_monitor/domain/suggestion_policy.dart';
import 'package:habitlog/features/usage_monitor/domain/usage_snapshot.dart';

void main() {
  const engine = SuggestionEngine();
  final now = DateTime.utc(2026, 12, 14, 15, 0);

  Habit makeHabit(String id, String name, {bool isCompleted = false}) =>
      Habit(id: id, name: name, createdAt: now, isCompleted: isCompleted);

  UsageSnapshot makeSnapshot({
    int continuous = 30,
    int recent = 30,
    UsageSource source = UsageSource.androidUsageStats,
    UsagePermissionStatus permissionStatus = UsagePermissionStatus.granted,
  }) => UsageSnapshot(
    screenTimeTodayMinutes: 90,
    recentWindowMinutes: recent,
    continuousSessionMinutes: continuous,
    unlockCountLastHour: 4,
    capturedAt: now,
    source: source,
    permissionStatus: permissionStatus,
  );

  group('SuggestionEngine', () {
    test('returns null when there are no pending habits', () {
      final result = engine.evaluate(
        snapshot: makeSnapshot(),
        habits: [makeHabit('1', 'Read', isCompleted: true)],
        policy: const SuggestionPolicy(),
        now: now,
      );

      expect(result, isNull);
    });

    test('returns null when usage telemetry is unavailable', () {
      final result = engine.evaluate(
        snapshot: UsageSnapshot.unavailable(
          capturedAt: now,
          permissionStatus: UsagePermissionStatus.denied,
        ),
        habits: [makeHabit('1', 'Read')],
        policy: const SuggestionPolicy(),
        now: now,
      );

      expect(result, isNull);
    });

    test('returns null when usage is below threshold', () {
      final result = engine.evaluate(
        snapshot: makeSnapshot(continuous: 10, recent: 12),
        habits: [makeHabit('1', 'Read')],
        policy: const SuggestionPolicy(highUsageThresholdMinutes: 25),
        now: now,
      );

      expect(result, isNull);
    });

    test('returns null when a habit was completed recently', () {
      final result = engine.evaluate(
        snapshot: makeSnapshot(continuous: 40),
        habits: [makeHabit('1', 'Read')],
        policy: const SuggestionPolicy(idleSinceLastHabitMinutes: 60),
        now: now,
        lastHabitCompletedAt: now.subtract(const Duration(minutes: 20)),
      );

      expect(result, isNull);
    });

    test('returns null while cooldown is active', () {
      final result = engine.evaluate(
        snapshot: makeSnapshot(continuous: 40),
        habits: [makeHabit('1', 'Read')],
        policy: const SuggestionPolicy(cooldownMinutes: 45),
        now: now,
        lastSuggestedAt: now.subtract(const Duration(minutes: 15)),
      );

      expect(result, isNull);
    });

    test('suggests pending habit when usage is high and user is idle', () {
      final result = engine.evaluate(
        snapshot: makeSnapshot(continuous: 32, recent: 28),
        habits: [
          makeHabit('1', 'Drink water', isCompleted: true),
          makeHabit('2', 'Read 10 pages'),
          makeHabit('3', 'Stretch'),
        ],
        policy: const SuggestionPolicy(),
        now: now,
        lastHabitCompletedAt: now.subtract(const Duration(minutes: 75)),
      );

      expect(result, isNotNull);
      expect(result!.habit.id, '2');
      expect(result.idleMinutes, 75);
      expect(result.highlightedUsageMinutes, 32);
      expect(result.isSimulated, isFalse);
    });

    test('rotates across pending habits and respects ignoreCooldown', () {
      final result = engine.evaluate(
        snapshot: makeSnapshot(
          continuous: 35,
          source: UsageSource.simulated,
          permissionStatus: UsagePermissionStatus.granted,
        ),
        habits: [makeHabit('1', 'Read'), makeHabit('2', 'Stretch')],
        policy: const SuggestionPolicy(cooldownMinutes: 45),
        now: now,
        lastSuggestedAt: now.subtract(const Duration(minutes: 5)),
        rotationIndex: 1,
        ignoreCooldown: true,
      );

      expect(result, isNotNull);
      expect(result!.habit.id, '2');
      expect(result.isSimulated, isTrue);
    });
  });
}
