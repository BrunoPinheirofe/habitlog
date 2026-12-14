import 'package:flutter_test/flutter_test.dart';
import 'package:habitlog/features/habits/data/habit_codec.dart';
import 'package:habitlog/features/habits/domain/habit.dart';

void main() {
  group('HabitCodec', () {
    test('round-trips a list of habits preserving fields', () {
      final createdAt = DateTime.fromMillisecondsSinceEpoch(1765728000000);
      final habits = [
        Habit(id: '1', name: 'Read', createdAt: createdAt),
        Habit(
          id: '2',
          name: 'Stretch',
          createdAt: createdAt,
          isCompleted: true,
        ),
      ];

      final json = HabitCodec.encodeList(habits);
      final decoded = HabitCodec.decodeList(json);

      expect(decoded, hasLength(2));
      expect(decoded[0].id, '1');
      expect(decoded[0].name, 'Read');
      expect(decoded[0].createdAt, createdAt);
      expect(decoded[0].isCompleted, isFalse);
      expect(decoded[1].id, '2');
      expect(decoded[1].isCompleted, isTrue);
    });

    test('skips invalid entries instead of failing whole list', () {
      const raw =
          '[{"id":"1","name":"   "},{"id":"2","name":"Valid","isCompleted":true}]';
      final decoded = HabitCodec.decodeList(raw);

      expect(decoded, hasLength(1));
      expect(decoded.single.id, '2');
      expect(decoded.single.isCompleted, isTrue);
    });
  });
}
