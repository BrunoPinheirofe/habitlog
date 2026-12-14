import 'package:flutter/material.dart';

import 'features/habits/presentation/habits_home_page.dart';
import 'features/usage_monitor/data/habit_storage_gateway.dart';
import 'features/usage_monitor/data/native_usage_gateway.dart';

void main() {
  runApp(const MyApp());
}

/// Root widget for HabitLog with Material 3 tokens and optional gateway injection.
class MyApp extends StatelessWidget {
  const MyApp({super.key, this.usageGateway, this.storageGateway, this.clock});

  final NativeUsageGateway? usageGateway;
  final HabitStorageGateway? storageGateway;
  final DateTime Function()? clock;

  static ThemeData _buildTheme({
    required Brightness brightness,
    required Color primary,
    required Color onPrimary,
    required Color surface,
    required Color surfaceContainer,
    required Color surfaceContainerHighest,
    required Color onSurface,
    required Color onSurfaceVariant,
    required Color outline,
  }) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: onPrimary,
      secondary: brightness == Brightness.light
          ? const Color(0xFF5C5F66)
          : const Color(0xFFB0B3B8),
      onSecondary: brightness == Brightness.light
          ? const Color(0xFFFFFFFF)
          : const Color(0xFF1A1D20),
      error: brightness == Brightness.light
          ? const Color(0xFFB3261E)
          : const Color(0xFFCF6679),
      onError: brightness == Brightness.light
          ? const Color(0xFFFFFFFF)
          : const Color(0xFF000000),
      surface: surface,
      onSurface: onSurface,
      surfaceContainer: surfaceContainer,
      surfaceContainerHighest: surfaceContainerHighest,
      onSurfaceVariant: onSurfaceVariant,
      outline: outline,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: surface,
      textTheme: const TextTheme(
        titleLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
        labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HabitLog',
      theme: _buildTheme(
        brightness: Brightness.light,
        primary: const Color(0xFF1E7A46),
        onPrimary: const Color(0xFFFFFFFF),
        surface: const Color(0xFFFAFAFA),
        surfaceContainer: const Color(0xFFFFFFFF),
        surfaceContainerHighest: const Color(0xFFF2F2F2),
        onSurface: const Color(0xFF1A1A1A),
        onSurfaceVariant: const Color(0xFF494949),
        outline: const Color(0xFFC9C9C9),
      ),
      darkTheme: _buildTheme(
        brightness: Brightness.dark,
        primary: const Color(0xFF5CD085),
        onPrimary: const Color(0xFF0B3A1E),
        surface: const Color(0xFF121212),
        surfaceContainer: const Color(0xFF1E1E1E),
        surfaceContainerHighest: const Color(0xFF2A2A2A),
        onSurface: const Color(0xFFE6E6E6),
        onSurfaceVariant: const Color(0xFFA8A8A8),
        outline: const Color(0xFF444449),
      ),
      home: HabitsHomePage(
        usageGateway: usageGateway ?? MethodChannelNativeUsageGateway(),
        storageGateway: storageGateway ?? MethodChannelHabitStorageGateway(),
        clock: clock,
      ),
    );
  }
}
