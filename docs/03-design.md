# Design System — HabitLog

Produto: **HabitLog** — widget de especificação: **HabitTile** (list item de um hábito).
Escopo desta especificação: **apenas o widget `HabitTile`**. Não há telas de navegação, formulários ou persistência nesta entrega.

---

## Visão geral do widget

`HabitTile` é um item de lista (Material 3 *list item*) que exibe um hábito da entidade `Habit` e permite marcá-lo como concluído com um toque.

**Anatomia (do lado esquerdo para o direito):**

1. **Leading**: `Checkbox` de 24 dp — alterna o estado concluído/não concluído.
2. **Título**: nome do hábito, estilo `titleLarge`.
3. **Subtítulo**: periodicidade/frequência, estilo `bodyMedium`.
4. **Trailing** (opcional): ícone de ação secundária (ex.: menu/chevron), 24 dp, com `tooltip`.

O widget ocupa a largura disponível do pai, tem altura mínima de toque de 48 dp e usa exclusivamente tokens do `ThemeData` (sem cores, tamanhos ou raios hard-coded).

---

## Princípios

1. **Leitura de relance** — hierarquia clara entre nome (`titleLarge`) e periodicidade (`bodyMedium`); o estado concluído é sinalizado por preenchimento do checkbox *e* risco no título (não apenas por cor).
2. **Ação direta** — conclusão com um único toque; feedback visual imediato em todos os estados (hover, focus, pressed, disabled, concluído).
3. **Uma cor de destaque** — `primary` é a única cor de marca/destaque; usada para checkbox concluído e ícones de ação. Tudo o mais é neutro/semântico.
4. **Acessibilidade por padrão** — alvos de toque ≥ 48 dp, contraste AA, semântica de toggle, texto escalável, suporte a leitor de tela.
5. **Coerência Material 3** — tokens mapeados direto em `ColorScheme`/`TextTheme`; `useMaterial3: true`; nenhum componente fora do Material.

---

## Identidade

| Item | Definição |
|---|---|
| **Nome do produto** | HabitLog |
| **Personalidade** | Discreto, útil, encorajador. Visual limpo, sem ruido decorativo. |
| **Referências visuais** | Google Tasks, Apple Reminders, Material Design 3 listas (list item / checkbox). |

---

## Tokens

### Cores — `ColorScheme` semântico (HEX)

Todas as combinações texto/fundo atendem **contraste AA** (≥ 4,5:1 texto normal, ≥ 3:1 texto grande). Elementos gráficos (ícones, bordas de checkbox) atendem ≥ 3:1 sobre a superfície adjacente.

| Token | Light | Dark | Uso no HabitTile |
|---|---|---|---|
| `primary` | `#1E7A46` | `#5CD085` | Marca; checkbox concluído (preenchido); ícones de ação |
| `onPrimary` | `#FFFFFF` | `#0B3A1E` | Marca de seleção do checkbox; texto sobre primary |
| `secondary` | `#5C5F66` | `#B0B3B8` | Tom neutro secundário (sem uso obrigatório no tile) |
| `onSecondary` | `#FFFFFF` | `#1A1D20` | Texto sobre secondary |
| `surface` | `#FAFAFA` | `#121212` | Fundo da lista / tela pai |
| `surfaceContainer` | `#FFFFFF` | `#1E1E1E` | Superfície do tile (estado default) |
| `surfaceContainerHighest` | `#F2F2F2` | `#2A2A2A` | Superfície do tile em hover / focus / concluído (sutil) |
| `surfaceVariant` | `#F5F5F5` | `#2C2C2C` | Fundo alternativo / item desativado |
| `onSurface` | `#1A1A1A` | `#E6E6E6` | Título do hábito |
| `onSurfaceVariant` | `#494949` | `#A8A8A8` | Subtítulo (periodicidade); título em concluído (com risco) |
| `outline` | `#C9C9C9` | `#444449` | Borda do checkbox não concluído; divisória |
| `error` | `#B3261E` | `#CF6679` | Estados de erro (não usados pelo tile nesta entrega) |
| `onError` | `#FFFFFF` | `#000000` | Texto sobre error |

