import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaibhav_geometer_app/src/constants.dart';
import 'package:vaibhav_geometer_app/src/model/jam/jam_providers.dart';
import 'package:vaibhav_geometer_app/src/model/unpg/unpg_providers.dart';
import 'package:vaibhav_geometer_app/src/styles/app_colors.dart';
import 'package:vaibhav_geometer_app/src/utils/url_helper.dart';
import 'package:vaibhav_geometer_app/src/view/contact/contact_screen.dart';
import 'package:vaibhav_geometer_app/src/view/gallery/art_gallery_screen.dart';
import 'package:vaibhav_geometer_app/src/view/settings/settings_screen.dart';
import 'package:vaibhav_geometer_app/src/view/sync/sync_screen.dart';
import 'package:vaibhav_geometer_app/src/view/tools/calculator_screen.dart';
import 'package:vaibhav_geometer_app/src/view/unpg/unpg_portal_screen.dart';
import 'package:vaibhav_geometer_app/src/widgets/common_widgets.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, required this.onSwitchTab});

  final ValueChanged<int> onSwitchTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final jamTracker = ref.watch(jamTrackerProvider);
    final unpgTracker = ref.watch(unpgTrackerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset('assets/images/icon-512.png', width: 28, height: 28),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                AppConstants.appName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: SyncStatusPill(
              onTap: () =>
                  Navigator.of(context)
                      .push(MaterialPageRoute<void>(builder: (_) => const SyncScreen())),
            ),
          ),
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
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
        children: [
          // Portfolio Hero Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0E2A47), Color(0xFF1E1B4B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.cyan.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(2.5),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: [AppColors.cyan, AppColors.indigo]),
                  ),
                  child: const CircleAvatar(
                    radius: 34,
                    backgroundImage: AssetImage('assets/images/vaibhav.jpg'),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        AppConstants.authorName,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        AppConstants.appTagline,
                        style: TextStyle(
                          color: AppColors.cyan,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _HeroChip(
                            icon: Icons.calculate_outlined,
                            label: 'Calculator',
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(builder: (_) => const CalculatorScreen()),
                            ),
                          ),
                          _HeroChip(
                            icon: Icons.mail_outline,
                            label: 'Contact',
                            onTap: () => Navigator.of(
                              context,
                            ).push(MaterialPageRoute<void>(builder: (_) => const ContactScreen())),
                          ),
                          _HeroChip(
                            icon: Icons.sports_esports_outlined,
                            label: 'Games',
                            onTap: () => openExternalUrl(context, AppConstants.gamesUrl),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Live IIT JAM 2027 Countdown
          LiveCountdownWidget(
            targetDate: AppConstants.jam2027ExamDate,
            title: 'IIT JAM 2027 Mathematics (MA)',
            subtitle: 'Sunday, 14 Feb 2027 • 09:30 AM – 12:30 PM IST',
          ),
          const SizedBox(height: 14),

          // Live Progress Grid (inspired by lichess-org/mobile quick dashboard cards)
          Row(
            children: [
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => onSwitchTab(1),
                  child: StatTile(
                    label: 'IIT JAM PYQs',
                    value: '${jamTracker.solvedCount}/885',
                    subtitle:
                        'Streak: ${jamTracker.currentStreakDays}d • Today: ${jamTracker.solvedTodayCount}',
                    icon: Icons.functions,
                    color: AppColors.cyan,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const UnpgPortalScreen(initialTab: 1)),
                  ),
                  child: StatTile(
                    label: 'Sem V Archive',
                    value: '${unpgTracker.solvedCount}/750',
                    subtitle: 'Today: ${unpgTracker.solvedTodayCount} • 15 Papers',
                    icon: Icons.inventory_2_outlined,
                    color: AppColors.indigo,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Academic Portals Quick Hub
          const SectionHeader(
            title: 'Academic Ecosystem',
            subtitle: 'Full offline datasets with CBT simulators & analytics',
          ),
          const SizedBox(height: 10),
          _PortalBannerCard(
            icon: Icons.functions,
            color: AppColors.cyan,
            title: 'IIT JAM Mathematics (MA)',
            subtitle: '22 Year Papers • 58 Mocks • 885 PYQs • 22-Yr Analytics • 59 PDFs',
            onTap: () => onSwitchTab(1),
          ),
          const SizedBox(height: 8),
          _PortalBannerCard(
            icon: Icons.school_outlined,
            color: AppColors.success,
            title: 'UNPG Sem VI (Active Portal)',
            subtitle: 'MAT 304F–306F & PHY 304F–306F • 20 Credits • Official Syllabi',
            onTap: () => onSwitchTab(2),
          ),
          const SizedBox(height: 8),
          _PortalBannerCard(
            icon: Icons.inventory_2_outlined,
            color: AppColors.warning,
            title: 'Archive: UNPG Sem V Exams & CBT',
            subtitle: '15 Official Papers • 750 MCQs • 16 Video Solutions • Completed Dec 2026',
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => const UnpgPortalScreen(initialTab: 1))),
          ),
          const SizedBox(height: 8),
          _PortalBannerCard(
            icon: Icons.leaderboard_outlined,
            color: AppColors.indigo,
            title: 'UNPG Semesters I–IV Cohort Results',
            subtitle: '70 Students • CGPA Rankings • 42 Course Toppers • Grade Charts',
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => const UnpgPortalScreen(initialTab: 3))),
          ),
          const SizedBox(height: 8),
          _PortalBannerCard(
            icon: Icons.picture_as_pdf_outlined,
            color: AppColors.warning,
            title: 'CUET-PG Mathematics Archive',
            subtitle: 'Official NTA 2024, 2025 & 2026 Question Papers (PDF)',
            onTap: () => onSwitchTab(4),
          ),
          const SizedBox(height: 18),

          // Digital Art Gallery Preview Strip
          SectionHeader(
            title: 'Digital Art Gallery',
            trailing: TextButton(onPressed: () => onSwitchTab(3), child: const Text('View All')),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 130,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: AppConstants.artworks.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (_, idx) {
                final art = AppConstants.artworks[idx];
                return GestureDetector(
                  onTap: () => showArtLightbox(context, initialIndex: idx),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(art['asset']!, fit: BoxFit.cover),
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                              color: Colors.black.withValues(alpha: 0.62),
                              child: Text(
                                art['title']!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 18),

          // Featured Open-Source Repositories
          const SectionHeader(
            title: 'Open-Source Projects',
            subtitle: 'github.com/vaibhavgeometer',
          ),
          const SizedBox(height: 8),
          for (final repo in AppConstants.featuredRepos) ...[
            Card(
              child: ListTile(
                leading: const Icon(Icons.code, color: AppColors.cyan),
                title: Text(
                  repo['name']!,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                ),
                subtitle: Text(
                  repo['description']!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                ),
                trailing: const Icon(Icons.open_in_new, size: 17),
                onTap: () => openExternalUrl(context, repo['url']!),
              ),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: () => openExternalUrl(context, AppConstants.githubProfileUrl),
                icon: const Icon(Icons.open_in_new, size: 16),
                label: const Text('GitHub Profile'),
              ),
              OutlinedButton.icon(
                onPressed: () => openExternalUrl(context, AppConstants.androidLatestReleaseUrl),
                icon: const Icon(Icons.new_releases_outlined, size: 16),
                label: const Text('Latest Release (v${AppConstants.appVersion})'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroChip extends StatelessWidget {
  const _HeroChip({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: Colors.white),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PortalBannerCard extends StatelessWidget {
  const _PortalBannerCard({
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
    return Card(
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        subtitle: Text(subtitle, style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
