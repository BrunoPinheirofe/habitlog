# ADR-001 — Ponte nativa Android via MethodChannel para sugestões por uso elevado

- **Status:** aceita
- **Data:** 2026-12-14
- **Contexto:** O HabitLog precisa ler estatísticas de uso do aparelho e enviar sugestões de tarefas quando o usuário apresentar consumo elevado de celular e inatividade na conclusão de hábitos, sem inflar o `pubspec.yaml` com pacotes externos nem implementar iOS antes da validação da hipótese no Android.

## Decisão

Implementar a comunicação com o sistema operacional através de `MethodChannel` (`com.habitlog/native_usage`) e `EventChannel` (`com.habitlog/native_usage_events`) puros em Kotlin no Android (`UsageStatsManager`, `JobScheduler`, `NotificationManager` e `SharedPreferences`), mantendo a regra de decisão isolada em Dart puro (`SuggestionEngine`) e adiando a camada nativa iOS.

## Alternativas consideradas

1. **Adicionar pacotes de terceiros (`usage_stats`, `workmanager`, `flutter_local_notifications`, `shared_preferences`)**: aceleraria partes individuais, mas adicionaria 4 dependências externas ao projeto e ainda exigiria customização para compartilhar estado de hábitos com o serviço em background.
2. **Suporte simultâneo a iOS (`FamilyControls` / `DeviceActivity`)**: exigiria aprovação de entitlement especial da Apple antes mesmo de validar a utilidade do fluxo com usuários reais.

## Consequências

- **Positivas:** zero dependências novas no `pubspec.yaml` e no Gradle; estado de hábitos e política sincronizado direto em `SharedPreferences` para uso tanto em foreground quanto no `UsageMonitorJobService`; testabilidade completa da regra em Dart puro.
- **Negativas:** manutenção direta do código Kotlin para evolução de eventos de uso e notificações; sem leitura de tempo de tela no iOS neste MVP.
- **Riscos:** fabricantes Android com otimização agressiva de bateria podem adiar ciclos do `JobScheduler` (mitigado pela reavaliação imediata em `AppLifecycleState.resumed` e pelo simulador MVP).
- **Quando revisar:** após validar o MVP em dispositivos Android reais e decidir pela expansão para iOS (`FamilyControls`).
