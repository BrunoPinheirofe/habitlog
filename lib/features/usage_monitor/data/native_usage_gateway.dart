import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../domain/usage_snapshot.dart';

/// Capabilities reported by the host platform bridge.
class PlatformCapabilities {
  const PlatformCapabilities({
    required this.platform,
    required this.supportsUsageStats,
    required this.supportsBackgroundMonitor,
  });

  const PlatformCapabilities.unsupported({this.platform = 'unknown'})
    : supportsUsageStats = false,
      supportsBackgroundMonitor = false;

  final String platform;
  final bool supportsUsageStats;
  final bool supportsBackgroundMonitor;
}

/// Permission flags for Android usage access and local notifications.
class NativePermissionState {
  const NativePermissionState({
    required this.usageStatsGranted,
    required this.notificationsGranted,
  });

  const NativePermissionState.denied()
    : usageStatsGranted = false,
      notificationsGranted = false;

  final bool usageStatsGranted;
  final bool notificationsGranted;

  bool get allGranted => usageStatsGranted && notificationsGranted;
}

/// Contract between Flutter UI/domain and the native mobile usage layer.
abstract class NativeUsageGateway {
  Future<PlatformCapabilities> getPlatformCapabilities();

  Future<NativePermissionState> checkPermissions();

  Future<bool> openUsageAccessSettings();

  Future<bool> openAppDetailsSettings();

  Future<bool> requestNotificationPermission();

  Future<UsageSnapshot> getUsageSnapshot();

  Future<bool> setBackgroundMonitoring(bool enabled);

  Future<bool> showSuggestionNotification({
    required String habitId,
    required String habitName,
    required String title,
    required String body,
  });

  Future<String?> consumeInitialLaunchSuggestion();

  Stream<String> get notificationTaps;
}

/// [NativeUsageGateway] backed by Flutter [MethodChannel] and [EventChannel].
class MethodChannelNativeUsageGateway implements NativeUsageGateway {
  MethodChannelNativeUsageGateway({
    MethodChannel? methodChannel,
    EventChannel? eventChannel,
  }) : _channel = methodChannel ?? defaultMethodChannel,
       _eventChannel = eventChannel ?? defaultEventChannel;

  static const methodChannelName = 'com.habitlog/native_usage';
  static const eventChannelName = 'com.habitlog/native_usage_events';

  static const MethodChannel defaultMethodChannel = MethodChannel(
    methodChannelName,
  );
  static const EventChannel defaultEventChannel = EventChannel(
    eventChannelName,
  );

  final MethodChannel _channel;
  final EventChannel _eventChannel;
  Stream<String>? _cachedTapStream;

  @override
  Future<PlatformCapabilities> getPlatformCapabilities() async {
    final map = await _invokeMap('getPlatformCapabilities');
    if (map == null) {
      return const PlatformCapabilities.unsupported();
    }
    return PlatformCapabilities(
      platform: map['platform'] as String? ?? 'unknown',
      supportsUsageStats: map['supportsUsageStats'] as bool? ?? false,
      supportsBackgroundMonitor:
          map['supportsBackgroundMonitor'] as bool? ?? false,
    );
  }

  @override
  Future<NativePermissionState> checkPermissions() async {
    final map = await _invokeMap('checkPermissions');
    if (map == null) {
      return const NativePermissionState.denied();
    }
    return NativePermissionState(
      usageStatsGranted: map['usageStatsGranted'] as bool? ?? false,
      notificationsGranted: map['notificationsGranted'] as bool? ?? false,
    );
  }

  @override
  Future<bool> openUsageAccessSettings() =>
      _invokeBool('openUsageAccessSettings');

  @override
  Future<bool> openAppDetailsSettings() =>
      _invokeBool('openAppDetailsSettings');

  @override
  Future<bool> requestNotificationPermission() =>
      _invokeBool('requestNotificationPermission');

  @override
  Future<UsageSnapshot> getUsageSnapshot() async {
    final map = await _invokeMap('getUsageSnapshot');
    if (map == null) {
      return UsageSnapshot.unavailable(capturedAt: DateTime.now());
    }
    return UsageSnapshot.fromMap(map);
  }

  @override
  Future<bool> setBackgroundMonitoring(bool enabled) =>
      _invokeBool('setBackgroundMonitoring', {'enabled': enabled});

  @override
  Future<bool> showSuggestionNotification({
    required String habitId,
    required String habitName,
    required String title,
    required String body,
  }) => _invokeBool('showSuggestionNotification', {
    'habitId': habitId,
    'habitName': habitName,
    'title': title,
    'body': body,
  });

  @override
  Future<String?> consumeInitialLaunchSuggestion() async {
    try {
      final result = await _channel.invokeMethod<String>(
        'consumeInitialLaunchSuggestion',
      );
      if (result == null || result.isEmpty) {
        return null;
      }
      return result;
    } on MissingPluginException catch (error) {
      _logBridgeUnavailable('consumeInitialLaunchSuggestion', error);
      return null;
    } on PlatformException catch (error) {
      _logBridgeFailure('consumeInitialLaunchSuggestion', error);
      return null;
    }
  }

  @override
  Stream<String> get notificationTaps {
    return _cachedTapStream ??= _buildNotificationTapStream();
  }

  Stream<String> _buildNotificationTapStream() {
    return _eventChannel
        .receiveBroadcastStream()
        .transform(
          StreamTransformer<Object?, String>.fromHandlers(
            handleData: (event, sink) {
              if (event is Map) {
                final type = event['type'];
                final habitId = event['habitId'];
                if (type == 'notificationTapped' &&
                    habitId is String &&
                    habitId.isNotEmpty) {
                  sink.add(habitId);
                }
              }
            },
            handleError: (error, stackTrace, sink) {
              // Ignore missing plugin errors on non-Android targets.
              if (error is MissingPluginException) {
                _logBridgeUnavailable('notificationTaps', error);
                return;
              }
              debugPrint('NativeUsageGateway stream error: $error');
            },
          ),
        )
        .asBroadcastStream();
  }

  Future<Map<String, Object?>?> _invokeMap(
    String method, [
    Map<String, Object?>? arguments,
  ]) async {
    try {
      final raw = await _channel.invokeMapMethod<Object?, Object?>(
        method,
        arguments,
      );
      if (raw == null) {
        return null;
      }
      return {
        for (final entry in raw.entries)
          if (entry.key is String) entry.key as String: entry.value,
      };
    } on MissingPluginException catch (error) {
      _logBridgeUnavailable(method, error);
      return null;
    } on PlatformException catch (error) {
      _logBridgeFailure(method, error);
      return null;
    }
  }

  Future<bool> _invokeBool(
    String method, [
    Map<String, Object?>? arguments,
  ]) async {
    try {
      final result = await _channel.invokeMethod<bool>(method, arguments);
      return result ?? false;
    } on MissingPluginException catch (error) {
      _logBridgeUnavailable(method, error);
      return false;
    } on PlatformException catch (error) {
      _logBridgeFailure(method, error);
      return false;
    }
  }

  void _logBridgeUnavailable(String method, MissingPluginException error) {
    debugPrint('NativeUsageGateway.$method unavailable on this target: $error');
  }

  void _logBridgeFailure(String method, PlatformException error) {
    debugPrint(
      'NativeUsageGateway.$method failed: ${error.code} ${error.message}',
    );
  }
}