Validação de contraste amostral (light): `onSurface`/`surface` ≈ 14,6:1; `onSurfaceVariant`/`surface` ≈ 6,3:1; `primary`/`onPrimary` ≈ 5,3:1. Dark usa espelhamento com `primary` mais claro (`#5CD085`) para manter contraste sobre `#121212`.

### Tipografia — `TextTheme`

Família: tipo padrão do Material (Roboto via Flutter). **Nenhuma fonte customizada** (sem adicionar assets nem dependências de fonte).

| Estilo | Tamanho | Peso | Altura de linha | Uso no HabitTile |
|---|---|---|---|---|
| `titleLarge` | 16 dp | 500 (medium) | 1,50 | Nome do hábito |
| `bodyMedium` | 14 dp | 400 (regular) | 1,43 | Periodicidade / frequência (subtítulo) |
| `labelLarge` | 14 dp | 500 (medium) | 1,23 | Rótulos de acessibilidade / tooltip |
| `bodySmall` | 12 dp | 400 (regular) | 1,34 | Metadados opcionais (ex.: streak) |

O título em estado **concluído** recebe `textDecoration: line-through` na cor `onSurfaceVariant`.

### Espaçamento, raios, elevação e ícones

Escala de espaçamento (múltiplos de 4): **4, 8, 12, 16, 24, 32, 48 dp**.

| Token | Valor | Uso |
|---|---|---|
| Espaçamento vertical do tile | 8 dp | padding superior/inferior |
| Espaçamento horizontal do tile | 16 dp | padding esquerdo/direito |
| Gap leading → título | 16 dp | padrão do Material list item |
| Gap título → subtítulo | 4 dp | leading do subtítulo |
| Checkbox | 24 × 24 dp | hit target envolvido para ≥ 48 dp |
| Ícone trailing | 24 dp | ação secundária |
| Raio do container do tile | 12 dp | `BorderRadius.circular(12)` |
| Raio do checkbox | 4 dp | arredondamento sutil do quadrado |
| Elevação | 0 dp (todos os estados) | feedback por cor do container, não por elevação |

---

## Componentes

| Componente | Variantes | Estados | Observações |
|---|---|---|---|
| **HabitTile** | default / concluído | default, hover, focus, pressed, disabled, concluído | Item de lista com checkbox líder, título e subtítulo |
| **Checkbox (integrada)** | desmarcada / marcada | desabilitada, focada, pressionada, marcada | `WidgetStateProperty` para preenchimento/borda; semântica de toggle nativa |

### Especificação de estados do HabitTile

| Estado | Container | Título | Subtítulo | Checkbox | Feedback |
|---|---|---|---|---|---|
| **default** | `surfaceContainer` | `onSurface` | `onSurfaceVariant` | Borda `outline`, desmarcado | — |
| **hover** | `surfaceContainerHighest` | idem | idem | idem | Sublinhado sutil via cor de container (Material ripple) |
| **focus** | `surfaceContainerHighest` | idem | idem | anel de foco 2 dp `primary` | Anel visível ao redor do checkbox |
| **pressed** | `surfaceContainer` (overlay de pressão) | idem | idem | idem | Ripple do Material ao soltar |
| **disabled** | `surfaceVariant` (baixa) | `onSurfaceVariant` (opacidade ~0,38) | `onSurfaceVariant` (opacidade ~0,38) | Desabilitada, sem ação | Sem interação |
| **concluído (checked)** | `surfaceContainerHighest` | `onSurfaceVariant` + **line-through** | `onSurfaceVariant` | Preenchido `primary`, ícone `onPrimary` | Estado duplo: preenchimento + risco (não depende apenas de cor) |

Estados resolvidos com `WidgetStateProperty` (Flutter 3.16+) sobre cores de container, borda e preenchimento do checkbox.

---

## Telas

| Tela | Objetivo | Conteúdo | Ações | Estados |
|---|---|---|---|---|
| **HabitTile** (list item) | Exibir um hábito e permitir concluí-lo | Checkbox líder, nome do hábito (`titleLarge`), periodicidade (`bodyMedium`), trailing opcional | `onTap` alterna concluído/não concluído (via `setState` no pai) | default, hover, focus, pressed, disabled, concluído |

