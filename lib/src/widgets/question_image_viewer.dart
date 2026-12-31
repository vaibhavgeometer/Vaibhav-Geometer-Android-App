import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaibhav_geometer_app/src/model/offline/offline_resource_service.dart';
import 'package:vaibhav_geometer_app/src/utils/url_helper.dart';

/// Displays an official JAM/UNPG question screenshot with permanent offline
/// storage lookup (falling back to network + cache), subtle white backdrop for
/// dark-mode readability of black-on-white exam scans, and tap-to-zoom.
class QuestionImageCard extends StatelessWidget {
  const QuestionImageCard({
    super.key,
    required this.imageUrl,
    required this.title,
    this.fallbackText = '',
    this.maxHeight = 320,
  });

  final String imageUrl;
  final String title;
  final String fallbackText;
  final double maxHeight;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    if (imageUrl.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          fallbackText.isNotEmpty ? fallbackText : 'No question image available.',
          style: const TextStyle(fontSize: 15, height: 1.45),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GestureDetector(
          onTap: () => showQuestionImageFullscreen(context, imageUrl: imageUrl, title: title),
          child: Container(
            constraints: BoxConstraints(maxHeight: maxHeight, minHeight: 88),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: cs.outline),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              alignment: Alignment.center,
              children: [
                InteractiveViewer(
                  minScale: 1,
                  maxScale: 4,
                  child: _OfflineAwareQuestionImage(
                    imageUrl: imageUrl,
                    fallbackText: fallbackText,
                    fit: BoxFit.contain,
                  ),
                ),
                Positioned(
                  right: 8,
                  bottom: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.zoom_in, size: 14, color: Colors.white),
                        SizedBox(width: 4),
                        Text(
                          'Tap to zoom',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _OfflineAwareQuestionImage extends StatefulWidget {
  const _OfflineAwareQuestionImage({
    required this.imageUrl,
    required this.fit,
    this.fallbackText = '',
    this.fullscreen = false,
  });

  final String imageUrl;
  final BoxFit fit;
  final String fallbackText;
  final bool fullscreen;

  @override
  State<_OfflineAwareQuestionImage> createState() => _OfflineAwareQuestionImageState();
}

class _OfflineAwareQuestionImageState extends State<_OfflineAwareQuestionImage> {
  File? _localFile;
  bool _checked = false;

  @override
  void initState() {
    super.initState();
    _resolveLocal();
  }

  @override
  void didUpdateWidget(covariant _OfflineAwareQuestionImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageUrl != widget.imageUrl) {
      _localFile = null;
      _checked = false;
      _resolveLocal();
    }
  }

  Future<void> _resolveLocal() async {
    final sync = OfflineResourceService.getLocalImageFileSync(widget.imageUrl);
    if (sync != null) {
      if (mounted) {
        setState(() {
          _localFile = sync;
          _checked = true;
        });
      }
      return;
    }
    final f = await OfflineResourceService.getLocalImageFile(widget.imageUrl);
    if (mounted) {
      setState(() {
        _localFile = f;
        _checked = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_localFile != null) {
      return Image.file(
        _localFile!,
        width: widget.fullscreen ? null : double.infinity,
        fit: widget.fit,
        errorBuilder: (context, _, _) => _buildNetworkImage(),
      );
    }
    if (!_checked) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: CircularProgressIndicator(strokeWidth: 2.5),
      );
    }
    return _buildNetworkImage();
  }

  Widget _buildNetworkImage() {
    return CachedNetworkImage(
      imageUrl: widget.imageUrl,
      width: widget.fullscreen ? null : double.infinity,
      fit: widget.fit,
      placeholder: (context, _) => const Padding(
        padding: EdgeInsets.all(28),
        child: CircularProgressIndicator(strokeWidth: 2.5),
      ),
      errorWidget: (context, _, _) => widget.fullscreen
          ? const Text('Could not load image.', style: TextStyle(color: Colors.black54))
          : Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.broken_image_outlined,
                    size: 32,
                    color: Colors.black45,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.fallbackText.isNotEmpty
                        ? widget.fallbackText
                        : 'Screenshot unavailable offline. Download in Settings → Offline Resources.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.black87, fontSize: 13),
                  ),
                ],
              ),
            ),
    );
  }
}

void showQuestionImageFullscreen(
  BuildContext context, {
  required String imageUrl,
  required String title,
}) {
  showDialog<void>(
    context: context,
    useSafeArea: false,
    builder: (ctx) => Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black87,
        foregroundColor: Colors.white,
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 15, color: Colors.white),
        ),
        actions: [
          IconButton(
            tooltip: 'Open in browser',
            onPressed: () => openExternalUrl(ctx, imageUrl),
            icon: const Icon(Icons.open_in_new),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Container(
          color: Colors.white,
          child: InteractiveViewer(
            minScale: 0.8,
            maxScale: 6.0,
            child: Center(
              child: _OfflineAwareQuestionImage(
                imageUrl: imageUrl,
                fit: BoxFit.contain,
                fullscreen: true,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
