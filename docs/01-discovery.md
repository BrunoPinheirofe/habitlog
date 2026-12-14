# Discovery — Habit & HabitTile

## Visão

**Problema:** Usuários precisam registrar e visualizar hábitos diários de forma simples e visualmente agradável, com feedback imediato sobre conclusão.

**Público/persona:** Qualquer usuário interessado em produtividade e acompanhamento de hábitos pessoais. Persona principal: profissional que quer formar rotinas consistentes.

**Proposta de valor:** Um widget reutilizável (HabitTile) que exibe o status de um hábito com interface Material 3 acessível, permitindo toggle rápido sem necessidade de navegação away da tela atual.

**Métrica de sucesso:** Widget renderiza corretamente, callback onToggle é invocado ao interagir, validações de nome funcionam, testes unitários e de widget passam.

## Escopo

**Dentro do escopo:**
- Entidade Habit imutável com id, name, createdAt, isCompleted
- Validação de name: trim não vazio, máximo 60 caracteres
- Método toggle() que retorna novo Habit com isCompleted invertido
- Widget HabitTile (Material 3, acessível) que exibe nome, estado concluído e callback onToggle
- Testes unitários do Habit e teste de widget do HabitTile

**Fora do escopo:**
- Auth/autenticação de usuário
- Persistência em banco de dados ou API remota
- Navegação entre telas (dashboard, rotas)
- Componente de lista de hábitos ou dashboard completo
- Sincronização entre dispositivos
- Tema customizado além do Material 3 padrão

## Requisitos funcionais

| ID | Requisito | Prioridade (MoSCoW) | Critério de aceite |
|---|---|---|---|
| RF-01 | Entidade Habit imutável com id (String), name (String), createdAt (DateTime), isCompleted (bool) | Must | Dado name válido, quando criar Habit, então instância criada com campos corretos |
| RF-02 | Validação de name: trim não vazio, máximo 60 caracteres | Must | Dado name vazio/apenas espaços, quando criar Habit, então lançar ArgumentError; dado name > 60 chars, então lançar ArgumentError |
| RF-03 | Método toggle() que retorna novo Habit com isCompleted invertido | Must | Dado Habit, quando chamar toggle(), então retorna novo Habit com isCompleted invertido e mesmo id/name/createdAt |
| RF-04 | Widget HabitTile (Material 3, acessível) que exibe nome, estado concluído (checkbox/check) e callback onToggle(Habit) | Must | Dado HabitTile com habit concluído, quando renderizar, então mostra estado checked; dado HabitTile, quando usuário tocar no checkbox, então chama onToggle com habit toggled |
| RF-05 | Testes unitários do Habit e teste de widget do HabitTile | Must | Todos os cenários de aceite cobertos por testes |

## Requisitos não funcionais

| ID | Requisito | Alvo verificável |
|---|---|---|
| RNF-01 | Acessibilidade | Widget HabitTile deve ter semantics label adequado e contraste Material 3 |
| RNF-02 | Consistência visual | Utilizar Material 3 (core.dart, elevation, surface, typography) |
| RNF-03 | Imutabilidade | Habit não deve permitir modificação direta de campos após construção |
| RNF-04 | Testabilidade | Habit deve ser pura (sem estado mutable, apenas funções que retornam novos instâncias) |

## Regras de negócio

| ID | Regra | Exceções |
|---|---|---|
| RN-01 | O campo `name` deve ser trimado automaticamente na criação | Names com apenas espaços após trim são considerados inválidos |
| RN-02 | O método `toggle()` não muta o hábito original; retorna uma nova instância | O hábito original permanece inalterado (id, name, createdAt iguais) |
| RN-03 | Um hábito com name vazio após trim não pode ser criado | Lança ArgumentError com mensagem descriptiva |
| RN-04 | O limite de 60 caracteres inclui todos os caracteres após o trim | Names exactly 60 chars após trim são aceitos; 61 lançam error |

## Histórias de usuário

### US-01 — Como usuário, quero visualizar o status de um hábito na tela, para saber se o completei

**Critérios de aceite:**
- Dado um Habit com isCompleted=true, quando o HabitTile renderizar, então deve exibir o estado "checked" (checkbox preenchido).
- Dado um Habit com isCompleted=false, quando o HabitTile renderizar, então deve exibir o estado "unchecked" (checkbox bordeado).

### US-02 — Como usuário, quero tocar no checkbox de um hábito, para alterar seu status de conclusão

**Critérios de aceite:**
- Dado um HabitTile com um Habit, quando o usuário tocar no checkbox, então o callback onToggle deve ser chamado com o Habit toggled (isCompleted invertido).

### US-03 — Como usuário, quero criar um hábito com um nome significativo, para identificá-lo depois

**Critérios de aceite:**
- Dado um nome válido (não vazio após trim, até 60 chars), quando tentar criar um Habit, então a instância é criada com sucesso.
- Dado um nome inválido (apenas espaços ou vazio), quando tentar criar um Habit, então é lançado ArgumentError.
- Dado um nome com mais de 60 caracteres, quando tentar criar um Habit, então é lançado ArgumentError.

## Critérios de aceite (global)

- **Dado** name válido, **quando** criar Habit, **então** instância criada com campos corretos (id, name, createdAt, isCompleted=false)
- **Dado** name vazio/apenas espaços, **quando** criar Habit, **então** lançar ArgumentError
- **Dado** name > 60 chars, **quando** criar Habit, **então** lançar ArgumentError
- **Dado** Habit, **quando** chamar toggle(), **então** retorna novo Habit com isCompleted invertido e mesmo id/name/createdAt
- **Dado** HabitTile com habit concluído, **quando** renderizar, **então** mostra estado checked
- **Dado** HabitTile, **quando** usuário tocar no checkbox, **então** chama onToggle com habit toggled

## Perguntas abertas

- [ ] Bloqueante: Definir se o Habit deve armazenar a data de criação como `DateTime.now()` no momento da construção ou ser injetado para testes.
- [ ] Não bloqueante: Definir cor/exibição visual para hábitos "diários" vs "únicos" dentro do HabitTile.
- [ ] Não bloqueante: Decidir se o método toggle() deve aceitar parâmetro opcional ou ser sempre o inverso atual.

---

**Status:** READY_FOR_PLANNING — discovery completa, pronto para planejamento e início da development phase.