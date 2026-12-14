import 'package:flutter_test/flutter_test.dart';
import 'package:habitlog/features/habits/domain/habit.dart';

void main() {
  final createdAt = DateTime.utc(2026, 1, 1);

  group('Habit', () {
    test('creates a valid habit and trims the name', () {
      final habit = Habit(id: '1', name: '  Read  ', createdAt: createdAt);

      expect(habit.id, '1');
      expect(habit.name, 'Read');
      expect(habit.createdAt, createdAt);
      expect(habit.isCompleted, isFalse);
    });

    test('rejects an empty or whitespace-only name', () {
      expect(
        () => Habit(id: '1', name: '   ', createdAt: createdAt),
        throwsArgumentError,
      );
    });

    test('rejects a name longer than 60 characters', () {
      expect(
        () => Habit(id: '1', name: 'a' * 61, createdAt: createdAt),
        throwsArgumentError,
      );
    });

    test('accepts a name with exactly 60 characters', () {
      final habit = Habit(id: '1', name: 'a' * 60, createdAt: createdAt);
      expect(habit.name.length, Habit.maxNameLength);
    });

    test('toggle returns a new habit with inverted completion', () {
      final habit = Habit(id: '1', name: 'Read', createdAt: createdAt);

      final toggled = habit.toggle();

      expect(toggled.isCompleted, isTrue);
      expect(toggled.id, habit.id);
      expect(toggled.name, habit.name);
      expect(toggled.createdAt, habit.createdAt);
      expect(habit.isCompleted, isFalse);
    });
  });
}
