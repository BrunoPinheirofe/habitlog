import 'dart:async';

import 'package:flutter/material.dart';

import '../../usage_monitor/data/habit_storage_gateway.dart';
import '../../usage_monitor/data/native_usage_gateway.dart';
import '../../usage_monitor/domain/suggestion_engine.dart';
import '../../usage_monitor/domain/suggestion_policy.dart';
import '../../usage_monitor/domain/task_suggestion.dart';
import '../../usage_monitor/domain/usage_snapshot.dart';
import '../../usage_monitor/presentation/monitor_settings_sheet.dart';
import '../../usage_monitor/presentation/suggestion_banner.dart';
import '../../usage_monitor/presentation/usage_permissions_page.dart';
import '../domain/habit.dart';
import 'habit_tile.dart';
import 'usage_status_cards.dart';

/// Main screen combining daily habits with native Android usage suggestions.
class HabitsHomePage extends StatefulWidget {
  const HabitsHomePage({
    super.key,
    required this.usageGateway,
    required this.storageGateway,
    this.suggestionEngine = const SuggestionEngine(),
    this.clock,
  });

  final NativeUsageGateway usageGateway;
  final HabitStorageGateway storageGateway;
  final SuggestionEngine suggestionEngine;
  final DateTime Function()? clock;

  @override
  State<HabitsHomePage> createState() => _HabitsHomePageState();
}

