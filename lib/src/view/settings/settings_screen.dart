import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaibhav_geometer_app/src/constants.dart';
import 'package:vaibhav_geometer_app/src/model/offline/offline_resource_service.dart';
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
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(offlineDownloadProvider.notifier).refreshStats());
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    final offline = ref.watch(offlineDownloadProvider);
    final offlineNotifier = ref.read(offlineDownloadProvider.notifier);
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
          const SectionHeader(
            title: 'Offline Resources',
            subtitle: 'Download screenshots & PDFs on demand (keeps APK under 100 MB)',
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.offline_pin_outlined, color: AppColors.cyan, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${OfflineResourceService.formatBytes(offline.totalStorageBytes)} saved offline',
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5),
                        ),
                      ),
                      if (offline.isLoadingStats)
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      else
                        IconButton(
                          tooltip: 'Refresh storage stats',
                          icon: const Icon(Icons.refresh, size: 19),
                          onPressed: offline.isDownloading ? null : offlineNotifier.refreshStats,
                        ),
                    ],
                  ),
                  if (offline.isDownloading) ...[
                    const SizedBox(height: 8),
                    LinearProgressIndicator(value: offline.progress > 0 ? offline.progress : null),
                    const SizedBox(height: 6),
                    Text(
                      offline.lastMessage,
                      style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: offlineNotifier.cancelDownload,
                      icon: const Icon(Icons.stop_circle_outlined, size: 18),
                      label: const Text('Cancel Download'),
                    ),
                  ] else ...[
                    if (offline.lastMessage.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        offline.lastMessage,
                        style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                      ),
                    ],
                    const SizedBox(height: 10),
                    FilledButton.icon(
                      onPressed: offlineNotifier.downloadAll,
                      icon: const Icon(Icons.download_for_offline_outlined, size: 19),
                      label: const Text('Download All Resources Offline'),
                    ),
                  ],
                  const Divider(height: 22),
                  for (final cat in OfflineCategory.values) ...[
                    _OfflineCategoryRow(
                      category: cat,
                      stats: offline.stats[cat] ?? const OfflineCategoryStats(),
                      isBusy: offline.isDownloading,
                      isActive: offline.activeCategory == cat,
                      onDownload: () => offlineNotifier.downloadCategory(cat),
                    ),
                    if (cat != OfflineCategory.values.last) const Divider(height: 1),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextButton.icon(
                          onPressed: (offline.isDownloading || offline.totalStorageBytes == 0)
                              ? null
                              : () async {
                                  await offlineNotifier.clearAll();
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Cleared all offline downloads'),
                                      ),
                                    );
                                  }
                                },
                          icon: const Icon(
                            Icons.delete_outline,
                            size: 18,
                            color: AppColors.danger,
                          ),
                          label: const Text(
                            'Clear All Offline Data',
                            style: TextStyle(color: AppColors.danger),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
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

class _OfflineCategoryRow extends StatelessWidget {
  const _OfflineCategoryRow({
    required this.category,
    required this.stats,
    required this.isBusy,
    required this.isActive,
    required this.onDownload,
  });

  final OfflineCategory category;
  final OfflineCategoryStats stats;
  final bool isBusy;
  final bool isActive;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final subtitle = stats.total > 0
        ? '${stats.downloaded}/${stats.total} • ${OfflineResourceService.formatBytes(stats.bytes)}'
        : category.description;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        stats.isComplete
            ? Icons.check_circle
            : (category == OfflineCategory.jamScreenshots ||
                    category == OfflineCategory.unpgScreenshots)
                ? Icons.collections_outlined
                : Icons.picture_as_pdf_outlined,
        color: stats.isComplete ? AppColors.success : AppColors.cyan,
        size: 20,
      ),
      title: Text(category.label, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
      subtitle: Text(
        subtitle,
        style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
      ),
      trailing: isActive
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : IconButton(
              tooltip: stats.isComplete ? 'Already downloaded' : 'Download ${category.label}',
              icon: Icon(
                stats.isComplete ? Icons.offline_pin : Icons.download_outlined,
                size: 20,
                color: stats.isComplete ? AppColors.success : null,
              ),
              onPressed: isBusy ? null : onDownload,
            ),
    );
  }
}
