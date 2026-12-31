import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vaibhav_geometer_app/src/constants.dart';
import 'package:vaibhav_geometer_app/src/styles/app_theme.dart';

/// Provider supplying the initialized [SharedPreferences] instance, overridden at bootstrap.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider must be overridden in main()'),
);

class AppSettingsState {
  const AppSettingsState({
    this.themeMode = AppThemeMode.dark,
    this.hapticsEnabled = true,
    this.targetDailyPace = 10,
  });

  final AppThemeMode themeMode;
  final bool hapticsEnabled;
  final int targetDailyPace;

  AppSettingsState copyWith({AppThemeMode? themeMode, bool? hapticsEnabled, int? targetDailyPace}) {
    return AppSettingsState(
      themeMode: themeMode ?? this.themeMode,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      targetDailyPace: targetDailyPace ?? this.targetDailyPace,
    );
  }
}

class AppSettingsNotifier extends Notifier<AppSettingsState> {
  @override
  AppSettingsState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final rawMode = prefs.getString(AppConstants.prefThemeMode) ?? 'dark';
    final mode = AppThemeMode.values.firstWhere(
      (m) => m.name == rawMode,
      orElse: () => AppThemeMode.dark,
    );
    return AppSettingsState(
      themeMode: mode,
      hapticsEnabled: prefs.getBool(AppConstants.prefHaptics) ?? true,
      targetDailyPace: prefs.getInt(AppConstants.prefTargetDailyPace) ?? 10,
    );
  }

  Future<void> setThemeMode(AppThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await ref.read(sharedPreferencesProvider).setString(AppConstants.prefThemeMode, mode.name);
  }

  Future<void> setHapticsEnabled(bool enabled) async {
    state = state.copyWith(hapticsEnabled: enabled);
    await ref.read(sharedPreferencesProvider).setBool(AppConstants.prefHaptics, enabled);
  }

  Future<void> setTargetDailyPace(int pace) async {
    final clamped = pace.clamp(1, 100);
    state = state.copyWith(targetDailyPace: clamped);
    await ref.read(sharedPreferencesProvider).setInt(AppConstants.prefTargetDailyPace, clamped);
  }
}

final appSettingsProvider = NotifierProvider<AppSettingsNotifier, AppSettingsState>(
  AppSettingsNotifier.new,
);
