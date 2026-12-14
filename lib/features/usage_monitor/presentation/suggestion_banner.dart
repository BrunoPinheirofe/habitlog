import 'package:flutter/material.dart';

import '../domain/task_suggestion.dart';

/// Material 3 banner surfacing a recommended [TaskSuggestion] with quick actions.
class SuggestionBanner extends StatelessWidget {
  const SuggestionBanner({
    super.key,
    required this.suggestion,
    required this.hasAlternative,
    required this.onAccept,
    required this.onNext,
    required this.onDismiss,
  });

  final TaskSuggestion suggestion;
  final bool hasAlternative;
  final VoidCallback onAccept;
  final VoidCallback onNext;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final idleText = suggestion.idleMinutes == null
        ? 'nenhum hábito concluído ainda'
        : '${suggestion.idleMinutes} min sem concluir tarefas';

    return Card(
      elevation: 0,
      color: colors.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colors.primary.withValues(alpha: 0.45)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.bolt_rounded, color: colors.primary, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Que tal trocar o celular por uma tarefa?',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colors.primary,
                    ),
                  ),
                ),
                if (suggestion.isSimulated)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text('Simulado', style: theme.textTheme.bodySmall),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(suggestion.habit.name, style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              '${suggestion.highlightedUsageMinutes} min de uso recente • $idleText',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: onAccept,
                  icon: const Icon(Icons.check, size: 18),
                  label: const Text('Concluir agora'),
                ),
                if (hasAlternative)
                  TextButton(
                    onPressed: onNext,
                    child: const Text('Outra tarefa'),
                  ),
                TextButton(
                  onPressed: onDismiss,
                  child: const Text('Mais tarde'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
