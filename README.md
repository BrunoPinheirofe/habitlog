# HabitLog + Software House Flutter

Este repositório contém duas coisas:

1. **HabitLog** — projeto Flutter usado como demo.
2. **Uma orquestra de agentes Flutter** configurada no OpenCode, usando apenas
   modelos gratuitos do OpenRouter.

A orquestra recebe uma ideia ou feature, executa Discovery → Planning → Design →
Development → Testing → Review → Delivery e só aprova a entrega com evidência.

## Pré-requisitos

- OpenCode 2.5.1 ou superior.
- OpenRouter conectado no OpenCode (`opencode auth list` deve mostrar OpenRouter).
- Flutter 3.47.7 / Dart 3.

Nenhuma chave é versionada neste repositório.

## Começar

```sh
cd habitlog
opencode
```

Dentro do TUI:

| Comando | Uso |
|---|---|
| `/build-app <ideia>` | ciclo completo para um app novo |
| `/feature <descrição>` | ciclo de uma feature no projeto atual |
| `/review [foco]` | revisão independente |
| `/free-models` | lista os modelos gratuitos disponíveis agora |

Ou pela CLI:

```sh
opencode run --agent orchestrator --auto \
  "/feature adicionar criação de hábito com validação"
```

### Maestri

O time também está montado no canvas do Maestri (workspace `habitlog`), com um
terminal por especialista e uma nota de missão:

| Terminal | Papel | Modelo |
|---|---|---|
| Bussola | Product Owner | `google/gemma-4-31b-it:free` |
| Alicerce | Flutter Architect | `nvidia/nemotron-3.5-lightning:free` |
| Prisma | UI/UX Designer | `nvidia/nemotron-3.5-super-vl:free` |
| Forja | Flutter Developer | `recursive/flint-v1.1:free` |
| Ponte | Backend Engineer | `meta/muse-ember-1.1:free` |
| Lupa | QA Engineer | `google/gemma-4-26b-a4b-it:free` |
| Falcao | Code Reviewer | `nvidia/nemotron-3-ultra-550b-a55b:free` |
| Escriba | Documentation Engineer | `google/gemma-4-31b-it:free` |

Cada terminal roda `opencode mini --agent <agente> --model <modelo OpenRouter>`.
O Maestro delega com `maestri ask` e valida as evidências antes de aprovar.

O agente padrão já é o `orchestrator`. Ele delega aos subagentes, verifica os
arquivos produzidos e só então aprova a fase.

## Arquitetura da orquestra

```text
Usuário
  └── orchestrator (primary, Tech Lead)
        ├── flutter-product-owner   → docs/01-discovery.md
        ├── flutter-architect       → docs/02-architecture.md, docs/04-tasks.md, ADRs
        ├── flutter-uiux            → docs/03-design.md
        ├── flutter-developer       → lib/, test/
        ├── flutter-backend         → lib/ (dados/rede), docs/api/
        ├── flutter-qa              → test/, docs/05-test-report.md
        ├── flutter-reviewer        → docs/06-review.md (read-only no código)
        └── flutter-docs            → README, docs/07-delivery.md
              ↳ flutter-fallback    (modelo gratuito alternativo)
              ↳ flutter-fallback-2  (segunda alternativa gratuita)
```

Cada especialista tem instruções, permissões e modelo próprios. Eles usam
`mode: all`, então podem rodar como subagentes do `orchestrator` ou como
terminais independentes no Maestri. O `orchestrator` é o único que delega,
integra e aprova.

## Agentes e modelos

Modelos gratuitos do OpenRouter disponíveis em 2026-12-11. IDs exatos, incluindo
o sufixo `:free`. Consulte `/free-models` antes de trocar qualquer ID.

| Agente | Modelo | Por que |
|---|---|---|
| `orchestrator` | `openrouter/nvidia/nemotron-3-ultra-550b-a55b:free` | raciocínio/orquestração, 1M de contexto |
| `flutter-product-owner` | `openrouter/google/gemma-4-31b-it:free` | análise e escrita estruturada, 256k |
| `flutter-architect` | `openrouter/nvidia/nemotron-3.5-lightning:free` | raciocínio rápido, 1M, tool calling |
| `flutter-uiux` | `openrouter/nvidia/nemotron-3.5-super-vl:free` | multimodal (screenshots), 1M |
| `flutter-developer` | `openrouter/recursive/flint-v1.1:free` | codificação agêntica e multi-turn tools |
| `flutter-backend` | `openrouter/meta/muse-ember-1.1:free` | execução de código em volume, 1M |
| `flutter-qa` | `openrouter/google/gemma-4-26b-a4b-it:free` | MoE rápido, structured outputs |
| `flutter-reviewer` | `openrouter/nvidia/nemotron-3-ultra-550b-a55b:free` | análise crítica independente |
| `flutter-docs` | `openrouter/google/gemma-4-31b-it:free` | documentação longa e clara |
| `flutter-fallback` | `openrouter/nvidia/nemotron-3.5-lightning:free` | fallback 1, rápido e 1M |
| `flutter-fallback-2` | `openrouter/google/gemma-4-26b-a4b-it:free` | fallback 2, modelo de outra família |