class _HabitsHomePageState extends State<HabitsHomePage>
    with WidgetsBindingObserver {
  List<Habit> _habits = const [];
  SuggestionPolicy _policy = const SuggestionPolicy();
  PlatformCapabilities _capabilities = const PlatformCapabilities.unsupported();
  NativePermissionState _permissions = const NativePermissionState.denied();
  UsageSnapshot? _snapshot;
  TaskSuggestion? _activeSuggestion;
  DateTime? _lastHabitCompletedAt;
  DateTime? _lastSuggestedAt;
  int _rotationIndex = 0;
  bool _isLoading = true;
  StreamSubscription<String>? _tapSubscription;

  DateTime get _now => (widget.clock ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _tapSubscription = widget.usageGateway.notificationTaps.listen(
      _focusSuggestedHabit,
    );
    _initialize();
  }

  @override
  void dispose() {
    _tapSubscription?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshTelemetry();
    }
  }

  Future<void> _initialize() async {
    final stored = await widget.storageGateway.loadState();
    final capabilities = await widget.usageGateway.getPlatformCapabilities();
    final permissions = await widget.usageGateway.checkPermissions();
    final snapshot = await widget.usageGateway.getUsageSnapshot();
    final launchHabitId = await widget.usageGateway
        .consumeInitialLaunchSuggestion();

    final initialHabits = (stored != null && stored.habits.isNotEmpty)
        ? stored.habits
        : _defaultSeedHabits(_now);

    if (!mounted) return;
    setState(() {
      _habits = initialHabits;
      _policy = stored?.policy ?? const SuggestionPolicy();
      _lastHabitCompletedAt = stored?.lastHabitCompletedAt;
      _lastSuggestedAt = stored?.lastSuggestedAt;
      _capabilities = capabilities;
      _permissions = permissions;
      _snapshot = snapshot;
      _isLoading = false;
    });

    if (stored == null) {
      await _persistState();
    }

    if (launchHabitId != null) {
      _focusSuggestedHabit(launchHabitId);
    } else {
      _evaluateSuggestion();
    }
  }

  List<Habit> _defaultSeedHabits(DateTime now) => [
    Habit(id: 'seed-1', name: 'Beber um copo de água', createdAt: now),
    Habit(id: 'seed-2', name: 'Ler 10 páginas', createdAt: now),
    Habit(id: 'seed-3', name: 'Alongar por 5 minutos', createdAt: now),
  ];

  Future<void> _refreshTelemetry() async {
    final capabilities = await widget.usageGateway.getPlatformCapabilities();
    final permissions = await widget.usageGateway.checkPermissions();
    final snapshot = await widget.usageGateway.getUsageSnapshot();
    if (!mounted) return;
    setState(() {
      _capabilities = capabilities;
      _permissions = permissions;
      _snapshot = snapshot;
    });
    _evaluateSuggestion();
  }

  void _evaluateSuggestion({
    UsageSnapshot? overrideSnapshot,
    bool ignoreCooldown = false,
  }) {
    final snapshot = overrideSnapshot ?? _snapshot;
    if (snapshot == null) return;

    final suggestion = widget.suggestionEngine.evaluate(
      snapshot: snapshot,
      habits: _habits,
      policy: _policy,
      now: _now,
      lastHabitCompletedAt: _lastHabitCompletedAt,
      lastSuggestedAt: _lastSuggestedAt,
      rotationIndex: _rotationIndex,
      ignoreCooldown: ignoreCooldown,
    );

    setState(() {
      _activeSuggestion = suggestion;
    });
  }

  void _focusSuggestedHabit(String habitId) {
    final matchIndex = _habits
        .where((h) => !h.isCompleted)
        .toList()
        .indexWhere((h) => h.id == habitId);
    if (matchIndex < 0) return;

    final pending = _habits.where((h) => !h.isCompleted).toList();
    final snapshot = _snapshot;
    setState(() {
      _rotationIndex = matchIndex;
      _activeSuggestion = TaskSuggestion(
        habit: pending[matchIndex],
        continuousSessionMinutes: snapshot?.continuousSessionMinutes ?? 0,
        recentWindowMinutes: snapshot?.recentWindowMinutes ?? 0,
        idleMinutes: _lastHabitCompletedAt == null
            ? null
            : _now.difference(_lastHabitCompletedAt!).inMinutes,
        generatedAt: _now,
        isSimulated: snapshot?.source == UsageSource.simulated,
      );
    });
  }

  Future<void> _persistState() async {
    await widget.storageGateway.syncState(
      PersistedMonitorState(
        habits: _habits,
        policy: _policy,
        lastHabitCompletedAt: _lastHabitCompletedAt,
        lastSuggestedAt: _lastSuggestedAt,
      ),
    );
  }

  Future<void> _toggleHabit(Habit updated) async {
    final now = _now;
    setState(() {
      _habits = [
        for (final habit in _habits)
          if (habit.id == updated.id) updated else habit,
      ];
      if (updated.isCompleted) {
        _lastHabitCompletedAt = now;
        if (_activeSuggestion?.habit.id == updated.id) {
          _activeSuggestion = null;
        }
      }
    });
    await _persistState();
    _evaluateSuggestion();
  }

  Future<void> _acceptSuggestion() async {
    final suggestion = _activeSuggestion;
    if (suggestion == null) return;
    await _toggleHabit(suggestion.habit.toggle());
  }

  void _nextSuggestion() {
    final pendingCount = _habits.where((h) => !h.isCompleted).length;
    if (pendingCount <= 1) return;
    setState(() {
      _rotationIndex = (_rotationIndex + 1) % pendingCount;
    });
    _evaluateSuggestion(ignoreCooldown: true);
  }

  Future<void> _dismissSuggestion() async {
    setState(() {
      _lastSuggestedAt = _now;
      _activeSuggestion = null;
    });
    await _persistState();
  }

  Future<void> _openPermissionsPage() async {
    await Navigator.of(context).push<NativePermissionState>(
      MaterialPageRoute(
        builder: (_) => UsagePermissionsPage(usageGateway: widget.usageGateway),
      ),
    );
    await _refreshTelemetry();
  }

  void _simulateHighUsage() {
    final simulated = UsageSnapshot(
      screenTimeTodayMinutes: 95,
      recentWindowMinutes: 35,
      continuousSessionMinutes: 35,
      unlockCountLastHour: 7,
      capturedAt: _now,
      source: UsageSource.simulated,
      permissionStatus: UsagePermissionStatus.granted,
    );
    setState(() {
      _snapshot = simulated;
    });
    _evaluateSuggestion(overrideSnapshot: simulated, ignoreCooldown: true);
  }

  Future<void> _testNativeNotification() async {
    final pending = _habits.where((h) => !h.isCompleted).toList();
    if (pending.isEmpty) {
      _showSnackBar('Crie ou reabra um hábito pendente para testar.');
      return;
    }

    var notificationsGranted = _permissions.notificationsGranted;
    if (!notificationsGranted) {
      notificationsGranted = await widget.usageGateway
          .requestNotificationPermission();
      await _refreshTelemetry();
    }

    final habit = pending[_rotationIndex % pending.length];
    final posted = await widget.usageGateway.showSuggestionNotification(
      habitId: habit.id,
      habitName: habit.name,
      title: 'Hora de uma pausa produtiva',
      body: 'Você está no celular há 35 min. Que tal: ${habit.name}?',
    );
    _showSnackBar(
      posted
          ? 'Notificação enviada para "${habit.name}".'
          : 'Permissão de notificação ou canal nativo indisponível.',
    );
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openMonitorSettings() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => StatefulBuilder(
        builder: (context, setSheetState) {
          return MonitorSettingsSheet(
            policy: _policy,
            permissions: _permissions,
            capabilities: _capabilities,
            onPolicyChanged: (nextPolicy) async {
              setState(() => _policy = nextPolicy);
              setSheetState(() {});
              await _persistState();
              _evaluateSuggestion();
            },
            onToggleBackground: (enabled) async {
              final scheduled = await widget.usageGateway
                  .setBackgroundMonitoring(enabled);
              final nextPolicy = _policy.copyWith(
                backgroundMonitoringEnabled: enabled && scheduled,
              );
              setState(() => _policy = nextPolicy);
              setSheetState(() {});
              await _persistState();
            },
            onOpenPermissions: _openPermissionsPage,
            onSimulateHighUsage: _simulateHighUsage,
            onTestNotification: _testNativeNotification,
          );
        },
      ),
    );
  }

  Future<void> _showAddHabitDialog() async {
    final controller = TextEditingController();
    String? errorText;

    final createdName = await showDialog<String>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Novo hábito'),
          content: TextField(
            controller: controller,
            autofocus: true,
            maxLength: Habit.maxNameLength,
            decoration: InputDecoration(
              labelText: 'Nome da tarefa',
              hintText: 'Ex.: Ler 10 páginas',
              errorText: errorText,
            ),
            onSubmitted: (_) {
              final trimmed = controller.text.trim();
              if (trimmed.isEmpty) {
                setDialogState(() => errorText = 'Digite um nome válido');
                return;
              }
              Navigator.of(context).pop(trimmed);
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                final trimmed = controller.text.trim();
                if (trimmed.isEmpty) {
                  setDialogState(() => errorText = 'Digite um nome válido');
                  return;
                }
                Navigator.of(context).pop(trimmed);
              },
              child: const Text('Adicionar'),
            ),
          ],
        ),
      ),
    );

    if (createdName == null) return;
    final now = _now;
    final habit = Habit(
      id: 'habit-${now.microsecondsSinceEpoch}',
      name: createdName,
      createdAt: now,
    );
    setState(() {
      _habits = [..._habits, habit];
    });
    await _persistState();
    _evaluateSuggestion();
  }

  @override
  Widget build(BuildContext context) {
    final pendingCount = _habits.where((h) => !h.isCompleted).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('HabitLog'),
        actions: [
          IconButton(
            tooltip: 'Monitor e simulador',
            onPressed: _openMonitorSettings,
            icon: const Icon(Icons.tune),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _refreshTelemetry,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_capabilities.supportsUsageStats &&
                      !_permissions.usageStatsGranted) ...[
                    UsagePermissionCalloutCard(onTap: _openPermissionsPage),
                    const SizedBox(height: 12),
                  ],
                  UsageTelemetrySummaryCard(
                    snapshot: _snapshot,
                    backgroundEnabled: _policy.backgroundMonitoringEnabled,
                    onConfigure: _openMonitorSettings,
                  ),
                  if (_activeSuggestion != null) ...[
                    const SizedBox(height: 12),
                    SuggestionBanner(
                      suggestion: _activeSuggestion!,
                      hasAlternative: pendingCount > 1,
                      onAccept: _acceptSuggestion,
                      onNext: _nextSuggestion,
                      onDismiss: _dismissSuggestion,
                    ),
                  ],
                  const SizedBox(height: 16),
                  Text(
                    'Suas tarefas ($pendingCount pendentes)',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  for (final habit in _habits) ...[
                    HabitTile(habit: habit, onToggle: _toggleHabit),
                    const SizedBox(height: 8),
                  ],
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddHabitDialog,
        icon: const Icon(Icons.add),
        label: const Text('Novo hábito'),
      ),
    );
  }
}