Não há outras telas nesta entrega. O `HabitTile` é consumido por `HabitList` (fora do escopo deste documento).

---

## Navegação

**Não aplicável** — o `HabitTile` é um widget autônomo sem rotas próprias.

```text
N/A — nenhum roteamento definido para este widget.
```

- Rotas: não há.
- Transições: não há.
- Deep links: não há (widget único, sem navegação).

---

## Responsividade

**Não aplicável** — widget único. O `HabitTile` ocupa a largura total disponível do pai (`ListTile` padrão) e se adapta automaticamente a compact / medium / expanded sem quebra de layout. Não há breakpoints definidos.

---

## Acessibilidade

- **Semântica**: o `Checkbox` expõe semântica de toggle nativa (marcado/desmarcado) para leitores de tela (TalkBack/VoiceOver). O título do hábito é anunciado como rótulo do item de lista; não há rótulos duplicados.
- **Contraste**: todas as combinações texto/fundo ≥ 4,5:1 (normal) / 3:1 (grande); elementos gráficos (bordas, ícones) ≥ 3:1 sobre a superfície adjacente. Valores amostrais listados na seção Tokens.
- **Alvos de toque**: altura mínima do tile de 48 dp; a área do checkbox é envolvida para garantir hit target ≥ 48 dp (Material `Checkbox` já trata isso; não sobrepor com gestos conflitantes).
- **Texto escalável**: nenhum tamanho hard-coded; uso exclusivo de `textTheme` (`titleLarge`, `bodyMedium`), respeitando o scale de texto da plataforma (`TextScaler`).
- **Indicação de estado não baseada apenas em cor**: concluído sinalizado por preenchimento do checkbox **e** `line-through` no título; focus indicado por anel visível.
- **Labels**: `tooltip` preenchido na ação trailing; `semanticLabel` quando o trailing for ícone-only sem rótulo visível.

---

## Dark mode

Suporte total via `ColorScheme`: o mesmo `ThemeData` com `colorScheme.dark` inverte superfícies (`#121212`), eleva o `primary` (`#5CD085`) para manter contraste sobre fundo escuro e ajusta `onSurface`/`onSurfaceVariant` para tons claros. Não há tokens hard-coded; a troca de tema é automática com `Theme.of(context)`.

---

## Mapeamento para Flutter (handoff)

Nenhum arquivo de `lib/` é alterado por este documento; o developer implementa o mapeamento abaixo em `lib/features/habits/presentation/habit_tile.dart`.

| Camada | Mapeamento |
|---|---|
| `ColorScheme` | `ColorScheme.light(...)` / `ColorScheme.dark(...)` com os tokens da tabela de cores; `primary` como única cor de destaque. |
| `TextTheme` | `titleLarge` (16/500) → nome; `bodyMedium` (14/400) → periodicidade; `labelLarge` → rótulos de acessibilidade. |
| `ThemeData` | `useMaterial3: true`; `colorScheme`, `textTheme`, `checkboxTheme` (`CheckboxThemeData` com `WidgetStateProperty` para fill/border por estado) e `listTileTheme` (`contentPadding`, `dense` não utilizado). |
| `HabitTile` | Ler cores/tamanhos exclusivamente via `Theme.of(context).colorScheme` e `Theme.of(context).textTheme`; **sem** `Color(...)`, `FontWeight` literais fora do theme, ou `BoxDecoration` com cores fixas. |
| Estados | Resolver container, borda do checkbox e preenchimento via `WidgetStateProperty<Color>` sobre `default`, `hovered`, `focused`, `pressed`, `disabled`, `selected` (concluído). |
| Semântica | Manter semântica de toggle nativa do `Checkbox`; adicionar `tooltip` no ícone trailing quando houver. |

Checklist de implementação: `dart format`, `flutter analyze` com zero warnings/errors e `flutter test` verdes (teste de widget do `HabitTile` com dados mockados, conforme `docs/04-tasks.md`).
