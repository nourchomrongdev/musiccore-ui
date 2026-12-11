import 'package:frontend/app.dart';

class MyTracksList extends StatefulWidget {
  final int? limit; // max number of tracks to show, null for all
  const MyTracksList({super.key, this.limit = 5});

  @override
  State<MyTracksList> createState() => MyTracksListState();
}

class MyTracksListState extends State<MyTracksList> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refresh();
    });
  }

  Future<void> refresh() => _refresh();

  Future<void> _refresh() async {
    final auth = context.read<AuthController>();
    if (auth.token != null) {
      await context.read<UploadController>().fetchMyTracks(auth.token!);
    }
  }

  void _showTrackInfo(Map<String, dynamic> track) {
    final theme = Theme.of(context);

    String dateStr = 'N/A';
    if (track['created_at'] != null) {
      try {
        dateStr = track['created_at'].toString().split('T')[0];
      } catch (_) {}
    }

    String albumName = 'N/A';
    if (track['album'] != null) {
      if (track['album'] is Map) {
        albumName = track['album']['title'] ?? 'Untitled Album';
      } else if (track['album'].toString().isNotEmpty) {
        albumName = track['album'].toString();
      }
    }

    final auth = context.read<AuthController>();
    final artistDisplay = getArtistDisplay(track['artist_name'], track['user'] ?? track['username'] ?? auth.username);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: EdgeInsets.zero,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 1,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                    child: AppNetworkImage(
                      url: track['cover_url']?.toString(),
                      fit: BoxFit.cover,
                      placeholderIcon: Icons.music_note,
                      placeholderIconSize: 80,
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: CircleAvatar(
                      backgroundColor: Colors.black.withOpacity(0.4),
                      radius: 18,
                      child: const Icon(Icons.close, color: Colors.white, size: 20),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    track['title'] ?? 'Untitled',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 16),
                  _infoRow(Icons.person_outline, "Artist", artistDisplay),
                  _infoRow(Icons.album_outlined, "Album", albumName),
                  _infoRow(Icons.category_outlined, "Genre", track['genre_name'] ?? 'N/A'),
                  _infoRow(Icons.calendar_today_outlined, "Uploaded", dateStr),
                  _infoRow(Icons.info_outline, "Status", track['status'] ?? 'Published'),
                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _showAlbumPicker(track);
                      },
                      icon: const Icon(Icons.library_add_outlined, size: 20),
                      label: Text(albumName == 'N/A' ? "Add to Album" : "Change Album"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: theme.colorScheme.onPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAlbumPicker(Map<String, dynamic> track) {
    final theme = Theme.of(context);
    final controller = context.read<UploadController>();
    final auth = context.read<AuthController>();

    // Ensure albums are fetched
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
                if (uploadController.loadingAlbums)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: MediaItemSkeleton.list(itemCount: 3),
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
                          // Option to remove from album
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
                            child: AppNetworkImage(
                              url: album['cover_url']?.toString(),
                              width: 40,
                              height: 40,
                              fit: BoxFit.cover,
                              placeholderIcon: Icons.album,
                              placeholderIconSize: 20,
                            ),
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
    Navigator.pop(context); // Close bottom sheet
    final auth = context.read<AuthController>();
    final controller = context.read<UploadController>();

    if (auth.token == null) return;

    final success = await controller.updateTrackAlbum(trackId, albumId, auth.token!);
    if (success) {
      if (!mounted) return;
      TopNotification.show(context, "Track updated successfully!");
      _refresh(); // Refresh tracks list
    } else {
      if (!mounted) return;
      TopNotification.show(context, "Failed to update track", success: false);
    }
  }

  Widget _infoRow(IconData icon, String label, String value) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary.withOpacity(0.7)),
          const SizedBox(width: 12),
          Text("$label: ", style: const TextStyle(fontWeight: FontWeight.bold)),
          Expanded(child: Text(value, style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.8)))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = context.watch<UploadController>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "My Tracks",
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            if (widget.limit != null && controller.myTracks.length > widget.limit!)
              TextButton(
                onPressed: () => Navigator.pushNamed(context, AppRoutes.showAll),
                child: const Text("Show All"),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (controller.myTracks.isEmpty &&
            (controller.loadingTracks || !controller.hasLoadedMyTracks))
          const AppSkeletonShimmer(
            child: Column(
              children: [
                SkeletonTrackRow(),
                SkeletonTrackRow(),
                SkeletonTrackRow(),
              ],
            ),
          )
        else if (controller.myTracks.isEmpty && controller.tracksError != null)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
              child: Column(
                children: [
                  Text(
                    controller.tracksError!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  TextButton(
                    onPressed: _refresh,
                    child: Text(context.tr('retry', fallback: 'Retry')),
                  ),
                ],
              ),
            ),
          )
        else if (controller.myTracks.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Text(
                "No tracks yet. Upload your first track!",
                style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
          )
        else
          Column(
            children: [
              if (controller.tracksError != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          controller.tracksError!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                      TextButton(
                        onPressed: _refresh,
                        child: Text(context.tr('retry', fallback: 'Retry')),
                      ),
                    ],
                  ),
                ),
              ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: widget.limit != null ? (controller.myTracks.length > widget.limit! ? widget.limit! : controller.myTracks.length) : controller.myTracks.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final track = controller.myTracks[index];
              final status = track['status'] ?? 'Published';
              final isProcessing = status == 'Processing';

              final auth = context.read<AuthController>();
              final artistDisplay = getArtistDisplay(track['artist_name'], track['user'] ?? track['username'] ?? auth.username);

              return InkWell(
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    AppRoutes.player,
                    arguments: track,
                  );
                },
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: AppNetworkImage(
                            url: track['cover_url']?.toString(),
                            fit: BoxFit.cover,
                            placeholderIcon: Icons.music_note,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SlidingText(
                              text: track['title'] ?? 'Untitled',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SlidingText(
                              text: artistDisplay,
                              style: TextStyle(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontSize: 12,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: isProcessing
                              ? Colors.orange.withOpacity(0.1)
                              : Colors.green.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          status,
                          style: TextStyle(
                            color: isProcessing ? Colors.orange : Colors.green,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      PopupMenuButton<String>(
                        icon: const Icon(Icons.more_vert),
                        onSelected: (val) async {
                          if (val == 'info') {
                            _showTrackInfo(track);
                          } else if (val == 'edit') {
                            final res = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => UploadFormScreen(audioFile: null),
                                settings: RouteSettings(arguments: {'track': track}),
                              ),
                            );
                            if (res == true) {
                              _refresh();
                            }
                          } else if (val == 'delete') {
                            final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text("Delete Track"),
                                content: Text("Delete '${track['title']}'?"),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
                                  TextButton(onPressed: () => Navigator.pop(context, true), style: TextButton.styleFrom(foregroundColor: Colors.red), child: const Text("Delete")),
                                ],
                              ),
                            );
                            if (confirmed == true) {
                              final auth = context.read<AuthController>();
                              if (auth.token != null) {
                                final success = await context.read<UploadController>().deleteTrack(track['id'], auth.token!);
                                if (success) {
                                  if (!mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text("Deleted '${track['title']}'"), duration: const Duration(seconds: 2)),
                                  );
                                } else {
                                  if (!mounted) return;
                                  TopNotification.show(context, "Something went wrong", success: false);
                                }
                              }
                            }
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(value: 'info', child: Row(children: [Icon(Icons.info_outline, size: 18), SizedBox(width: 8), Text('View Info')])),
                          const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit, size: 18), SizedBox(width: 8), Text('Edit')])),
                          const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, size: 18, color: Colors.red), SizedBox(width: 8), Text('Delete', style: TextStyle(color: Colors.red))])),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
              ],
          ),
      ],
    );
  }
}

