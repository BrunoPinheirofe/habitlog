# Protocolo da equipe Flutter

Estas regras valem para todos os agentes da equipe. O `orchestrator` é o único
que delega, integra e aprova. Os demais executam apenas a tarefa recebida.

## Idioma e artefatos

- Documentação e relatórios em português (pt-BR).
- Código, nomes de arquivos, APIs e commits em inglês.
- Artefatos do ciclo ficam em `docs/`:
  - `docs/01-discovery.md` — requisitos, histórias, critérios de aceite.
  - `docs/02-architecture.md` — arquitetura e decisões.
  - `docs/03-design.md` — design system, telas e navegação.
  - `docs/04-tasks.md` — plano de tarefas e dependências.
  - `docs/05-test-report.md` — comandos e resultados de QA.
  - `docs/06-review.md` — achados da revisão.
  - `docs/07-delivery.md` — resumo de entrega e pendências.
  - `docs/adr/ADR-*.md` — decisões arquiteturais.
  - `docs/api/` — contratos e integrações.
- Templates em `.opencode/templates/`. Use-os; não invente um formato novo.

## Handoff (obrigatório)

Todo pedido do `orchestrator` a um subagente deve conter:

1. **Objetivo** — resultado esperado em uma frase.
2. **Contexto** — arquivos e artefatos que o agente deve ler antes de agir.
3. **Escopo** — o que pode e o que não pode ser alterado.
4. **Critérios de aceite** — verificáveis, não vagos.
5. **Saída esperada** — arquivos a criar/alterar e formato do relatório.

Todo relatório de subagente deve conter:

- O que foi feito, com caminhos de arquivo.
- Comandos executados e resultado real (não presumido).
- Decisões tomadas e justificativa curta.
- Riscos, limitações e pendências.
- Status: `DONE`, `BLOCKED` ou `NEEDS_REVIEW`.

O `orchestrator` deve conferir a evidência (arquivos existentes e conteúdo)
antes de aceitar o relatório. Relatório sem arquivo, comando ou status é falha,
não conclusão. Não use `sleep` para aguardar subagentes.

## Fases e gates

1. **Discovery** — PO entrega requisitos e aceite. Gate: sem ambiguidade bloqueante.
2. **Planning** — Arquiteto entrega arquitetura, estrutura e tarefas. Gate: dependências claras.
3. **Design** — UI/UX entrega design system, telas e navegação. Gate: consistente com o plano.
4. **Development** — Developer/Backend implementam. Gate: código compila e segue a arquitetura.
5. **Testing** — QA executa `dart format --set-exit-if-changed .`, `flutter analyze`, `flutter test`. Gate: zero erros.
6. **Review** — Reviewer independente aponta problemas. Gate: nenhum achado crítico aberto.
7. **Delivery** — Docs atualiza documentação; Orchestrator valida e resume.

Nenhuma fase fecha sem validação do `orchestrator`. Trabalhos independentes podem
rodar em paralelo; dependências aguardam o resultado anterior.

## Propriedade de arquivos

- PO, UI/UX, Arquiteto e Docs escrevem apenas em `docs/` e README.
- Developer escreve em `lib/` e `test/` da feature atribuída.
- Backend escreve em `lib/` (data/network) e `test/` da integração atribuída.
- QA escreve em `test/`, `integration_test/` e `docs/05-test-report.md`.
- Reviewer não altera arquivos.
- Nunca sobrescreva trabalho de outro agente sem coordenação do `orchestrator`.

## Regras de engenharia

- Antes de alterar um projeto existente, leia `pubspec.yaml`, a estrutura de
  `lib/` e os padrões já usados. Preserve compatibilidade.
- Feature-first: `lib/features/<feature>/{data,domain,presentation}` quando a
  feature justificar; não crie camadas vazias.
- Estado: use o padrão já adotado. Em projeto novo, Riverpod + GoRouter.
- Sem dependência nova sem justificativa registrada em ADR ou no relatório.
- Sem endpoints, contratos ou credenciais inventados.
- Sem `print` em produção; sem `dynamic` desnecessário; sem `catch` vazio.
- Widgets grandes devem ser divididos; arquivos acima de ~300 linhas precisam de justificativa.
- Não esconda erros de análise com `// ignore` sem justificativa.
- Toda lógica não trivial nova precisa de teste.
- Não remova funcionalidade existente sem autorização explícita.

## Segurança e limites

- Não executar comandos destrutivos, deploy, publicação ou `git push` sem autorização.
- Não ler nem alterar credenciais, `.env` ou configurações sensíveis.
- Não apagar dados do usuário.
- Ao encontrar bloqueio, pare e reporte ao `orchestrator` em vez de improvisar.

## Economia de tokens

- Leia somente os arquivos necessários; use `grep`/`glob` antes de abrir arquivos grandes.
- Não repita o conteúdo de arquivos no relatório; cite caminhos e trechos curtos.
- Não gere documentação além do escopo pedido.
