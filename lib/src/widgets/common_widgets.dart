import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaibhav_geometer_app/src/constants.dart';
import 'package:vaibhav_geometer_app/src/model/pdf/pdf_service.dart';
import 'package:vaibhav_geometer_app/src/model/sync/unified_sync_service.dart';
import 'package:vaibhav_geometer_app/src/styles/app_colors.dart';
import 'package:vaibhav_geometer_app/src/styles/styles.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.subtitle, this.trailing});

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Styles.sectionTitle),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(subtitle!, style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant)),
              ],
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.color,
    this.subtitle,
  });

  final String label;
  final String value;
  final IconData? icon;
  final Color? color;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final accent = color ?? cs.primary;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 16, color: accent),
                  const SizedBox(width: 6),
                ],
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: cs.onSurface,
                letterSpacing: -0.4,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 2),
              Text(
                subtitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class DifficultyBadge extends StatelessWidget {
  const DifficultyBadge({super.key, required this.difficultyId, this.onTap, this.compact = false});

  final String? difficultyId;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.difficultyColor(difficultyId);
    final label = compact
        ? AppColors.difficultyShortLabel(difficultyId)
        : AppColors.difficultyLabel(difficultyId);

    final badge = Container(
      padding: EdgeInsets.symmetric(horizontal: compact ? 7 : 9, vertical: compact ? 3 : 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: compact ? 10.5 : 11.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          if (onTap != null) ...[
            const SizedBox(width: 2),
            Icon(Icons.arrow_drop_down, size: 15, color: color),
          ],
        ],
      ),
    );

    if (onTap == null) return badge;
    return InkWell(borderRadius: BorderRadius.circular(8), onTap: onTap, child: badge);
  }
}

Future<void> showDifficultyPicker(
  BuildContext context, {
  required String title,
  required String? current,
  required ValueChanged<String?> onSelected,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(title, style: Styles.sectionTitle),
          ),
          for (final id in [...AppConstants.difficultyIds, null])
            ListTile(
              leading: CircleAvatar(radius: 8, backgroundColor: AppColors.difficultyColor(id)),
              title: Text(AppColors.difficultyLabel(id)),
              trailing: current == id
                  ? const Icon(Icons.check_circle, color: AppColors.success)
                  : null,
              onTap: () {
                onSelected(id);
                Navigator.of(ctx).pop();
              },
            ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}

class SyncStatusPill extends ConsumerWidget {
  const SyncStatusPill({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sync = ref.watch(cloudSyncProvider);
    final Color color;
    final IconData icon;
    final String label;

    if (!sync.isConnected) {
      color = AppColors.muted;
      icon = Icons.cloud_off_outlined;
      label = 'Local Only';
    } else {
      switch (sync.status) {
        case SyncStatus.syncing:
          color = AppColors.cyan;
          icon = Icons.sync;
          label = 'Syncing...';
        case SyncStatus.synced:
          color = AppColors.success;
          icon = Icons.cloud_done_outlined;
          label = sync.syncCode!;
        case SyncStatus.readonly:
          color = AppColors.warning;
          icon = Icons.lock_outline;
          label = '${sync.syncCode} (RO)';
        case SyncStatus.error:
          color = AppColors.danger;
          icon = Icons.cloud_off;
          label = 'Sync Error';
        case SyncStatus.idle:
          color = AppColors.indigo;
          icon = Icons.cloud_outlined;
          label = sync.syncCode!;
      }
    }

    final displayLabel =
        (label.contains(':') || label.contains('/')) ? 'Sync Error' : label;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 132),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withValues(alpha: 0.4)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  displayLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: color),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LiveCountdownWidget extends StatefulWidget {
  const LiveCountdownWidget({
    super.key,
    required this.targetDate,
    required this.title,
    this.subtitle,
    this.accentColor = AppColors.cyan,
    this.compact = false,
  });

  final DateTime targetDate;
  final String title;
  final String? subtitle;
  final Color accentColor;
  final bool compact;

  @override
  State<LiveCountdownWidget> createState() => _LiveCountdownWidgetState();
}

class _LiveCountdownWidgetState extends State<LiveCountdownWidget> {
  Timer? _timer;
  late Duration _remaining;

  @override
  void initState() {
    super.initState();
    _remaining = widget.targetDate.difference(DateTime.now());
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _remaining = widget.targetDate.difference(DateTime.now());
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isPast = _remaining.isNegative;
    final days = _remaining.inDays.abs();
    final hours = _remaining.inHours.abs() % 24;
    final minutes = _remaining.inMinutes.abs() % 60;
    final seconds = _remaining.inSeconds.abs() % 60;

    if (widget.compact) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: widget.accentColor.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: widget.accentColor.withValues(alpha: 0.4)),
        ),
        child: Text(
          isPast ? 'Completed' : '${days}d ${hours}h ${minutes}m ${seconds}s',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            fontFamily: 'monospace',
            color: widget.accentColor,
          ),
        ),
      );
    }

    Widget box(String v, String lbl) => Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: cs.outline),
        ),
        child: Column(
          children: [
            Text(
              v.padLeft(2, '0'),
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                fontFamily: 'monospace',
                color: widget.accentColor,
              ),
            ),
            Text(
              lbl,
              style: TextStyle(
                fontSize: 10.5,
                color: cs.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );

    return Card(
      child: Padding(
        padding: Styles.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.timer_outlined, color: widget.accentColor, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.title,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
                  ),
                ),
                if (isPast)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'Concluded',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.success,
                      ),
                    ),
                  ),
              ],
            ),
            if (widget.subtitle != null) ...[
              const SizedBox(height: 3),
              Text(widget.subtitle!, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
            ],
            const SizedBox(height: 12),
            if (isPast)
              Text(
                'Exam started $days day${days == 1 ? '' : 's'} ago.',
                style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13),
              )
            else
              Row(
                children: [
                  box('$days', 'DAYS'),
                  const SizedBox(width: 8),
                  box('$hours', 'HRS'),
                  const SizedBox(width: 8),
                  box('$minutes', 'MIN'),
                  const SizedBox(width: 8),
                  box('$seconds', 'SEC'),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class PdfActionTile extends StatefulWidget {
  const PdfActionTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.url,
    required this.filename,
    this.leadingIcon = Icons.picture_as_pdf_outlined,
  });

  final String title;
  final String subtitle;
  final String url;
  final String filename;
  final IconData leadingIcon;

  @override
  State<PdfActionTile> createState() => _PdfActionTileState();
}

