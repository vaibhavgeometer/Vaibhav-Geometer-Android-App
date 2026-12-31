import 'package:material_ui/material_ui.dart';
import 'package:vaibhav_geometer_app/src/constants.dart';
import 'package:vaibhav_geometer_app/src/styles/app_colors.dart';
import 'package:vaibhav_geometer_app/src/utils/url_helper.dart';
import 'package:vaibhav_geometer_app/src/view/contact/contact_screen.dart';
import 'package:vaibhav_geometer_app/src/view/gallery/art_gallery_screen.dart';
import 'package:vaibhav_geometer_app/src/view/settings/settings_screen.dart';
import 'package:vaibhav_geometer_app/src/view/sync/sync_screen.dart';
import 'package:vaibhav_geometer_app/src/view/tools/calculator_screen.dart';
import 'package:vaibhav_geometer_app/src/widgets/common_widgets.dart';

class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tools & More'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () =>
                Navigator.of(context)
                    .push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen())),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          const SectionHeader(title: 'Utilities & Sync'),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                _ToolTile(
                  icon: Icons.calculate_outlined,
                  color: AppColors.cyan,
                  title: 'Scientific Calculator',
                  subtitle: 'Full GATE/JAM CBT calculator (Trig, Hyperbolic, Log, Memory)',
                  onTap: () =>
                      Navigator.of(context)
                          .push(MaterialPageRoute<void>(builder: (_) => const CalculatorScreen())),
                ),
                const Divider(height: 1),
                _ToolTile(
                  icon: Icons.cloud_sync_outlined,
                  color: AppColors.success,
                  title: 'Unified Cloud Sync (v3.0)',
                  subtitle: 'Sync JAM & UNPG progress across web and mobile with QR',
                  onTap: () =>
                      Navigator.of(context)
                          .push(MaterialPageRoute<void>(builder: (_) => const SyncScreen())),
                ),
                const Divider(height: 1),
                _ToolTile(
                  icon: Icons.palette_outlined,
                  color: AppColors.purple,
                  title: 'Digital Art Gallery',
                  subtitle: '4 original artworks with pinch-to-zoom lightbox',
                  onTap: () =>
                      Navigator.of(context)
                          .push(MaterialPageRoute<void>(builder: (_) => const ArtGalleryScreen())),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const SectionHeader(
            title: 'CUET-PG Mathematics Archive',
            subtitle: 'Official NTA SCQP19 Question Papers (2024–2026)',
          ),
          const SizedBox(height: 8),
          for (final p in AppConstants.cuetPapers) ...[
            PdfActionTile(
              title: p['title']!,
              subtitle: '${p['description']} • ${p['size']}',
              url: p['url']!,
              filename: 'CUET_PG_${p['year']}_MA.pdf',
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 14),
          LiveCountdownWidget(
            targetDate: AppConstants.jam2027ExamDate,
            title: 'IIT JAM 2027 Countdown',
            subtitle: 'Sunday, 14 Feb 2027 • 09:30 AM IST',
          ),
          const SizedBox(height: 18),
          const SectionHeader(title: 'Connect & Settings'),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                _ToolTile(
                  icon: Icons.person_outline,
                  color: AppColors.indigo,
                  title: 'Contact & Open-Source Repos',
                  subtitle: 'Email, Linktree, GitHub profile & featured projects',
                  onTap: () =>
                      Navigator.of(context)
                          .push(MaterialPageRoute<void>(builder: (_) => const ContactScreen())),
                ),
                const Divider(height: 1),
                _ToolTile(
                  icon: Icons.sports_esports_outlined,
                  color: AppColors.warning,
                  title: 'Vaibhav Games',
                  subtitle: AppConstants.gamesUrl,
                  onTap: () => openExternalUrl(context, AppConstants.gamesUrl),
                ),
                const Divider(height: 1),
                _ToolTile(
                  icon: Icons.settings_outlined,
                  color: cs.onSurfaceVariant,
                  title: 'App Settings',
                  subtitle: 'Dark / AMOLED / Light themes, haptics, daily target & cache',
                  onTap: () =>
                      Navigator.of(context)
                          .push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen())),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ToolTile extends StatelessWidget {
  const _ToolTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
      subtitle: Text(subtitle, style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant)),
      trailing: const Icon(Icons.chevron_right, size: 20),
      onTap: onTap,
    );
  }
}
