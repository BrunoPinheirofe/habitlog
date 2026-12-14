import 'package:flutter_test/flutter_test.dart';
import 'package:habitlog/features/usage_monitor/data/native_usage_gateway.dart';
import 'package:habitlog/features/usage_monitor/domain/usage_snapshot.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannelNativeUsageGateway.defaultMethodChannel;

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  group('MethodChannelNativeUsageGateway', () {
    test('falls back safely when plugin is not registered', () async {
      final gateway = MethodChannelNativeUsageGateway();

      final caps = await gateway.getPlatformCapabilities();
      final perms = await gateway.checkPermissions();
      final snapshot = await gateway.getUsageSnapshot();
      final opened = await gateway.openUsageAccessSettings();
      final openedDetails = await gateway.openAppDetailsSettings();

      expect(caps.supportsUsageStats, isFalse);
      expect(perms.allGranted, isFalse);
      expect(snapshot.source, UsageSource.unavailable);
      expect(snapshot.permissionStatus, UsagePermissionStatus.unsupported);
      expect(opened, isFalse);
      expect(openedDetails, isFalse);
    });

    test(
      'parses capabilities, permissions and snapshot from channel',
      () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async {
              switch (call.method) {
                case 'getPlatformCapabilities':
                  return {
                    'platform': 'android',
                    'supportsUsageStats': true,
                    'supportsBackgroundMonitor': true,
                  };
                case 'checkPermissions':
                  return {
                    'usageStatsGranted': true,
                    'notificationsGranted': false,
                  };
                case 'getUsageSnapshot':
                  return {
                    'screenTimeTodayMinutes': 120,
                    'recentWindowMinutes': 34,
                    'continuousSessionMinutes': 29,
                    'unlockCountLastHour': 6,
                    'capturedAtMs': 1765728000000,
                    'source': 'androidUsageStats',
                    'permissionStatus': 'granted',
                  };
                default:
                  return null;
              }
            });

        final gateway = MethodChannelNativeUsageGateway();
        final caps = await gateway.getPlatformCapabilities();
        final perms = await gateway.checkPermissions();
        final snapshot = await gateway.getUsageSnapshot();

        expect(caps.platform, 'android');
        expect(caps.supportsUsageStats, isTrue);
        expect(perms.usageStatsGranted, isTrue);
        expect(perms.notificationsGranted, isFalse);
        expect(snapshot.screenTimeTodayMinutes, 120);
        expect(snapshot.recentWindowMinutes, 34);
        expect(snapshot.continuousSessionMinutes, 29);
        expect(snapshot.source, UsageSource.androidUsageStats);
        expect(snapshot.hasUsableTelemetry, isTrue);
      },
    );
  });
}
