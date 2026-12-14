import 'package:flutter/material.dart';

import '../data/native_usage_gateway.dart';

/// Guided setup screen that takes the user to Android Usage Access settings
/// and requests notification permission, refreshing automatically on resume.
class UsagePermissionsPage extends StatefulWidget {
  const UsagePermissionsPage({super.key, required this.usageGateway});

  final NativeUsageGateway usageGateway;

  @override
  State<UsagePermissionsPage> createState() => _UsagePermissionsPageState();
}

class _UsagePermissionsPageState extends State<UsagePermissionsPage>
    with WidgetsBindingObserver {
  NativePermissionState _permissions = const NativePermissionState.denied();
  bool _isLoading = true;
  bool _openedSettingsError = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshPermissions();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshPermissions();
    }
  }

  Future<void> _refreshPermissions() async {
    final permissions = await widget.usageGateway.checkPermissions();
    if (!mounted) return;
    setState(() {
      _permissions = permissions;
      _isLoading = false;
    });
  }

  Future<void> _openUsageSettings() async {
    final opened = await widget.usageGateway.openUsageAccessSettings();
    if (!mounted) return;
    setState(() {
      _openedSettingsError = !opened;
    });
  }

  Future<void> _openAppDetails() async {
    final opened = await widget.usageGateway.openAppDetailsSettings();
    if (!mounted) return;
    setState(() {
      _openedSettingsError = !opened;
    });
  }

  Future<void> _requestNotifications() async {
    await widget.usageGateway.requestNotificationPermission();
    await _refreshPermissions();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Configurar permissões')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Para identificar momentos de uso prolongado do celular e sugerir uma tarefa na hora certa, o HabitLog precisa de duas permissões no Android.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Todos os cálculos acontecem localmente no aparelho.',
              style: theme.textTheme.bodySmall?.copyWith(color: colors.primary),
            ),
            const SizedBox(height: 16),
            _PermissionStepCard(
              stepNumber: '1',
              title: 'Acesso a dados de uso',
              description:
                  'O Android exige ativação manual nas configurações do sistema:\n'
                  '1. Toque em "Abrir configurações de uso"\n'
                  '2. Escolha HabitLog na lista\n'
                  '3. Ative "Permitir acesso de uso" e volte aqui',
              granted: _permissions.usageStatsGranted,
              isLoading: _isLoading,
              actionLabel: 'Abrir configurações de uso',
              onAction: _openUsageSettings,
            ),
            if (!_permissions.usageStatsGranted) ...[
              const SizedBox(height: 12),
              _RestrictedSettingsHelpCard(onOpenAppDetails: _openAppDetails),
            ],
            if (_openedSettingsError) ...[
              const SizedBox(height: 8),
              Text(
                'Não foi possível abrir as configurações neste dispositivo.',
                style: theme.textTheme.bodySmall?.copyWith(color: colors.error),
              ),
            ],
            const SizedBox(height: 12),
            _PermissionStepCard(
              stepNumber: '2',
              title: 'Notificações',
              description: 'Permite enviar um lembrete discreto com uma tarefa pendente quando você estiver há muito tempo no celular.',
              granted: _permissions.notificationsGranted,
              isLoading: _isLoading,
              actionLabel: 'Permitir notificações',
              onAction: _requestNotifications,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => Navigator.of(context).pop(_permissions),
              icon: Icon(
                _permissions.allGranted ? Icons.check_circle : Icons.arrow_back,
              ),
              label: Text(
                _permissions.allGranted
                    ? 'Tudo pronto, voltar ao app'
                    : 'Voltar para tarefas',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PermissionStepCard extends StatelessWidget {
  const _PermissionStepCard({
    required this.stepNumber,
    required this.title,
    required this.description,
    required this.granted,
    required this.isLoading,
    required this.actionLabel,
    required this.onAction,
  });

  final String stepNumber;
  final String title;
  final String description;
  final bool granted;
  final bool isLoading;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      elevation: 0,
      color: colors.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colors.outline.withValues(alpha: 0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: granted
                      ? colors.primary
                      : colors.surfaceContainerHighest,
                  foregroundColor: granted
                      ? colors.onPrimary
                      : colors.onSurface,
                  child: granted
                      ? const Icon(Icons.check, size: 16)
                      : Text(stepNumber, style: theme.textTheme.labelLarge),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(title, style: theme.textTheme.titleLarge)),
                _StatusBadge(granted: granted, isLoading: isLoading),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              description,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            if (!granted) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.open_in_new, size: 18),
                label: Text(actionLabel),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RestrictedSettingsHelpCard extends StatelessWidget {
  const _RestrictedSettingsHelpCard({required this.onOpenAppDetails});

  final VoidCallback onOpenAppDetails;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      elevation: 0,
      color: colors.surfaceContainerHighest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.lock_outline, size: 18, color: colors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Chave cinza ou "Configuração restrita"?',
                    style: theme.textTheme.labelLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'No Android 13+, apps instalados fora da Play Store bloqueiam essa chave por padrão:\n'
              '1. Toque em "Abrir detalhes do app" abaixo\n'
              '2. Toque no menu ⋮ (canto superior direito)\n'
              '3. Selecione "Permitir configurações restritas"\n'
              '4. Volte e ative o Acesso de Uso no Passo 1',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: onOpenAppDetails,
              icon: const Icon(Icons.settings_applications_outlined, size: 18),
              label: const Text('Abrir detalhes do app'),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.granted, required this.isLoading});

  final bool granted;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (isLoading) {
      return const SizedBox(
        width: 16,
        height: 16,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: granted
            ? colors.primary.withValues(alpha: 0.14)
            : colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        granted ? 'Concedido' : 'Pendente',
        style: theme.textTheme.bodySmall?.copyWith(
          color: granted ? colors.primary : colors.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
