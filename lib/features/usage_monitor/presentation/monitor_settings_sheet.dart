import 'package:flutter/material.dart';

import '../data/native_usage_gateway.dart';
import '../domain/suggestion_policy.dart';

/// Bottom sheet for Android monitor thresholds, background toggle and MVP simulator.
class MonitorSettingsSheet extends StatelessWidget {
  const MonitorSettingsSheet({
    super.key,
    required this.policy,
    required this.permissions,
    required this.capabilities,
    required this.onPolicyChanged,
    required this.onToggleBackground,
    required this.onOpenPermissions,
    required this.onSimulateHighUsage,
    required this.onTestNotification,
  });

  final SuggestionPolicy policy;
  final NativePermissionState permissions;
  final PlatformCapabilities capabilities;
  final ValueChanged<SuggestionPolicy> onPolicyChanged;
  final ValueChanged<bool> onToggleBackground;
  final VoidCallback onOpenPermissions;
  final VoidCallback onSimulateHighUsage;
  final VoidCallback onTestNotification;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Monitor de Uso & Simulador',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  permissions.allGranted
                      ? Icons.verified_user_outlined
                      : Icons.privacy_tip_outlined,
                  color: permissions.allGranted
                      ? colors.primary
                      : colors.onSurfaceVariant,
                ),
                title: Text(
                  permissions.allGranted
                      ? 'Permissões Android ativas'
                      : 'Permissões Android pendentes',
                ),
                subtitle: Text(
                  'Uso: ${permissions.usageStatsGranted ? "OK" : "Pendente"} • '
                  'Notificações: ${permissions.notificationsGranted ? "OK" : "Pendente"}',
                ),
                trailing: TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    onOpenPermissions();
                  },
                  child: const Text('Configurar'),
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Monitorar em segundo plano'),
                subtitle: Text(
                  capabilities.supportsBackgroundMonitor
                      ? 'Checagem periódica via Android JobScheduler (15 min+)'
                      : 'Disponível apenas em dispositivo Android',
                ),
                value: policy.backgroundMonitoringEnabled,
                onChanged: capabilities.supportsBackgroundMonitor
                    ? onToggleBackground
                    : null,
              ),
              const SizedBox(height: 12),
              Text(
                'Consumo elevado a partir de',
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 15, label: Text('15 min')),
                  ButtonSegment(value: 25, label: Text('25 min')),
                  ButtonSegment(value: 45, label: Text('45 min')),
                ],
                selected: {policy.highUsageThresholdMinutes},
                onSelectionChanged: (selected) {
                  onPolicyChanged(
                    policy.copyWith(highUsageThresholdMinutes: selected.first),
                  );
                },
              ),
              const SizedBox(height: 16),
              Text(
                'Sem concluir tarefas há pelo menos',
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 30, label: Text('30 min')),
                  ButtonSegment(value: 60, label: Text('60 min')),
                  ButtonSegment(value: 120, label: Text('120 min')),
                ],
                selected: {policy.idleSinceLastHabitMinutes},
                onSelectionChanged: (selected) {
                  onPolicyChanged(
                    policy.copyWith(idleSinceLastHabitMinutes: selected.first),
                  );
                },
              ),
              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 12),
              Text('Simulador MVP', style: theme.textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                'Valide imediatamente a detecção de ociosidade + consumo elevado sem aguardar o intervalo real.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      onSimulateHighUsage();
                    },
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Simular consumo elevado (35 min)'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      onTestNotification();
                    },
                    icon: const Icon(Icons.notifications_active_outlined),
                    label: const Text('Testar notificação nativa'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
