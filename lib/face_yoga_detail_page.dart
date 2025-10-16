import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class FaceYogaDetailPage extends StatefulWidget {
  final Map<String, dynamic> exercise;
  const FaceYogaDetailPage({super.key, required this.exercise});

  @override
  State<FaceYogaDetailPage> createState() => _FaceYogaDetailPageState();
}

class _FaceYogaDetailPageState extends State<FaceYogaDetailPage> {
  YoutubePlayerController? _ytController; // no longer used for inline playback

  @override
  void initState() {
    super.initState();
    // We avoid inline YouTube playback to prevent owner restrictions (Error 150).
    // Users can open videos externally via a button.
  }

  @override
  void dispose() {
    _ytController?.dispose();
    super.dispose();
  }

  Future<void> _openExternally(String url) async {
    // Normalize YouTube shorts links to standard watch URLs for better compatibility
    String normalized = _normalizeYoutubeUrl(url);
    final uri = Uri.parse(normalized);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open video'), backgroundColor: Colors.red),
        );
      }
    }
  }

  String _normalizeYoutubeUrl(String url) {
    try {
      final u = Uri.parse(url);
      // Convert shorts to watch?v=ID
      if (u.host.contains('youtube.com') && u.pathSegments.isNotEmpty && u.pathSegments.first == 'shorts') {
        final id = u.pathSegments.length > 1 ? u.pathSegments[1] : null;
        if (id != null && id.isNotEmpty) {
          return 'https://www.youtube.com/watch?v=$id';
        }
      }
      return url;
    } catch (_) {
      return url;
    }
  }

  @override
  Widget build(BuildContext context) {
    final exercise = widget.exercise;
    final steps = (exercise['steps'] as List).cast<String>();
    final lottieUrl = exercise['lottieUrl'] as String?;
    final videoUrl = exercise['videoUrl'] as String?;

    return Scaffold(
      appBar: AppBar(
        title: Text(exercise['name'] ?? 'Exercise'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Prefer video if available; otherwise show animation
          if ((videoUrl == null || videoUrl.isEmpty) && lottieUrl != null && lottieUrl.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                color: Colors.grey.shade100,
                height: 220,
                child: _buildLottie(lottieUrl),
              ),
            ),

          // Secondary: open video externally if provided
          if (videoUrl != null && videoUrl.isNotEmpty) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _openExternally(videoUrl),
              icon: const Icon(Icons.ondemand_video),
              label: const Text('Watch full video'),
            ),
          ],

          const SizedBox(height: 16),

          // Meta
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (exercise['targetArea'] != null)
                Chip(label: Text(exercise['targetArea'])),
              if (exercise['duration'] != null)
                Chip(avatar: const Icon(Icons.timer, size: 18), label: Text(exercise['duration'])),
            ],
          ),

          const SizedBox(height: 16),

          Text('Steps', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ...steps.asMap().entries.map(
            (e) => ListTile(
              leading: CircleAvatar(
                radius: 14,
                backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                child: Text('${e.key + 1}', style: const TextStyle(fontSize: 12)),
              ),
              title: Text(e.value),
            ),
          ),

          const SizedBox(height: 16),

          if (exercise['benefits'] != null) ...[
            Text('Benefits', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(exercise['benefits']),
          ],
        ],
      ),
    );
  }

  Widget _buildLottie(String url) {
    // Support local assets via 'asset:' prefix; otherwise load from network
    if (url.startsWith('asset:')) {
      final path = url.substring('asset:'.length);
      return Lottie.asset(
        path,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Animation unavailable',
              style: TextStyle(color: Colors.grey.shade700),
            ),
          ),
        ),
      );
    }
    return Lottie.network(
      url,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stack) => Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            'Animation unavailable',
            style: TextStyle(color: Colors.grey.shade700),
          ),
        ),
      ),
    );
  }
}
