class Habit {
  Habit({
    required this.id,
    required String name,
    DateTime? createdAt,
    this.isCompleted = false,
  }) : name = _validateName(name),
       createdAt = createdAt ?? DateTime.now();

  final String id;
  final String name;
  final DateTime createdAt;
  final bool isCompleted;

  static const maxNameLength = 60;

  static String _validateName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Name must not be empty');
    }
    if (trimmed.length > maxNameLength) {
      throw ArgumentError.value(
        name,
        'name',
        'Name must be at most $maxNameLength characters',
      );
    }
    return trimmed;
  }

  Habit toggle() => Habit(
    id: id,
    name: name,
    createdAt: createdAt,
    isCompleted: !isCompleted,
  );
}