class _PdfActionTileState extends State<PdfActionTile> {
  bool _downloading = false;
  bool _isCached = false;

  @override
  void initState() {
    super.initState();
    _checkCached();
  }

  Future<void> _checkCached() async {
    final f = await PdfService.getCachedFile(widget.filename);
    if (mounted) setState(() => _isCached = f != null);
  }

  Future<void> _downloadAndOpen() async {
    setState(() => _downloading = true);
    try {
      await PdfService.downloadPdf(url: widget.url, filename: widget.filename);
      if (mounted) {
        setState(() => _isCached = true);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Saved offline: ${widget.title}')));
      }
      await PdfService.openRemoteOrCached(
        context: mounted ? context : null,
        url: widget.url,
        filename: widget.filename,
        title: widget.title,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Download failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  Future<void> _openOrDownload() async {
    if (_isCached) {
      await PdfService.openRemoteOrCached(
        context: context,
        url: widget.url,
        filename: widget.filename,
        title: widget.title,
      );
      return;
    }
    await _downloadAndOpen();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: (_isCached ? AppColors.success : AppColors.danger).withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            _isCached ? Icons.offline_pin_outlined : widget.leadingIcon,
            color: _isCached ? AppColors.success : AppColors.danger,
            size: 20,
          ),
        ),
        title: Text(
          widget.title,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
        ),
        subtitle: Text(
          _isCached ? '${widget.subtitle} • Offline ready' : widget.subtitle,
          style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
        ),
        trailing: _downloading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: _isCached ? 'Open offline PDF' : 'Download & open PDF',
                    icon: Icon(_isCached ? Icons.open_in_new : Icons.download_outlined, size: 20),
                    onPressed: _downloading ? null : _openOrDownload,
                  ),
                ],
              ),
        onTap: _downloading ? null : _openOrDownload,
      ),
    );
  }
}
