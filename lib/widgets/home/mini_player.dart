import 'package:frontend/app.dart';
import 'package:frontend/widgets/common/glass_container.dart';
import 'package:cached_network_image/cached_network_image.dart';

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    final playback = context.watch<PlaybackController>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (!playback.hasTrack) {
      return const SizedBox.shrink();
    }

    final fullCoverUrl = getFullImageUrl(playback.coverUrl);

    double progress = 0.0;
    if (playback.duration.inMilliseconds > 0) {
      progress = (playback.position.inMilliseconds / playback.duration.inMilliseconds).clamp(0.0, 1.0);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: GlassContainer(
        opacity: isDark ? 0.35 : 0.75,
        blur: 20,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: (isDark ? Colors.white : Colors.black).withValues(alpha: isDark ? 0.15 : 0.08),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.1),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.pushNamed(
              context,
              AppRoutes.player,
              arguments: playback.currentTrack,
            );
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    // Album Artwork with Shadow & Rounded Corners
                    Hero(
                      tag: 'mini_player_artwork',
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: fullCoverUrl != null
                              ? CachedNetworkImage(
                                  imageUrl: fullCoverUrl,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => AppSkeletonShimmer(
                                    child: SkeletonBox(
                                      width: 48,
                                      height: 48,
                                      borderRadius: 10,
                                    ),
                                  ),
                                  errorWidget: (context, url, error) => Icon(
                                    Icons.music_note,
                                    color: theme.colorScheme.onPrimaryContainer,
                                  ),
                                )
                              : Icon(
                                  Icons.music_note,
                                  color: theme.colorScheme.onPrimaryContainer,
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Title & Artist Name
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SlidingText(
                            text: playback.title,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          SlidingText(
                            text: playback.artist,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Playback Controls (Play/Pause, Next, Close)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (playback.isBuffering)
                          const SizedBox(
                            width: 36,
                            height: 36,
                            child: Padding(
                              padding: EdgeInsets.all(8.0),
                              child: CircularProgressIndicator(strokeWidth: 2.5),
                            ),
                          )
                        else
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            icon: Icon(
                              playback.isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill,
                              color: theme.colorScheme.primary,
                              size: 32,
                            ),
                            onPressed: playback.togglePlayPause,
                          ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          icon: Icon(
                            Icons.skip_next_rounded,
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
                            size: 26,
                          ),
                          onPressed: playback.playNext,
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          icon: Icon(
                            Icons.close_rounded,
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                            size: 20,
                          ),
                          onPressed: playback.clearTrack,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Bottom Progress Bar
              ClipRRect(
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.transparent,
                  valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
                  minHeight: 2.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
