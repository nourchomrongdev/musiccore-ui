import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:frontend/app.dart';
import 'package:frontend/widgets/common/glass_container.dart';
import 'package:frontend/widgets/common/responsive_layout.dart';
import 'package:frontend/utils/music_color_helper.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:share_plus/share_plus.dart';

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> with SingleTickerProviderStateMixin {
  bool _initialized = false;
  late AnimationController _glowController;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Map<String, dynamic>) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final playback = context.read<PlaybackController>();
          playback.playTrack(args);
        });
      }
      _initialized = true;
    }
  }

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final playback = context.watch<PlaybackController>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final track = playback.currentTrack;

    if (track == null) {
      return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.keyboard_arrow_down_rounded, color: theme.colorScheme.onSurface, size: 32),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.music_off, size: 56),
              SizedBox(height: 12),
              Text('No track is selected.'),
            ],
          ),
        ),
      );
    }

    final palette = MusicColorHelper.getPalette(track, isDark: isDark);
    final primaryColor = palette.first;
    final secondaryColor = palette.last;

    final durationSeconds = playback.duration.inSeconds.toDouble();
    final positionSeconds = playback.position.inSeconds.toDouble().clamp(0.0, durationSeconds > 0 ? durationSeconds : 0.0);
    final sliderValue = durationSeconds > 0 ? positionSeconds : 0.0;

    final normalizedCoverUrl = getFullImageUrl(playback.coverUrl);
    final trackTitle = playback.title;
    final artistDisplay = playback.artist;
    final isFav = playback.isFavorite(track['id']);

    final auth = context.watch<AuthController>();
    final isOwner = auth.userId != null &&
        (track['user_id']?.toString() == auth.userId?.toString() ||
            track['user']?['id']?.toString() == auth.userId?.toString());

    final isDesktop = ResponsiveLayout.isDesktop(context);

    return Scaffold(
      body: GestureDetector(
        onVerticalDragEnd: (details) {
          if (details.primaryVelocity != null && details.primaryVelocity! > 300) {
            Navigator.pop(context);
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 800),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                primaryColor.withValues(alpha: isDark ? 0.8 : 0.3),
                secondaryColor.withValues(alpha: isDark ? 0.9 : 0.15),
                isDark ? const Color(0xFF0D0D14) : theme.scaffoldBackgroundColor,
              ],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                // Top Header Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: Icon(Icons.keyboard_arrow_down_rounded,
                            color: theme.colorScheme.onSurface, size: 34),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "PLAYING FROM PLAYLIST",
                              style: TextStyle(
                                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 2),
                            SlidingText(
                              text: track['album'] ?? "Studio Uploads",
                              style: TextStyle(
                                color: theme.colorScheme.onSurface,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      PopupMenuButton<String>(
                        icon: Icon(Icons.more_vert_rounded, color: theme.colorScheme.onSurface),
                        onSelected: (value) {
                          if (value == 'clear') {
                            playback.clearTrack();
                            Navigator.pop(context);
                          } else if (value == 'album' && isOwner) {
                            _showAlbumPicker(context, track);
                          } else if (value == 'artist') {
                            _navigateToArtist(context, track);
                          }
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: 'artist',
                            child: Row(
                              children: [
                                const Icon(Icons.person_outline, size: 20),
                                const SizedBox(width: 10),
                                Text('Go to Artist'),
                              ],
                            ),
                          ),
                          if (isOwner)
                            PopupMenuItem(
                              value: 'album',
                              child: Row(
                                children: [
                                  const Icon(Icons.library_add_outlined, size: 20),
                                  const SizedBox(width: 10),
                                  Text('Change Album'),
                                ],
                              ),
                            ),
                          PopupMenuItem(
                            value: 'clear',
                            child: Row(
                              children: [
                                const Icon(Icons.stop_circle_outlined, color: Colors.red, size: 20),
                                const SizedBox(width: 10),
                                Text('Clear Player', style: const TextStyle(color: Colors.red)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Main Body: Responsive Desktop vs Mobile
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: isDesktop ? 900 : 500),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: isDesktop
                            ? Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  // Left: Artwork
                                  Expanded(
                                    flex: 5,
                                    child: _buildArtwork(context, playback, normalizedCoverUrl, primaryColor),
                                  ),
                                  const SizedBox(width: 40),
                                  // Right: Details & Controls
                                  Expanded(
                                    flex: 6,
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        _buildTitleAndArtist(context, playback, track, trackTitle, artistDisplay, isFav, isOwner),
                                        const SizedBox(height: 24),
                                        _buildProgressBar(context, playback, durationSeconds, sliderValue, theme),
                                        const SizedBox(height: 24),
                                        _buildPlaybackControls(context, playback, theme),
                                        const SizedBox(height: 24),
                                        _buildBottomActionRow(context, playback, track, theme),
                                      ],
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                children: [
                                  const SizedBox(height: 16),
                                  _buildArtwork(context, playback, normalizedCoverUrl, primaryColor),
                                  const SizedBox(height: 36),
                                  _buildTitleAndArtist(context, playback, track, trackTitle, artistDisplay, isFav, isOwner),
                                  const SizedBox(height: 24),
                                  _buildProgressBar(context, playback, durationSeconds, sliderValue, theme),
                                  const SizedBox(height: 24),
                                  _buildPlaybackControls(context, playback, theme),
                                  const SizedBox(height: 24),
                                  _buildBottomActionRow(context, playback, track, theme),
                                  const SizedBox(height: 24),
                                ],
                              ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildArtwork(
    BuildContext context,
    PlaybackController playback,
    String? coverUrl,
    Color glowColor,
  ) {
    return AspectRatio(
      aspectRatio: 1.0,
      child: AnimatedBuilder(
        animation: _glowController,
        builder: (context, child) {
          final glowRadius = playback.isPlaying ? 24.0 + (_glowController.value * 12.0) : 16.0;
          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: glowColor.withValues(alpha: playback.isPlaying ? 0.45 : 0.25),
                  blurRadius: glowRadius,
                  spreadRadius: 2,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: child,
          );
        },
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            alignment: Alignment.center,
            fit: StackFit.expand,
            children: [
              coverUrl != null
                  ? CachedNetworkImage(
                      imageUrl: coverUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => AppSkeletonShimmer(
                        child: SizedBox.expand(
                          child: SkeletonBox(borderRadius: 24),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        child: Icon(Icons.music_note,
                            size: 100, color: Theme.of(context).colorScheme.onPrimaryContainer),
                      ),
                    )
                  : Container(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      child: Icon(Icons.music_note,
                          size: 100, color: Theme.of(context).colorScheme.onPrimaryContainer),
                    ),
              if (playback.isBuffering)
                GlassContainer(
                  blur: 10,
                  opacity: 0.4,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(color: Colors.white),
                        const SizedBox(height: 12),
                        const Text(
                          "Buffering...",
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTitleAndArtist(
    BuildContext context,
    PlaybackController playback,
    Map<String, dynamic> track,
    String title,
    String artist,
    bool isFav,
    bool isOwner,
  ) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SlidingText(
                text: title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
              const SizedBox(height: 4),
              GestureDetector(
                onTap: () => _navigateToArtist(context, track),
                child: SlidingText(
                  text: artist,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
              ),
            ],
          ),
        ),
        IconButton(
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Icon(
              isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              key: ValueKey<bool>(isFav),
              color: isFav ? Colors.redAccent : theme.colorScheme.onSurface.withValues(alpha: 0.7),
              size: 28,
            ),
          ),
          onPressed: () => playback.toggleFavorite(track),
        ),
        if (isOwner)
          IconButton(
            icon: Icon(Icons.add_circle_outline_rounded,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7), size: 26),
            onPressed: () => _showAlbumPicker(context, track),
          ),
      ],
    );
  }

  Widget _buildProgressBar(
    BuildContext context,
    PlaybackController playback,
    double durationSeconds,
    double sliderValue,
    ThemeData theme,
  ) {
    return Column(
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 4,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
            activeTrackColor: theme.colorScheme.primary,
            inactiveTrackColor: theme.colorScheme.onSurface.withValues(alpha: 0.15),
            thumbColor: theme.colorScheme.primary,
          ),
          child: Slider(
            value: sliderValue,
            min: 0,
            max: durationSeconds > 0 ? durationSeconds : 1,
            onChanged: durationSeconds > 0
                ? (v) => playback.seek(Duration(seconds: v.toInt()))
                : null,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatDuration(playback.position),
                style: TextStyle(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                _formatDuration(playback.duration),
                style: TextStyle(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPlaybackControls(
    BuildContext context,
    PlaybackController playback,
    ThemeData theme,
  ) {
    final activeColor = theme.colorScheme.primary;
    final inactiveColor = theme.colorScheme.onSurface.withValues(alpha: 0.6);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // Shuffle Button
        IconButton(
          icon: Icon(
            Icons.shuffle_rounded,
            color: playback.isShuffleEnabled ? activeColor : inactiveColor,
            size: 24,
          ),
          onPressed: playback.toggleShuffle,
        ),

        // Previous Track
        IconButton(
          icon: Icon(Icons.skip_previous_rounded,
              color: theme.colorScheme.onSurface, size: 42),
          onPressed: playback.playPrevious,
        ),

        // Play / Pause Circle Button
        Container(
          height: 72,
          width: 72,
          decoration: BoxDecoration(
            color: activeColor,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: activeColor.withValues(alpha: 0.4),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: playback.isBuffering
              ? const Center(
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                )
              : IconButton(
                  icon: Icon(
                    playback.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 44,
                  ),
                  onPressed: playback.togglePlayPause,
                ),
        ),

        // Next Track
        IconButton(
          icon: Icon(Icons.skip_next_rounded,
              color: theme.colorScheme.onSurface, size: 42),
          onPressed: playback.playNext,
        ),

        // Repeat Mode Button
        IconButton(
          icon: Icon(
            playback.repeatMode == PlaybackRepeatMode.one
                ? Icons.repeat_one_rounded
                : Icons.repeat_rounded,
            color: playback.repeatMode != PlaybackRepeatMode.off ? activeColor : inactiveColor,
            size: 24,
          ),
          onPressed: playback.toggleRepeatMode,
        ),
      ],
    );
  }

  Widget _buildBottomActionRow(
    BuildContext context,
    PlaybackController playback,
    Map<String, dynamic> track,
    ThemeData theme,
  ) {
    final remainingTimer = playback.sleepTimerRemainingFormatted;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Sleep Timer Button with Countdown Badge
        TextButton.icon(
          onPressed: () => _showSleepTimerDialog(context, playback),
          icon: Icon(
            remainingTimer != null ? Icons.timer_rounded : Icons.timer_outlined,
            color: remainingTimer != null
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurface.withValues(alpha: 0.6),
            size: 20,
          ),
          label: Text(
            remainingTimer ?? "Sleep",
            style: TextStyle(
              color: remainingTimer != null
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurface.withValues(alpha: 0.6),
              fontSize: 12,
              fontWeight: remainingTimer != null ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),

        Row(
          children: [
            // Share Button
            IconButton(
              icon: Icon(Icons.share_outlined,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6), size: 22),
              onPressed: () => _shareTrack(context, track, playback),
            ),

            // Queue Button
            IconButton(
              icon: Icon(Icons.queue_music_rounded,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6), size: 24),
              onPressed: () => _showQueueSheet(context, playback),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _shareTrack(
    BuildContext context,
    Map<String, dynamic> track,
    PlaybackController playback,
  ) async {
    final trackId = track['id']?.toString();
    if (trackId == null || trackId.isEmpty) {
      Logger.error('Cannot share a track without an ID.');
      TopNotification.show(context, 'Unable to share this track.');
      return;
    }

    final appLink = Uri(scheme: 'musicapp', host: 'track', path: '/$trackId');
    final webBaseUrl = kIsWeb ? Uri.base.origin : ApiConfig.shareBaseUrl;
    final webLink = webBaseUrl.isEmpty
        ? null
        : Uri.parse(webBaseUrl).resolve('/track/$trackId');
    final shareText = [
      "Check out '${playback.title}' by ${playback.artist} on Music App!",
      'Open in the app: $appLink',
      if (webLink != null) 'Listen on the web: $webLink',
    ].join('\n');

    try {
      await SharePlus.instance.share(ShareParams(text: shareText));
    } on MissingPluginException catch (error) {
      Logger.info('Share sheet is unavailable; copying the track link: $error');
      try {
        await Clipboard.setData(ClipboardData(text: shareText));
        if (context.mounted) {
          TopNotification.show(context, 'Share link copied to clipboard.');
        }
      } catch (copyError) {
        Logger.error('Unable to copy the track link: $copyError');
        if (context.mounted) {
          TopNotification.show(context, 'Unable to share this track.');
        }
      }
    } catch (error) {
      Logger.error('Error sharing track: $error');
      if (context.mounted) {
        TopNotification.show(context, 'Unable to share this track.');
      }
    }
  }

  void _navigateToArtist(BuildContext context, Map<String, dynamic> track) {
    final artistData = track['user'];
    if (artistData is Map) {
      Navigator.pushNamed(context, AppRoutes.artistDetails, arguments: Map<String, dynamic>.from(artistData));
    } else {
      final artistName = track['artist_name'] ?? track['username'] ?? 'Unknown Artist';
      Navigator.pushNamed(context, AppRoutes.artistDetails, arguments: {
        'id': track['user_id'],
        'username': artistName,
        'name': artistName,
      });
    }
  }

  void _showSleepTimerDialog(BuildContext context, PlaybackController playback) {
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Sleep Timer", style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                ListTile(
                  leading: const Icon(Icons.timer_off_outlined),
                  title: const Text("Turn Off"),
                  onTap: () {
                    playback.setSleepTimer(null);
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.timer),
                  title: const Text("15 minutes"),
                  onTap: () {
                    playback.setSleepTimer(const Duration(minutes: 15));
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.timer),
                  title: const Text("30 minutes"),
                  onTap: () {
                    playback.setSleepTimer(const Duration(minutes: 30));
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.timer),
                  title: const Text("45 minutes"),
                  onTap: () {
                    playback.setSleepTimer(const Duration(minutes: 45));
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.timer),
                  title: const Text("1 hour"),
                  onTap: () {
                    playback.setSleepTimer(const Duration(hours: 1));
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showQueueSheet(BuildContext context, PlaybackController playback) {
    final theme = Theme.of(context);
    final playlist = playback.playlist;

    showModalBottomSheet(
      context: context,
      backgroundColor: theme.colorScheme.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.85,
          expand: false,
          builder: (context, scrollController) {
            return Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Playing Queue", style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                      Text("${playlist.length} Tracks", style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: playlist.isEmpty
                      ? const Center(child: Text("Queue is empty"))
                      : ListView.builder(
                          controller: scrollController,
                          itemCount: playlist.length,
                          itemBuilder: (context, index) {
                            final track = playlist[index];
                            final isPlayingThis = index == playback.currentTrackIndex;
                            return ListTile(
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: AppNetworkImage(
                                  url: track['cover_url']?.toString(),
                                  width: 42,
                                  height: 42,
                                ),
                              ),
                              title: Text(
                                track['title'] ?? 'Unknown',
                                style: TextStyle(
                                  fontWeight: isPlayingThis ? FontWeight.bold : FontWeight.normal,
                                  color: isPlayingThis ? theme.colorScheme.primary : theme.colorScheme.onSurface,
                                ),
                              ),
                              subtitle: Text(
                                getArtistDisplay(track['artist_name'], track['user'] ?? track['username']),
                                style: const TextStyle(fontSize: 12),
                              ),
                              trailing: isPlayingThis
                                  ? Icon(Icons.volume_up_rounded, color: theme.colorScheme.primary)
                                  : null,
                              onTap: () {
                                playback.playTrack(track);
                                Navigator.pop(context);
                              },
                            );
                          },
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showAlbumPicker(BuildContext context, Map<String, dynamic> track) {
    final theme = Theme.of(context);
    final controller = context.read<UploadController>();
    final auth = context.read<AuthController>();

    if (auth.token != null) {
      controller.fetchMyAlbums(auth.token!);
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Consumer<UploadController>(
        builder: (context, uploadController, _) {
          return Container(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    "Select Album",
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 16),
                if (uploadController.albumsError != null &&
                    uploadController.myAlbums.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            uploadController.albumsError!,
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            final token = context.read<AuthController>().token;
                            if (token != null) {
                              uploadController.fetchMyAlbums(token);
                            }
                          },
                          child: Text(context.tr('retry', fallback: 'Retry')),
                        ),
                      ],
                    ),
                  ),
                if (uploadController.loadingAlbums)
                  const Center(child: CircularProgressIndicator())
                else if (uploadController.albumsError != null &&
                    uploadController.myAlbums.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Text(
                            uploadController.albumsError!,
                            textAlign: TextAlign.center,
                          ),
                          TextButton(
                            onPressed: () {
                              final token = context.read<AuthController>().token;
                              if (token != null) {
                                uploadController.fetchMyAlbums(token);
                              }
                            },
                            child: Text(context.tr('retry', fallback: 'Retry')),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (uploadController.myAlbums.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(40),
                      child: Text("No albums found. Create one first!"),
                    ),
                  )
                else
                  Flexible(
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: uploadController.myAlbums.length + 1,
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          return ListTile(
                            leading: const CircleAvatar(child: Icon(Icons.close)),
                            title: const Text("None (Single Track)"),
                            onTap: () => _updateAlbum(track['id'], null),
                          );
                        }
                        final album = uploadController.myAlbums[index - 1];
                        final isCurrent = track['album_id']?.toString() == album['id'].toString();

                        return ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: getFullImageUrl(album['cover_url']) != null
                                ? Image.network(
                                    getFullImageUrl(album['cover_url'])!,
                                    width: 40,
                                    height: 40,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) => Container(
                                      width: 40,
                                      height: 40,
                                      color: theme.colorScheme.primaryContainer,
                                      child: const Icon(Icons.album, size: 20),
                                    ),
                                  )
                                : Container(
                                    width: 40,
                                    height: 40,
                                    color: theme.colorScheme.primaryContainer,
                                    child: const Icon(Icons.album, size: 20)),
                          ),
                          title: Text(album['title'] ?? 'Untitled'),
                          trailing: isCurrent ? Icon(Icons.check_circle, color: theme.colorScheme.primary) : null,
                          onTap: isCurrent ? null : () => _updateAlbum(track['id'], album['id']),
                        );
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _updateAlbum(dynamic trackId, dynamic albumId) async {
    Navigator.pop(context);
    final auth = context.read<AuthController>();
    final controller = context.read<UploadController>();

    if (auth.token == null) return;

    final success = await controller.updateTrackAlbum(trackId, albumId, auth.token!);
    if (success) {
      if (!mounted) return;
      TopNotification.show(context, "Track updated successfully!");
      controller.fetchMyTracks(auth.token!);
    } else {
      if (!mounted) return;
      TopNotification.show(context, "Failed to update track", success: false);
    }
  }
}
