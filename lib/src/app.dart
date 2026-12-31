import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaibhav_geometer_app/src/constants.dart';
import 'package:vaibhav_geometer_app/src/model/settings/app_settings.dart';
import 'package:vaibhav_geometer_app/src/styles/app_theme.dart';
import 'package:vaibhav_geometer_app/src/tab_scaffold.dart';

class VaibhavGeometerApp extends ConsumerWidget {
  const VaibhavGeometerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final isAmoled = settings.themeMode == AppThemeMode.amoled;
    final themeMode = switch (settings.themeMode) {
      AppThemeMode.system => ThemeMode.system,
      AppThemeMode.light => ThemeMode.light,
      AppThemeMode.dark || AppThemeMode.amoled => ThemeMode.dark,
    };

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: buildAppTheme(brightness: Brightness.light, isAmoled: false),
      darkTheme: buildAppTheme(brightness: Brightness.dark, isAmoled: isAmoled),
      home: const AppTabScaffold(),
    );
  }
}
