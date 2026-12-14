import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitlog/features/habits/domain/habit.dart';
import 'package:habitlog/features/habits/presentation/habit_tile.dart';

void main() {
  final createdAt = DateTime.utc(2026, 1, 1);

  Widget wrap(Widget child) => MaterialApp(
    theme: ThemeData(useMaterial3: true),
    home: Scaffold(body: child),
  );

  testWidgets('shows an unchecked checkbox for a pending habit', (
    tester,
  ) async {
    final habit = Habit(id: '1', name: 'Read', createdAt: createdAt);

    await tester.pumpWidget(wrap(HabitTile(habit: habit, onToggle: (_) {})));

    expect(find.text('Read'), findsOneWidget);
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);
  });

  testWidgets('shows a checked checkbox for a completed habit', (tester) async {
    final habit = Habit(
      id: '1',
      name: 'Read',
      createdAt: createdAt,
      isCompleted: true,
    );

    await tester.pumpWidget(wrap(HabitTile(habit: habit, onToggle: (_) {})));

    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
  });

  testWidgets('calls onToggle with the toggled habit', (tester) async {
    final habit = Habit(id: '1', name: 'Read', createdAt: createdAt);
    Habit? received;

    await tester.pumpWidget(
      wrap(HabitTile(habit: habit, onToggle: (value) => received = value)),
    );
    await tester.tap(find.byType(Checkbox));
    await tester.pump();

    expect(received, isNotNull);
    expect(received!.isCompleted, isTrue);
    expect(received!.id, habit.id);
  });
}
