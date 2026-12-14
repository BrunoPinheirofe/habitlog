# Arquitetura — habitlog

## Visão geral

O app adota uma arquitetura **feature-first** com separação de camadas domain/presentation.
Para a feature Habit, a estrutura é `lib/features/habits/{domain,presentation}`.
O estado é **imutável** e não usa gerenciador de estado externo — o widget usa `setState` local
por ser uma feature pequena e isolada.

```text
lib/
  features/
    habits/
      domain/
        habit.dart
      presentation/
        habit_tile.dart
        habit_list.dart
  main.dart
```

## Estrutura de pastas

```text
lib/features/habits/
  domain/
    habit.dart        # Entity pura, immutable
  presentation/
    habit_tile.dart   # Widget que exibe uma Habit
    habit_list.dart   # Widget que lista hábitos
```

## Decisões

| Tema | Decisão | Alternativas | Justificativa |
|---|---|---|---|
| **Estado** | Imutável, `setState` local | Riverpod, Bloc, Provider | Feature pequena isolada; complexidade mínima; sem sobrecarga de aprendizado ou sincronização. |
| **Navegação** | Não necessária (widgets auto-contidos) | GoRouter, named routes | A feature não precisa de navegação profunda; manter simplicidade. |
| **DI** | Não necessário | get_it, injector | A feature é pequena com 2 arquivos; injeção de dependência adicionaria verbosidade desnecessária. |
| **Persistência** | Fora de escopo desta arquitetura | SharedPreferences, Drift, Isar | O foco é a entity e widget; persistência será adicionada quando requerida. |
| **HTTP** | Fora de escopo | Dio, Retrofit | Não há necessidade de rede para esta feature inicial. |

## Camadas e fluxo de dados

- **Domain**: A entidade `Habit` é um `class` imutável (`final fields`). Não tem conhecimento de Flutter nem de persitência. Contém apenas dados e validação simples.
- **Presentation**: Widgets que recebem `Habit` por construtor/método build e a exibem. Usam `setState` local para edição temporária. Não há fluxo de dados complexo — o widget constrói a partir da entity recebida.

## Dependências

| Pacote | Uso | Justificativa | Alternativa nativa? |
|---|---|---|---|
| flutter SDK | Base do app | Já está no projeto | — |
| flutter_test | Testes | Já está no `dev_dependencies` | — |

## Testes

- **Unitários**: Testam a entity `Habit` (construção, validação).
- **Widget**: Testam o `HabitTile` construindo com dados mockados.
- **Integração**: Fora de escopo para esta entrega.

## Riscos e limites

- Decisão de estado imutável com `setState` local não escala se a feature crescer para muitas interações assíncronas; caso haja necessidade futura, migrar para Riverpod.
- Estrutura feature-first pode parecer excessiva para 2 arquivos, mas garante consistência para crescer.
- Não há validação de off-line ou erro de rede considerada nesta entrega.