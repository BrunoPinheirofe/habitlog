import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:habitlog/features/usage_monitor/data/habit_storage_gateway.dart';
import 'package:habitlog/features/usage_monitor/data/native_usage_gateway.dart';
import 'package:habitlog/features/usage_monitor/domain/usage_snapshot.dart';
import 'package:habitlog/main.dart';

class _FakeUsageGateway implements NativeUsageGateway {
  @override
  Future<NativePermissionState> checkPermissions() async =>
      const NativePermissionState.denied();

  @override
  Future<String?> consumeInitialLaunchSuggestion() async => null;

  @override
  Future<PlatformCapabilities> getPlatformCapabilities() async =>
      const PlatformCapabilities(
        platform: 'android',
        supportsUsageStats: true,
        supportsBackgroundMonitor: true,
      );

  @override
  Future<UsageSnapshot> getUsageSnapshot() async => UsageSnapshot.unavailable(
    capturedAt: DateTime.utc(2026, 12, 14, 15),
    permissionStatus: UsagePermissionStatus.denied,
  );

  @override
  Stream<String> get notificationTaps => const Stream.empty();

  @override
  Future<bool> openUsageAccessSettings() async => true;

  @override
  Future<bool> openAppDetailsSettings() async => true;

  @override
  Future<bool> requestNotificationPermission() async => true;

  @override
  Future<bool> setBackgroundMonitoring(bool enabled) async => enabled;

  @override
  Future<bool> showSuggestionNotification({
    required String habitId,
    required String habitName,
    required String title,
    required String body,
  }) async => true;
}

class _InMemoryStorageGateway implements HabitStorageGateway {
  PersistedMonitorState? state;

  @override
  Future<PersistedMonitorState?> loadState() async => state;

  @override
  Future<void> syncState(PersistedMonitorState nextState) async {
    state = nextState;
  }
}

void main() {
  testWidgets('HabitLog shows tasks, permission callout and simulator banner', (
    tester,
  ) async {
    await tester.pumpWidget(
      MyApp(
        usageGateway: _FakeUsageGateway(),
        storageGateway: _InMemoryStorageGateway(),
        clock: () => DateTime.utc(2026, 12, 14, 15),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('HabitLog'), findsOneWidget);
    expect(find.text('Ativar leitura de uso do Android'), findsOneWidget);
    expect(find.text('Beber um copo de água'), findsOneWidget);

    await tester.tap(find.byTooltip('Monitor e simulador'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Simular consumo elevado (35 min)'));
    await tester.pumpAndSettle();

    expect(
      find.text('Que tal trocar o celular por uma tarefa?'),
      findsOneWidget,
    );
    expect(find.text('Concluir agora'), findsOneWidget);

    await tester.tap(find.text('Concluir agora'));
    await tester.pumpAndSettle();

    expect(find.text('Que tal trocar o celular por uma tarefa?'), findsNothing);
    expect(find.text('Suas tarefas (2 pendentes)'), findsOneWidget);
  });
}
