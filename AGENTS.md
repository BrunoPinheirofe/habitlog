# Instruções do projeto — habitlog

Projeto Flutter (Dart 3, Material 3). A equipe de agentes está em `.opencode/`.

## Comandos

```sh
flutter pub get
dart format .
dart format --set-exit-if-changed .
flutter analyze
flutter test
flutter run -d <device>
```

## Estrutura

- `lib/` — código do app.
- `test/` — testes unitários e de widget.
- `docs/` — discovery, arquitetura, design, tasks, QA, review e entrega.
- `.opencode/` — agentes, comandos, templates e protocolo da equipe.

## Regras

- Siga `.opencode/instructions/team-protocol.md`.
- Antes de mudar código existente, leia `pubspec.yaml` e a estrutura atual.
- Não adicione dependências sem avaliação do arquiteto.
- Não faça deploy, publicação, `git push` ou comandos destrutivos sem autorização.
- Não leia nem altere `.env` ou credenciais.
- Finalize com `dart format`, `flutter analyze` e `flutter test` verdes.
