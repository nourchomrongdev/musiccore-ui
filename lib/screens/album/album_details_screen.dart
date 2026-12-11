import 'package:frontend/app.dart';

class AlbumDetailsScreen extends StatefulWidget {
  const AlbumDetailsScreen({super.key});

  @override
  State<AlbumDetailsScreen> createState() => _AlbumDetailsScreenState();
}

class _AlbumDetailsScreenState extends State<AlbumDetailsScreen> {
  int? _albumId;
  bool _initialized = false;
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, dynamic>> _tracks = [];
  bool _isLoadingTracks = false;
  bool _hasMoreTracks = true;
  int _offset = 0;
  final int _limit = 10;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Map && args['id'] != null) {
        _albumId = int.tryParse(args['id'].toString());
      } else if (args is int) {
        _albumId = args;
      }
      
      if (_albumId != null) {
        _refresh();
      }
      _initialized = true;
    }
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
        if (!_isLoadingTracks && _hasMoreTracks) {
          _loadMoreTracks();
        }
      }
    });
  }

  void _refresh() {
    if (_albumId != null) {
      _tracks.clear();
      _offset = 0;
      _hasMoreTracks = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final auth = context.read<AuthController>();
        if (auth.token != null) {
          // Parallelize fetching album details and initial tracks for faster response
          Future.wait([
            context.read<UploadController>().fetchAlbumDetails(_albumId!, auth.token!),
            _loadMoreTracks(),
          ]);
        }
      });
    }
  }

  Future<void> _loadMoreTracks() async {
    if (_isLoadingTracks || !_hasMoreTracks || _albumId == null) return;
    setState(() => _isLoadingTracks = true);

    final auth = context.read<AuthController>();
    final newTracks = await context.read<UploadController>().fetchAlbumTracks(
          _albumId!,
          limit: _limit,
          offset: _offset,
          token: auth.token,
        );

    if (mounted) {
      setState(() {
        _tracks.addAll(newTracks);
        _offset += _limit;
        _hasMoreTracks = newTracks.length == _limit;
        _isLoadingTracks = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthController>();

    if (auth.isGuest) {
      return Scaffold(
        appBar: AppBar(
          title: const Text("Album Details"),
        ),
        body: const LoginRequiredWidget(
          message: "Login to view album details and tracks",
        ),
      );
    }

    final controller = context.watch<UploadController>();
    final album = controller.currentAlbum;
    
    final isOwner = album != null && auth.userId != null &&
                    (album['user_id']?.toString() == auth.userId?.toString() || 
                     album['user']?['id']?.toString() == auth.userId?.toString());

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text("Album Details"),
        backgroundColor: Colors.transparent,
        foregroundColor: theme.colorScheme.onSurface,
        elevation: 0,
        actions: [
          if (isOwner) ...[
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () async {
                final res = await Navigator.pushNamed(
                  context,
                  AppRoutes.albumForm,
                  arguments: {'album': album},
                );
                if (res == true) _refresh();
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text("Delete Album"),
                    content: Text("Are you sure you want to delete '${album['title']}'? This will NOT delete the tracks themselves."),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: TextButton.styleFrom(foregroundColor: Colors.red),
                        child: const Text("Delete"),
                      ),
                    ],
                  ),
                );
                if (confirmed == true) {
                  if (auth.token != null) {
                    final success = await context.read<UploadController>().deleteAlbum(album['id'], auth.token!);
                    if (success) {
                      if (!mounted) return;
                      Navigator.pop(context, true);
                    }
                  }
                }
              },
            ),
          ],
        ],
      ),
      body: controller.loadingCurrentAlbum && _tracks.isEmpty
          ? const AlbumDetailSkeleton()
          : album == null
              ? const Center(child: Text("Album not found"))
              : RefreshIndicator(
                  onRefresh: () async => _refresh(),
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Album Header
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: AppNetworkImage(
                                  url: album['cover_url']?.toString(),
                                  fit: BoxFit.cover,
                                  placeholderIcon: Icons.album,
                                  placeholderIconSize: 60,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SlidingText(
                                    text: album['title'] ?? 'Untitled',
                                    style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 4),
                                  SlidingText(
                                    text: getArtistDisplay(album['artist_name'], album['user'] ?? album['username']),
                                    style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.primary.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      album['genre_name'] ?? 'Unknown Genre',
                                      style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold, fontSize: 12),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                        
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Tracks",
                              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            if (isOwner)
                              ElevatedButton.icon(
                                onPressed: () async {
                                  await CreateMenuSheet.pickSong(
                                    context,
                                    albumId: album['id'],
                                    onUploadSuccess: _refresh,
                                  );
                                },
                                icon: const Icon(Icons.add, size: 18),
                                label: const Text("Add Track"),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: theme.colorScheme.primary,
                                  foregroundColor: theme.colorScheme.onPrimary,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        
                        _buildTrackList(),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildTrackList() {
    if (_tracks.isEmpty && !_isLoadingTracks) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Column(
            children: [
              Icon(Icons.music_note_outlined, size: 48, color: Theme.of(context).colorScheme.outline),
              const SizedBox(height: 12),
              const Text("No tracks in this album yet."),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _tracks.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final track = _tracks[index];
            return _buildTrackItem(track, index);
          },
        ),
        if (_isLoadingTracks)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: MediaItemSkeleton(),
          ),
      ],
    );
  }

  Widget _buildTrackItem(Map<String, dynamic> track, int index) {
    final theme = Theme.of(context);
    final playbackController = context.read<PlaybackController>();
    final artistDisplay = getArtistDisplay(track['artist_name'], track['user'] ?? track['username']);

    return ListTile(
      onTap: () {
        playbackController.setPlaylistAndPlay(_tracks, startIndex: index);
        Navigator.pushNamed(
          context,
          AppRoutes.player,
          arguments: track,
        );
      },
      contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: theme.colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(8),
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
      title: SlidingText(
        text: track['title'] ?? 'Untitled',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: SlidingText(
        text: artistDisplay,
        style: TextStyle(fontSize: 12, color: theme.colorScheme.onSurfaceVariant),
      ),
      trailing: const Icon(Icons.play_circle_outline, size: 24),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}
