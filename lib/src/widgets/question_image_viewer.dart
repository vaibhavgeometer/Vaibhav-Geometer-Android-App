import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaibhav_geometer_app/src/utils/url_helper.dart';

/// Displays an official JAM/UNPG question screenshot with offline caching,
/// subtle white backdrop for dark-mode readability of black-on-white exam scans,
/// and tap-to-fullscreen pinch-to-zoom.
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
            constraints: BoxConstraints(maxHeight: maxHeight, minHeight: 110),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: cs.outline),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                Center(
                  child: InteractiveViewer(
                    minScale: 1,
                    maxScale: 4,
                    child: CachedNetworkImage(
                      imageUrl: imageUrl,
                      fit: BoxFit.contain,
                      placeholder: (context, _) => const Padding(
                        padding: EdgeInsets.all(32),
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      ),
                      errorWidget: (context, _, _) => Padding(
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
                              fallbackText.isNotEmpty
                                  ? fallbackText
                                  : 'Screenshot unavailable offline. Connect to load.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.black87, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ),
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
        title: Text(title, style: const TextStyle(fontSize: 15, color: Colors.white)),
        actions: [
          IconButton(
            tooltip: 'Open in browser',
            onPressed: () => openExternalUrl(ctx, imageUrl),
            icon: const Icon(Icons.open_in_new),
          ),
        ],
      ),
      body: Container(
        color: Colors.white,
        child: InteractiveViewer(
          minScale: 0.8,
          maxScale: 6.0,
          child: Center(
            child: CachedNetworkImage(
              imageUrl: imageUrl,
              fit: BoxFit.contain,
              placeholder: (context, _) => const CircularProgressIndicator(),
              errorWidget: (context, _, _) =>
                  const Text('Could not load image.', style: TextStyle(color: Colors.black54)),
            ),
          ),
        ),
      ),
    ),
  );
}
