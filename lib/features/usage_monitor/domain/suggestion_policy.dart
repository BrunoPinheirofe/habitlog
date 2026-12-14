/// Configuration thresholds for triggering task suggestions.
class SuggestionPolicy {
  const SuggestionPolicy({
    this.highUsageThresholdMinutes = 25,
    this.idleSinceLastHabitMinutes = 60,
    this.cooldownMinutes = 45,
    this.backgroundMonitoringEnabled = false,
  });

  factory SuggestionPolicy.fromMap(Map<String, Object?> map) {
    return SuggestionPolicy(
      highUsageThresholdMinutes:
          (map['highUsageThresholdMinutes'] as num?)?.toInt() ?? 25,
      idleSinceLastHabitMinutes:
          (map['idleSinceLastHabitMinutes'] as num?)?.toInt() ?? 60,
      cooldownMinutes: (map['cooldownMinutes'] as num?)?.toInt() ?? 45,
      backgroundMonitoringEnabled:
          map['backgroundMonitoringEnabled'] as bool? ?? false,
    );
  }

  final int highUsageThresholdMinutes;
  final int idleSinceLastHabitMinutes;
  final int cooldownMinutes;
  final bool backgroundMonitoringEnabled;

  SuggestionPolicy copyWith({
    int? highUsageThresholdMinutes,
    int? idleSinceLastHabitMinutes,
    int? cooldownMinutes,
    bool? backgroundMonitoringEnabled,
  }) {
    return SuggestionPolicy(
      highUsageThresholdMinutes:
          highUsageThresholdMinutes ?? this.highUsageThresholdMinutes,
      idleSinceLastHabitMinutes:
          idleSinceLastHabitMinutes ?? this.idleSinceLastHabitMinutes,
      cooldownMinutes: cooldownMinutes ?? this.cooldownMinutes,
      backgroundMonitoringEnabled:
          backgroundMonitoringEnabled ?? this.backgroundMonitoringEnabled,
    );
  }

  Map<String, Object?> toMap() => {
    'highUsageThresholdMinutes': highUsageThresholdMinutes,
    'idleSinceLastHabitMinutes': idleSinceLastHabitMinutes,
    'cooldownMinutes': cooldownMinutes,
    'backgroundMonitoringEnabled': backgroundMonitoringEnabled,
  };
}