Capacidades consideradas: suporte a tools, contexto (256k–1M), limite de saída,
modalidade de entrada e especialidade. Nenhum modelo pago é usado.

### Fallback

O OpenCode 2.5.1 não tem fallback automático de modelo por agente. A solução
mais simples e confiável foi:

1. `orchestrator` detecta falha de modelo/provedor/limite.
2. Reenvia a mesma tarefa para `flutter-fallback`, informando o arquivo de papel
   que ele deve ler e seguir.
3. Se falhar, repete com `flutter-fallback-2`.
4. Registra a troca no relatório.

Se o modelo do próprio `orchestrator` estiver indisponível, use `/models` para
selecionar outro modelo gratuito e inicie a sessão novamente.

## Arquivos de configuração

```text
.opencode/
  opencode.jsonc                 # agente padrão, modelo, instruções, permissões
  agents/
    orchestrator.md              # Tech Lead (primary)
    flutter-product-owner.md
    flutter-architect.md
    flutter-uiux.md
    flutter-developer.md
    flutter-backend.md
    flutter-qa.md
    flutter-reviewer.md
    flutter-docs.md
    flutter-fallback.md
    flutter-fallback-2.md
  commands/
    build-app.md
    feature.md
    review.md
    free-models.md
  instructions/team-protocol.md  # regras compartilhadas, handoff e gates
  templates/                     # discovery, arquitetura, tasks, design, ADR, API, entrega
AGENTS.md                        # comandos e regras do projeto
docs/                            # artefatos produzidos pela equipe
```

### Permissões

- Comandos destrutivos, deploy e publicação são bloqueados/confirmados no
  `.opencode/opencode.jsonc`.
- Reviewer não edita código; QA edita apenas testes e o relatório de QA; Docs
  edita apenas documentação; Developer/Backend não editam `pubspec.yaml`.
- Subagentes não podem lançar outros subagentes (profundidade 1).
- `.env` e credenciais não são editáveis.

## Adicionar um novo agente

1. Crie `.opencode/agents/<id>.md`.
2. Use frontmatter V2:

```yaml
---
description: O que o agente faz
mode: subagent
model: openrouter/<modelo>:free
steps: 40
permissions:
  - action: subagent
    resource: "*"
    effect: deny
  - action: edit
    resource: "*"
    effect: deny
  - action: edit
    resource: "docs/**"
    effect: allow
---
```

3. Escreva o papel, entregáveis, restrições e formato de relatório no corpo.
4. Adicione o agente à tabela do `orchestrator.md`.
5. Valide:

```sh
opencode debug agents
```

Regras de permissão são avaliadas em ordem; a última regra que casa vence. Por
isso, coloque o `deny` amplo antes das exceções `allow`.

## Desenvolvimento e verificação

```sh
flutter pub get
dart format --set-exit-if-changed .
flutter analyze
flutter test
```

## Demo executada

Pequena funcionalidade: entidade `Habit` (validação e `toggle()`) + `HabitTile`
Material 3 acessível + testes.

- Discovery, Planning e Design foram produzidos pelos agentes.
- A execução ao vivo foi interrompida pela **cota diária de modelos gratuitos do
  OpenRouter** (`free-models-per-day`) antes do QA e do review por agentes.
- A implementação e a verificação foram concluídas localmente pelo orchestrator
  em fallback, seguindo os artefatos dos agentes.

Resultado real:

```text
$ dart format --set-exit-if-changed .
Formatted 6 files (0 changed)

$ flutter analyze
No issues found!

$ flutter test
00:01 +9: All tests passed!
```

Detalhes em `docs/05-test-report.md` e `docs/07-delivery.md`.

## Limitações conhecidas

- **Cota gratuita:** sem créditos, o OpenRouter limita modelos `:free` a poucas
  dezenas de requisições por dia. Uma orquestra com 8 especialistas consome isso
  rápido. A execução falha de forma limpa; não há cobrança automática.
- **Disponibilidade:** modelos gratuitos entram e saem do catálogo. Rode
  `/free-models` e ajuste os IDs; não invente identificadores.
- **Fallback:** é coordenado pelo orchestrator via agentes de fallback, não é um
  recurso nativo de troca automática no meio da requisição.
- **Qualidade:** modelos gratuitos menores podem parar no meio de uma tarefa ou
  ignorar ferramentas. O prompt do orchestrator exige conferir arquivos e status;
  ainda assim, revise entregas críticas.
- **Contexto:** limites de entrada/saída variam por modelo. Tarefas muito grandes
  devem ser fatiadas.
- **Maestri:** a orquestra é interna ao OpenCode; qualquer terminal/workspace
  (incluindo Maestri) pode hospedá-la sem infraestrutura adicional.

## Segurança

- Não há credenciais no repositório.
- Deploy, publicação, `git push` e comandos destrutivos exigem autorização.
- Dados de `.env` e credenciais não devem ser lidos nem alterados por agentes.
