import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitlog/features/habits/domain/habit.dart';
import 'package:habitlog/features/usage_monitor/domain/task_suggestion.dart';
import 'package:habitlog/features/usage_monitor/presentation/suggestion_banner.dart';

void main() {
  testWidgets('SuggestionBanner renders details and triggers actions', (
    tester,
  ) async {
    var accepted = false;
    var nextRequested = false;
    var dismissed = false;

    final suggestion = TaskSuggestion(
      habit: Habit(
        id: '1',
        name: 'Ler 10 páginas',
        createdAt: DateTime.utc(2026, 12, 14),
      ),
      continuousSessionMinutes: 35,
      recentWindowMinutes: 35,
      idleMinutes: 75,
      generatedAt: DateTime.utc(2026, 12, 14),
      isSimulated: true,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: true),
        home: Scaffold(
          body: SuggestionBanner(
            suggestion: suggestion,
            hasAlternative: true,
            onAccept: () => accepted = true,
            onNext: () => nextRequested = true,
            onDismiss: () => dismissed = true,
          ),
        ),
      ),
    );

    expect(find.text('Ler 10 páginas'), findsOneWidget);
    expect(find.text('Simulado'), findsOneWidget);
    expect(find.textContaining('35 min de uso recente'), findsOneWidget);

    await tester.tap(find.text('Concluir agora'));
    await tester.tap(find.text('Outra tarefa'));
    await tester.tap(find.text('Mais tarde'));

    expect(accepted, isTrue);
    expect(nextRequested, isTrue);
    expect(dismissed, isTrue);
  });
}
