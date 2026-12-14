---
description: Implementa uma feature Flutter com análise, arquitetura, testes e review
agent: orchestrator
---

Implemente a feature abaixo no projeto Flutter atual seguindo o ciclo da equipe:

Feature: $ARGUMENTS

## Instruções

1. Leia o projeto existente e os artefatos em `docs/` antes de planejar.
2. Discovery curto com o Product Owner (atualize `docs/01-discovery.md`).
3. Planejamento com o Arquiteto apenas se a feature tocar arquitetura, estado,
   navegação, persistência ou dependências; senão, reutilize o plano existente.
4. Design com UI/UX se houver UI nova; reutilize o design system existente.
5. Implementação com Developer/Backend em tarefas pequenas e dependentes.
6. QA executa `dart format --set-exit-if-changed .`, `flutter analyze` e
   `flutter test`; corrija e repita até passar.
7. Review independente; achados críticos voltam para correção.
8. Docs atualiza o que mudou. Valide os critérios de aceite antes de aprovar.

Não amplie o escopo. Se a feature pedir uma decisão de produto não informada,
pergunte ao usuário. Execute o trabalho de verdade, não apenas descreva.
