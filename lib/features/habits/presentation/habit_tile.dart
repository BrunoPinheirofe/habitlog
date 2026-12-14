import 'package:flutter/material.dart';

import '../domain/habit.dart';

/// Material 3 list item that displays a habit and toggles its completion.
class HabitTile extends StatelessWidget {
  const HabitTile({super.key, required this.habit, required this.onToggle});

  final Habit habit;
  final ValueChanged<Habit> onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Semantics(
      label: habit.name,
      toggled: habit.isCompleted,
      child: Material(
        color: habit.isCompleted
            ? colors.surfaceContainerHighest
            : colors.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          minTileHeight: 48,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          leading: Checkbox(
            value: habit.isCompleted,
            onChanged: (_) => onToggle(habit.toggle()),
          ),
          title: Text(
            habit.name,
            style: theme.textTheme.titleLarge?.copyWith(
              color: habit.isCompleted
                  ? colors.onSurfaceVariant
                  : colors.onSurface,
              decoration: habit.isCompleted ? TextDecoration.lineThrough : null,
            ),
          ),
          onTap: () => onToggle(habit.toggle()),
        ),
      ),
    );
  }
}
