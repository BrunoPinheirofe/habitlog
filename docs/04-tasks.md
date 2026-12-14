# Plano de tarefas — Habit e HabitTile

## Ordem e dependências

| ID | Tarefa | Agente | Depende de | Arquivos previstos | Aceite |
|---|---|---|---|---|---|
| T-01 | Criar Habit domain entity + testes unitários | flutter-developer | — | `lib/features/habits/domain/habit.dart`, `test/features/habits/domain/habit_test.dart` | Entity imutável com construtor e getters; testes passam |
| T-02 | Criar HabitTile widget + teste de widget | flutter-developer | T-01 | `lib/features/habits/presentation/habit_tile.dart`, `test/features/habits/presentation/habit_tile_test.dart` | Widget exibe nome e estado concluído; teste widget passa |

## Paralelismo

- **Podem rodar juntos**: Nenhuma (T-02 depende de T-01).
- **Devem aguardar**: T-02 aguarda conclusão de T-01.

## Riscos de integração

- Arquivos compartilhados: nenhum.
- Ordem de merge/correção: execute as tarefas na ordem T-01 → T-02.

## Critérios de aceite geral

- `dart format .` sem erros.
- `flutter analyze` com zero warnings/errors.
- `flutter test` com todos os testes verdes.