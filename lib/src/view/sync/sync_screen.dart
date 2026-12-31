import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:vaibhav_geometer_app/src/constants.dart';
import 'package:vaibhav_geometer_app/src/model/jam/jam_providers.dart';
import 'package:vaibhav_geometer_app/src/model/sync/unified_sync_service.dart';
import 'package:vaibhav_geometer_app/src/model/unpg/unpg_providers.dart';
import 'package:vaibhav_geometer_app/src/styles/app_colors.dart';
import 'package:vaibhav_geometer_app/src/widgets/common_widgets.dart';

class SyncScreen extends ConsumerStatefulWidget {
  const SyncScreen({super.key});

  @override
  ConsumerState<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends ConsumerState<SyncScreen> {
  final _linkController = TextEditingController();
  final _apiController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _apiController.text = ref.read(cloudSyncProvider).apiUrl;
  }

  @override
  void dispose() {
    _linkController.dispose();
    _apiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final sync = ref.watch(cloudSyncProvider);
    final jam = ref.watch(jamTrackerProvider);
    final unpg = ref.watch(unpgTrackerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Unified Cloud Sync')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.cloud_sync_outlined, color: AppColors.cyan, size: 22),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Cross-Device Progress Sync (v3.0)',
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Syncs directly with vaibhavgeometer.github.io using the exact same '
                    'VP-XXXX-XXXX pass code & SHA-256 protected write token. '
                    'Includes IIT JAM tracker/scores and UNPG Sem V tracker/difficulty/scores.',
                    style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant, height: 1.4),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      Chip(label: Text('JAM: ${jam.solvedCount} solved')),
                      Chip(label: Text('UNPG: ${unpg.solvedCount} solved')),
                      Chip(label: Text('Scores: ${jam.scores.length + unpg.scores.length}')),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (sync.statusMessage.isNotEmpty) ...[
            const SizedBox(height: 10),
            Card(
              color:
                  (sync.status == SyncStatus.error
                          ? AppColors.danger
                          : sync.status == SyncStatus.readonly
                          ? AppColors.warning
                          : AppColors.success)
                      .withValues(alpha: 0.12),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(
                      sync.status == SyncStatus.syncing
                          ? Icons.sync
                          : sync.status == SyncStatus.error
                          ? Icons.error_outline
                          : sync.status == SyncStatus.readonly
                          ? Icons.lock_outline
                          : Icons.check_circle_outline,
                      size: 18,
                      color: sync.status == SyncStatus.error
                          ? AppColors.danger
                          : sync.status == SyncStatus.readonly
                          ? AppColors.warning
                          : AppColors.success,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(sync.statusMessage, style: const TextStyle(fontSize: 12.5)),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),

          if (sync.isConnected) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      sync.syncCode!,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.4,
                        color: AppColors.cyan,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      sync.isReadOnly
                          ? 'Read-Only Mode (write token missing)'
                          : 'Write-Protected Pass Active',
                      style: TextStyle(
                        fontSize: 12,
                        color: sync.isReadOnly ? AppColors.warning : AppColors.success,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: QrImageView(
                        data: sync.shareableUrl,
                        size: 180,
                        backgroundColor: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Scan or share this link to open on another device with full sync access.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: sync.status == SyncStatus.syncing
                                ? null
                                : () => ref.read(cloudSyncProvider.notifier).syncNow(),
                            icon: const Icon(Icons.sync, size: 18),
                            label: const Text('Sync Now'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: sync.shareablePass));
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Copied pass code & token')),
                              );
                            },
                            icon: const Icon(Icons.copy, size: 17),
                            label: const Text('Copy Pass'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => SharePlus.instance.share(
                              ShareParams(
                                text: 'Sync my Vaibhav Geometer progress:\n${sync.shareableUrl}',
                                subject: 'Vaibhav Geometer Cloud Sync Pass',
                              ),
                            ),
                            icon: const Icon(Icons.share_outlined, size: 17),
                            label: const Text('Share URL'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger),
                            onPressed: () => ref.read(cloudSyncProvider.notifier).disconnect(),
                            icon: const Icon(Icons.link_off, size: 17),
                            label: const Text('Disconnect'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ] else ...[
            FilledButton.icon(
              onPressed: () => ref.read(cloudSyncProvider.notifier).createNewSyncPass(),
              icon: const Icon(Icons.add_circle_outline),
              label: const Text('Create New VP-XXXX-XXXX Sync Pass'),
            ),
          ],

          const SizedBox(height: 20),
          const SectionHeader(
            title: 'Link Existing Pass or URL',
            subtitle: 'Paste a VP-XXXX-XXXX code, CODE.TOKEN, or ?sync=... URL from the website',
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _linkController,
            decoration: const InputDecoration(
              hintText: 'VP-XXXX-XXXX or full sync URL...',
              prefixIcon: Icon(Icons.vpn_key_outlined),
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () =>
                ref.read(cloudSyncProvider.notifier).linkExistingPass(_linkController.text),
            icon: const Icon(Icons.link),
            label: const Text('Link & Merge Progress'),
          ),

          const SizedBox(height: 20),
          const SectionHeader(title: 'Sync Settings'),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Auto-Sync on App Activity'),
                  subtitle: const Text('Keep cloud progress updated automatically'),
                  value: sync.autoSyncEnabled,
                  onChanged: (v) => ref.read(cloudSyncProvider.notifier).setAutoSyncEnabled(v),
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Cloudflare Worker Endpoint',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _apiController,
                        style: const TextStyle(fontFamily: 'monospace', fontSize: 11.5),
                        decoration: InputDecoration(
                          hintText: AppConstants.defaultSyncApiUrl,
                          suffixIcon: IconButton(
                            tooltip: 'Save endpoint',
                            icon: const Icon(Icons.save_outlined),
                            onPressed: () {
                              ref.read(cloudSyncProvider.notifier).setApiUrl(_apiController.text);
                              ScaffoldMessenger.of(
                                context,
                              ).showSnackBar(const SnackBar(content: Text('Sync API URL updated')));
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
