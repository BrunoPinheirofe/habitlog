import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitlog/features/usage_monitor/data/native_usage_gateway.dart';
import 'package:habitlog/features/usage_monitor/domain/usage_snapshot.dart';
import 'package:habitlog/features/usage_monitor/presentation/usage_permissions_page.dart';

class _FakeUsageGateway implements NativeUsageGateway {
  NativePermissionState permissions = const NativePermissionState.denied();
  var openedUsageSettings = false;
  var openedAppDetails = false;
  var requestedNotifications = false;

  @override
  Future<NativePermissionState> checkPermissions() async => permissions;

  @override
  Future<bool> openUsageAccessSettings() async {
    openedUsageSettings = true;
    permissions = const NativePermissionState(
      usageStatsGranted: true,
      notificationsGranted: false,
    );
    return true;
  }

  @override
  Future<bool> openAppDetailsSettings() async {
    openedAppDetails = true;
    return true;
  }

  @override
  Future<bool> requestNotificationPermission() async {
    requestedNotifications = true;
    permissions = NativePermissionState(
      usageStatsGranted: permissions.usageStatsGranted,
      notificationsGranted: true,
    );
    return true;
  }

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
  Future<UsageSnapshot> getUsageSnapshot() async =>
      UsageSnapshot.unavailable(capturedAt: DateTime.now());

  @override
  Stream<String> get notificationTaps => const Stream.empty();

  @override
  Future<bool> setBackgroundMonitoring(bool enabled) async => true;

  @override
  Future<bool> showSuggestionNotification({
    required String habitId,
    required String habitName,
    required String title,
    required String body,
  }) async => true;
}

void main() {
  testWidgets('UsagePermissionsPage opens Android settings and refreshes', (
    tester,
  ) async {
    final gateway = _FakeUsageGateway();

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: true),
        home: UsagePermissionsPage(usageGateway: gateway),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pendente'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -150));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abrir detalhes do app'));
    await tester.pump();
    expect(gateway.openedAppDetails, isTrue);

    await tester.drag(find.byType(ListView), const Offset(0, 150));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abrir configurações de uso'));
    await tester.pump();
    expect(gateway.openedUsageSettings, isTrue);

    // Simulates returning from Android Usage Access settings.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(find.text('Concedido'), findsOneWidget);
    expect(find.text('Pendente'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Permitir notificações'), 150);
    await tester.tap(find.text('Permitir notificações'));
    await tester.pumpAndSettle();

    expect(gateway.requestedNotifications, isTrue);
    expect(find.text('Concedido'), findsNWidgets(2));
    expect(find.text('Tudo pronto, voltar ao app'), findsOneWidget);
  });
}
