# Entrega — demo Habit + HabitTile

## Escopo entregue

- `lib/features/habits/domain/habit.dart` — entidade imutável com validação de
  nome (trim, não vazio, até 60 caracteres) e `toggle()`.
- `lib/features/habits/presentation/habit_tile.dart` — item de lista Material 3,
  acessível, com checkbox e callback `onToggle` recebendo o hábito alternado.
- `test/features/habits/domain/habit_test.dart` — 5 testes unitários.
- `test/features/habits/presentation/habit_tile_test.dart` — 3 testes de widget.
- `docs/01-discovery.md`, `docs/02-architecture.md`, `docs/03-design.md`,
  `docs/04-tasks.md` — produzidos pelos agentes PO, Arquiteto e UI/UX.

## Verificação

| Comando | Resultado |
|---|---|
| `dart format --set-exit-if-changed .` | 0 arquivos alterados, exit 0 |
| `flutter analyze` | No issues found |
| `flutter test` | 9 testes, todos passaram |

## Decisões e desvios

- `createdAt` é injetável e usa `DateTime.now()` quando omitido; permite testes
  determinísticos sem dependência de relógio.
- O `HabitTile` entrega o hábito já alternado no callback, conforme o critério de
  aceite da US-02.
- O escopo foi mantido pequeno: sem auth, banco, API, navegação ou dashboard.

## Limitações conhecidas

- A execução ao vivo da orquestra foi interrompida pela cota diária de modelos
  gratuitos do OpenRouter (`free-models-per-day`) após as fases de Discovery,
  Planning e Design. A implementação e a verificação foram concluídas localmente
  pelo orchestrator em fallback.
- A revisão independente pelo agente `flutter-reviewer` não foi executada nesta
  demo por falta de cota.
- O código da demo foi implementado pelo orchestrator após a falha da cota; em
  uma execução normal, o `flutter-developer` faria a implementação.

## Pendências e próximo passo

- Rodar `/feature` novamente em um dia com cota disponível para validar o ciclo
  completo incluindo QA e reviewer por agentes.
- Integrar `HabitTile` a uma tela real quando houver escopo de UI.
