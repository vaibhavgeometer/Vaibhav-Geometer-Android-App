import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaibhav_geometer_app/src/constants.dart';
import 'package:vaibhav_geometer_app/src/model/pdf/pdf_service.dart';
import 'package:vaibhav_geometer_app/src/model/settings/app_settings.dart';
import 'package:vaibhav_geometer_app/src/styles/app_colors.dart';
import 'package:vaibhav_geometer_app/src/styles/app_theme.dart';
import 'package:vaibhav_geometer_app/src/utils/url_helper.dart';
import 'package:vaibhav_geometer_app/src/widgets/common_widgets.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  int _cacheBytes = 0;

  @override
  void initState() {
    super.initState();
    _refreshCacheSize();
  }

  Future<void> _refreshCacheSize() async {
    final bytes = await PdfService.cachedStorageBytes();
    if (mounted) setState(() => _cacheBytes = bytes);
  }

  String _formatBytes(int b) {
    if (b < 1024) return '$b B';
    if (b < 1024 * 1024) return '${(b / 1024).toStringAsFixed(1)} KB';
    return '${(b / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          const SectionHeader(
            title: 'Appearance',
            subtitle: 'Theme selector inspired by lichess-org/mobile',
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                for (final mode in AppThemeMode.values)
                  ListTile(
                    leading: Icon(switch (mode) {
                      AppThemeMode.system => Icons.brightness_auto_outlined,
                      AppThemeMode.dark => Icons.dark_mode_outlined,
                      AppThemeMode.amoled => Icons.contrast,
                      AppThemeMode.light => Icons.light_mode_outlined,
                    }, color: settings.themeMode == mode ? cs.primary : cs.onSurfaceVariant),
                    title: Text(mode.label, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(mode.subtitle, style: const TextStyle(fontSize: 12)),
                    trailing: settings.themeMode == mode
                        ? Icon(Icons.check_circle, color: cs.primary)
                        : null,
                    onTap: () => ref.read(appSettingsProvider.notifier).setThemeMode(mode),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const SectionHeader(title: 'Study & Preferences'),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Haptic Feedback'),
                  subtitle: const Text('Tactile clicks in CBT simulator & calculator'),
                  value: settings.hapticsEnabled,
                  onChanged: (v) => ref.read(appSettingsProvider.notifier).setHapticsEnabled(v),
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'Daily PYQ Target Pace',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const Spacer(),
                          Text(
                            '${settings.targetDailyPace} Qs/day',
                            style: TextStyle(fontWeight: FontWeight.w800, color: cs.primary),
                          ),
                        ],
                      ),
                      Slider(
                        min: 2,
                        max: 40,
                        divisions: 19,
                        value: settings.targetDailyPace.toDouble(),
                        onChanged: (v) =>
                            ref.read(appSettingsProvider.notifier).setTargetDailyPace(v.round()),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const SectionHeader(title: 'Offline Storage'),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.folder_outlined, color: AppColors.cyan),
              title: const Text('Cached PDFs'),
              subtitle: Text('${_formatBytes(_cacheBytes)} stored locally for offline reading'),
              trailing: TextButton(
                onPressed: _cacheBytes == 0
                    ? null
                    : () async {
                        await PdfService.clearCache();
                        await _refreshCacheSize();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context)
                              .showSnackBar(const SnackBar(content: Text('Cleared cached PDFs')));
                        }
                      },
                child: const Text('Clear', style: TextStyle(color: AppColors.danger)),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const SectionHeader(title: 'About'),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                const ListTile(
                  leading: Icon(Icons.info_outline),
                  title: Text(AppConstants.appName),
                  subtitle: Text('Version ${AppConstants.appVersion} • Flutter + Riverpod'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.language),
                  title: const Text('Source Website'),
                  subtitle: const Text(AppConstants.websiteBaseUrl),
                  trailing: const Icon(Icons.open_in_new, size: 18),
                  onTap: () => openExternalUrl(context, AppConstants.websiteBaseUrl),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.code),
                  title: const Text('Android App Repository'),
                  subtitle: const Text('vaibhavgeometer/Vaibhav-Geometer-Android-App'),
                  trailing: const Icon(Icons.open_in_new, size: 18),
                  onTap: () => openExternalUrl(context, AppConstants.androidRepoUrl),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.new_releases_outlined, color: AppColors.success),
                  title: const Text('Latest Release'),
                  subtitle: const Text('v${AppConstants.appVersion} • GitHub Releases'),
                  trailing: const Icon(Icons.open_in_new, size: 18),
                  onTap: () => openExternalUrl(context, AppConstants.androidLatestReleaseUrl),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
