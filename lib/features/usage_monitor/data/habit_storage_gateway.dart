import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../habits/data/habit_codec.dart';
import '../../habits/domain/habit.dart';
import '../domain/suggestion_policy.dart';
import 'native_usage_gateway.dart';

/// Persisted snapshot of habits, policy and suggestion timestamps.
class PersistedMonitorState {
  const PersistedMonitorState({
    required this.habits,
    required this.policy,
    this.lastHabitCompletedAt,
    this.lastSuggestedAt,
  });

  final List<Habit> habits;
  final SuggestionPolicy policy;
  final DateTime? lastHabitCompletedAt;
  final DateTime? lastSuggestedAt;
}

/// Contract for persisting habits and suggestion policy for foreground & background use.
abstract class HabitStorageGateway {
  Future<PersistedMonitorState?> loadState();

  Future<void> syncState(PersistedMonitorState state);
}

/// [HabitStorageGateway] that syncs state over [MethodChannel] into Android
/// `SharedPreferences` so `UsageMonitorJobService` can read it in background.
class MethodChannelHabitStorageGateway implements HabitStorageGateway {
  MethodChannelHabitStorageGateway({MethodChannel? channel})
    : _channel =
          channel ?? MethodChannelNativeUsageGateway.defaultMethodChannel;

  final MethodChannel _channel;
  PersistedMonitorState? _inMemoryFallback;

  @override
  Future<PersistedMonitorState?> loadState() async {
    try {
      final raw = await _channel.invokeMapMethod<Object?, Object?>('loadState');
      if (raw == null) {
        return _inMemoryFallback;
      }

      final habitsJson = raw['habitsJson'] as String?;
      if (habitsJson == null || habitsJson.isEmpty) {
        return _inMemoryFallback;
      }

      final policyJson = raw['policyJson'] as String?;
      final policy = _decodePolicy(policyJson);
      final lastHabitCompletedMs = (raw['lastHabitCompletedAtMs'] as num?)
          ?.toInt();
      final lastSuggestedMs = (raw['lastSuggestedAtMs'] as num?)?.toInt();

      final loaded = PersistedMonitorState(
        habits: HabitCodec.decodeList(habitsJson),
        policy: policy,
        lastHabitCompletedAt: lastHabitCompletedMs != null
            ? DateTime.fromMillisecondsSinceEpoch(lastHabitCompletedMs)
            : null,
        lastSuggestedAt: lastSuggestedMs != null
            ? DateTime.fromMillisecondsSinceEpoch(lastSuggestedMs)
            : null,
      );
      _inMemoryFallback = loaded;
      return loaded;
    } on MissingPluginException catch (error) {
      debugPrint('HabitStorageGateway.loadState unavailable: $error');
      return _inMemoryFallback;
    } on PlatformException catch (error) {
      debugPrint(
        'HabitStorageGateway.loadState failed: ${error.code} ${error.message}',
      );
      return _inMemoryFallback;
    } on FormatException catch (error) {
      debugPrint('HabitStorageGateway.loadState invalid JSON: $error');
      return _inMemoryFallback;
    }
  }

  @override
  Future<void> syncState(PersistedMonitorState state) async {
    _inMemoryFallback = state;
    final payload = <String, Object?>{
      'habitsJson': HabitCodec.encodeList(state.habits),
      'policyJson': jsonEncode(state.policy.toMap()),
      'lastHabitCompletedAtMs':
          state.lastHabitCompletedAt?.millisecondsSinceEpoch,
      'lastSuggestedAtMs': state.lastSuggestedAt?.millisecondsSinceEpoch,
    };

    try {
      await _channel.invokeMethod<void>('syncState', payload);
    } on MissingPluginException catch (error) {
      debugPrint('HabitStorageGateway.syncState unavailable: $error');
    } on PlatformException catch (error) {
      debugPrint(
        'HabitStorageGateway.syncState failed: ${error.code} ${error.message}',
      );
    }
  }

  SuggestionPolicy _decodePolicy(String? policyJson) {
    if (policyJson == null || policyJson.isEmpty) {
      return const SuggestionPolicy();
    }
    final decoded = jsonDecode(policyJson);
    if (decoded is! Map) {
      return const SuggestionPolicy();
    }
    final typed = <String, Object?>{
      for (final entry in decoded.entries)
        if (entry.key is String) entry.key as String: entry.value,
    };
    return SuggestionPolicy.fromMap(typed);
  }
}
