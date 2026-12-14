import 'package:flutter/material.dart';

import '../../usage_monitor/domain/usage_snapshot.dart';

/// Card calling the user to open Android Usage Access settings when missing.
class UsagePermissionCalloutCard extends StatelessWidget {
  const UsagePermissionCalloutCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      color: colors.surfaceContainerHighest,
      child: ListTile(
        leading: Icon(Icons.phonelink_setup, color: colors.primary),
        title: const Text('Ativar leitura de uso do Android'),
        subtitle: const Text(
          'Autorize o Acesso de Uso para o app sugerir tarefas quando você ficar muito tempo no celular.',
        ),
        trailing: FilledButton(
          onPressed: onTap,
          child: const Text('Configurar'),
        ),
      ),
    );
  }
}

/// Compact summary card displaying the latest native or simulated telemetry.
class UsageTelemetrySummaryCard extends StatelessWidget {
  const UsageTelemetrySummaryCard({
    super.key,
    required this.snapshot,
    required this.backgroundEnabled,
    required this.onConfigure,
  });

  final UsageSnapshot? snapshot;
  final bool backgroundEnabled;
  final VoidCallback onConfigure;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final current = snapshot;

    final subtitle = current == null
        ? 'Coletando telemetria...'
        : current.hasUsableTelemetry
        ? 'Hoje: ${current.screenTimeTodayMinutes} min • '
              'Sessão contínua: ${current.continuousSessionMinutes} min'
        : 'Telemetria real aguardando permissão (use o simulador para testar)';

    return Card(
      elevation: 0,
      color: colors.surfaceContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(
          backgroundEnabled ? Icons.shield_moon : Icons.insights_outlined,
          color: colors.primary,
        ),
        title: Text(
          backgroundEnabled
              ? 'Monitor em segundo plano ativo'
              : 'Monitor de uso e ociosidade',
        ),
        subtitle: Text(subtitle),
        trailing: IconButton(
          tooltip: 'Abrir simulador e ajustes',
          onPressed: onConfigure,
          icon: const Icon(Icons.chevron_right),
        ),
        onTap: onConfigure,
      ),
    );
  }
}
