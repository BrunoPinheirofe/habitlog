import 'dart:convert';

import '../../habits/domain/habit.dart';

/// JSON serialization helper for [Habit] lists without changing the entity API.
class HabitCodec {
  const HabitCodec._();

  static String encodeList(List<Habit> habits) {
    final encoded = habits
        .map(
          (habit) => <String, Object?>{
            'id': habit.id,
            'name': habit.name,
            'createdAtMs': habit.createdAt.millisecondsSinceEpoch,
            'isCompleted': habit.isCompleted,
          },
        )
        .toList();
    return jsonEncode(encoded);
  }

  static List<Habit> decodeList(String rawJson) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! List) {
      return const [];
    }

    final result = <Habit>[];
    for (final item in decoded) {
      if (item is! Map) {
        continue;
      }
      final id = item['id'];
      final name = item['name'];
      final createdAtMs = item['createdAtMs'];
      final isCompleted = item['isCompleted'];
      if (id is! String || name is! String) {
        continue;
      }
      try {
        result.add(
          Habit(
            id: id,
            name: name,
            createdAt: createdAtMs is num
                ? DateTime.fromMillisecondsSinceEpoch(createdAtMs.toInt())
                : null,
            isCompleted: isCompleted is bool ? isCompleted : false,
          ),
        );
      } on ArgumentError {
        // Ignore corrupted entries rather than failing the whole stored list.
        continue;
      }
    }
    return result;
  }
}
