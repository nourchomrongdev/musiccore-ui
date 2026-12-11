import 'package:frontend/app.dart';

class RecentScreen extends StatelessWidget {
  const RecentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Provider.of<AuthController>(context);

    if (authController.isGuest) {
      return Scaffold(
        appBar: AppBar(
          title: const Text("Recently Played"),
        ),
        body: const LoginRequiredWidget(
          message: "Login to see your recently played music",
        ),
      );
    }

    final playbackController = context.watch<PlaybackController>();
    final theme = Theme.of(context);
    final recentTracks = playbackController.recentTracks;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Recently Played"),
      ),
      body: recentTracks.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 64, color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5)),
                  const SizedBox(height: 16),
                  Text(
                    "No recently played tracks",
                    style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: recentTracks.length,
              itemBuilder: (context, index) {
                final track = recentTracks[index];
                return ListTile(
                  onTap: () {
                    playbackController.setPlaylistAndPlay(recentTracks, startIndex: index);
                    Navigator.pushNamed(context, AppRoutes.player, arguments: track);
                  },
                  contentPadding: const EdgeInsets.symmetric(vertical: 4),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: AppNetworkImage(
                      url: track['cover_url']?.toString(),
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                      placeholderIcon: Icons.music_note,
                    ),
                  ),
                  title: Text(track['title'] ?? 'Untitled', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(getArtistDisplay(track['artist_name'], track['user'] ?? track['username'])),
                  trailing: const Icon(Icons.play_circle_outline),
                );
              },
            ),
      bottomSheet: const MiniPlayer(),
    );
  }
}
