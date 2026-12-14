# Relatório de testes — demo Habit + HabitTile

- **Data:** 2026-12-11
- **Escopo:** entidade `Habit`, widget `HabitTile` e testes.
- **Execução:** o subagente de QA não concluiu porque a cota diária de modelos
  gratuitos do OpenRouter foi atingida. A verificação abaixo foi executada
  localmente pelo orchestrator em modo fallback, com comandos reais na raiz.

## Comandos e resultados

```text
$ dart format --set-exit-if-changed .
Formatted 6 files (0 changed) in 0.04 seconds.
exit 0

$ flutter analyze
Analyzing habitlog...
No issues found! (ran in 5.7s)
exit 0

$ flutter test
00:01 +9: All tests passed!
exit 0
```

## Cobertura dos critérios

| Critério | Teste | Status |
|---|---|---|
| Criação válida e trim do nome | `habit_test.dart` | PASS |
| Nome vazio/apenas espaços lança `ArgumentError` | `habit_test.dart` | PASS |
| Nome > 60 caracteres lança `ArgumentError` | `habit_test.dart` | PASS |
| Nome com exatamente 60 caracteres é aceito | `habit_test.dart` | PASS |
| `toggle()` não muta e inverte o estado | `habit_test.dart` | PASS |
| Checkbox desmarcado para hábito pendente | `habit_tile_test.dart` | PASS |
| Checkbox marcado para hábito concluído | `habit_tile_test.dart` | PASS |
| Toque chama `onToggle` com hábito alternado | `habit_tile_test.dart` | PASS |

## Pendências

- Teste de integração e revisão independente por agente não executados devido à
  cota gratuita diária do OpenRouter.
- Não houve build de plataforma nesta demo (fora do escopo mínimo).

**Status:** PASS nos comandos de qualidade executados.
