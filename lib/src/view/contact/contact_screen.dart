import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaibhav_geometer_app/src/constants.dart';
import 'package:vaibhav_geometer_app/src/styles/app_colors.dart';
import 'package:vaibhav_geometer_app/src/utils/url_helper.dart';
import 'package:vaibhav_geometer_app/src/widgets/common_widgets.dart';

class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Contact & Links')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 40,
                    backgroundImage: AssetImage('assets/images/vaibhav.jpg'),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    AppConstants.authorName,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '@${AppConstants.authorHandle} • B.Sc. Mathematics',
                    style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      FilledButton.icon(
                        onPressed: () =>
                            openExternalUrl(context, 'mailto:${AppConstants.authorEmail}'),
                        icon: const Icon(Icons.email_outlined, size: 17),
                        label: const Text('Send Email'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () {
                          Clipboard.setData(const ClipboardData(text: AppConstants.authorEmail));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Copied ${AppConstants.authorEmail}')),
                          );
                        },
                        icon: const Icon(Icons.copy, size: 16),
                        label: const Text('Copy Email'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const SectionHeader(title: 'Online Profiles'),
          const SizedBox(height: 8),
          _LinkCard(
            icon: Icons.public,
            color: AppColors.cyan,
            title: 'Official Website',
            subtitle: AppConstants.websiteBaseUrl,
            onTap: () => openExternalUrl(context, AppConstants.websiteBaseUrl),
          ),
          const SizedBox(height: 8),
          _LinkCard(
            icon: Icons.code,
            color: AppColors.indigo,
            title: 'GitHub Profile',
            subtitle: AppConstants.githubProfileUrl,
            onTap: () => openExternalUrl(context, AppConstants.githubProfileUrl),
          ),
          const SizedBox(height: 8),
          _LinkCard(
            icon: Icons.link,
            color: AppColors.success,
            title: 'Linktree',
            subtitle: AppConstants.linktreeUrl,
            onTap: () => openExternalUrl(context, AppConstants.linktreeUrl),
          ),
          const SizedBox(height: 8),
          _LinkCard(
            icon: Icons.sports_esports_outlined,
            color: AppColors.purple,
            title: 'Vaibhav Games',
            subtitle: AppConstants.gamesUrl,
            onTap: () => openExternalUrl(context, AppConstants.gamesUrl),
          ),
          const SizedBox(height: 18),
          const SectionHeader(title: 'Open-Source Repositories'),
          const SizedBox(height: 8),
          for (final repo in AppConstants.featuredRepos) ...[
            Card(
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.indigo.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.folder_special_outlined,
                    color: AppColors.indigo,
                    size: 20,
                  ),
                ),
                title: Text(
                  repo['name']!,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                ),
                subtitle: Text(
                  '${repo['description']}\n${repo['language']}',
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                ),
                isThreeLine: true,
                trailing: const Icon(Icons.open_in_new, size: 18),
                onTap: () => openExternalUrl(context, repo['url']!),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _LinkCard extends StatelessWidget {
  const _LinkCard({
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
    return Card(
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 11.5)),
        trailing: const Icon(Icons.open_in_new, size: 18),
        onTap: onTap,
      ),
    );
  }
}
