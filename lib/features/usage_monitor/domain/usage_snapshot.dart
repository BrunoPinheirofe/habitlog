/// Origin of a [UsageSnapshot] reading.
enum UsageSource {
  androidUsageStats,
  simulated,
  unavailable;

  static UsageSource fromWire(String? value) {
    switch (value) {
      case 'androidUsageStats':
        return UsageSource.androidUsageStats;
      case 'simulated':
        return UsageSource.simulated;
      default:
        return UsageSource.unavailable;
    }
  }
}

/// Availability status for native device usage telemetry.
enum UsagePermissionStatus {
  granted,
  denied,
  unsupported;

  static UsagePermissionStatus fromWire(String? value) {
    switch (value) {
      case 'granted':
        return UsagePermissionStatus.granted;
      case 'denied':
        return UsagePermissionStatus.denied;
      default:
        return UsagePermissionStatus.unsupported;
    }
  }
}

/// Immutable telemetry snapshot describing recent mobile usage.
class UsageSnapshot {
  const UsageSnapshot({
    required this.screenTimeTodayMinutes,
    required this.recentWindowMinutes,
    required this.continuousSessionMinutes,
    required this.unlockCountLastHour,
    required this.capturedAt,
    required this.source,
    required this.permissionStatus,
  });

  /// Creates an empty fallback snapshot when native metrics are unavailable.
  factory UsageSnapshot.unavailable({
    required DateTime capturedAt,
    UsagePermissionStatus permissionStatus = UsagePermissionStatus.unsupported,
  }) {
    return UsageSnapshot(
      screenTimeTodayMinutes: 0,
      recentWindowMinutes: 0,
      continuousSessionMinutes: 0,
      unlockCountLastHour: 0,
      capturedAt: capturedAt,
      source: UsageSource.unavailable,
      permissionStatus: permissionStatus,
    );
  }

  /// Creates a snapshot from a platform-channel map payload.
  factory UsageSnapshot.fromMap(Map<String, Object?> map) {
    final capturedAtMs = (map['capturedAtMs'] as num?)?.toInt();
    return UsageSnapshot(
      screenTimeTodayMinutes:
          (map['screenTimeTodayMinutes'] as num?)?.toInt() ?? 0,
      recentWindowMinutes: (map['recentWindowMinutes'] as num?)?.toInt() ?? 0,
      continuousSessionMinutes:
          (map['continuousSessionMinutes'] as num?)?.toInt() ?? 0,
      unlockCountLastHour: (map['unlockCountLastHour'] as num?)?.toInt() ?? 0,
      capturedAt: capturedAtMs != null
          ? DateTime.fromMillisecondsSinceEpoch(capturedAtMs)
          : DateTime.now(),
      source: UsageSource.fromWire(map['source'] as String?),
      permissionStatus: UsagePermissionStatus.fromWire(
        map['permissionStatus'] as String?,
      ),
    );
  }

  final int screenTimeTodayMinutes;
  final int recentWindowMinutes;
  final int continuousSessionMinutes;
  final int unlockCountLastHour;
  final DateTime capturedAt;
  final UsageSource source;
  final UsagePermissionStatus permissionStatus;

  bool get hasUsableTelemetry =>
      source == UsageSource.simulated ||
      permissionStatus == UsagePermissionStatus.granted;
}
