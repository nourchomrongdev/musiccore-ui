import 'package:frontend/app.dart';
import 'package:dio/dio.dart';
import 'package:frontend/services/home_service.dart';

class ArtistDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> artist;
  const ArtistDetailsScreen({super.key, required this.artist});

  @override
  State<ArtistDetailsScreen> createState() => _ArtistDetailsScreenState();
}

class _ArtistDetailsScreenState extends State<ArtistDetailsScreen> {
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, dynamic>> _tracks = [];
  bool _isLoading = false;
  bool _hasMore = true;
  int _offset = 0;
  final int _limit = 10;
  late HomeService _homeService;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
        if (!_isLoading && _hasMore) {
          _loadMore();
        }
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _initializeHomeService();
  }

  void _initializeHomeService() {
    final auth = Provider.of<AuthController>(context, listen: false);
    _homeService = HomeService(
      dio: ApiClient.createDio(token: auth.token),
    );
    _loadMore();
  }

  Future<void> _loadMore() async {
    if (_isLoading || !_hasMore) return;
    setState(() => _isLoading = true);

    try {
      final userId = widget.artist['id'] ?? widget.artist['user_id'];
      Logger.info("Fetching tracks for artist ID: $userId");
      
      final List<dynamic> newData = await _homeService.getArtistTracks(
        userId,
        limit: _limit,
        offset: _offset,
      );

      Logger.info("Received ${newData.length} tracks for artist $userId");

      if (mounted) {
        setState(() {
          _tracks.addAll(newData.cast<Map<String, dynamic>>());
          _offset += _limit;
          _hasMore = newData.length == _limit;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error loading tracks: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final playbackController = context.read<PlaybackController>();
    final authController = Provider.of<AuthController>(context);

    if (authController.isGuest) {
      return Scaffold(
        appBar: AppBar(
          title: Text(widget.artist['name'] ?? widget.artist['username'] ?? 'Artist'),
        ),
        body: const LoginRequiredWidget(
          message: "Login to view artist details and tracks",
        ),
      );
    }

    final artistName = widget.artist['name'] ?? widget.artist['username'] ?? 'Unknown Artist';
    final artistImageUrl = getFullImageUrl(
      widget.artist['profile_image_url'] ?? widget.artist['image_url'] ?? widget.artist['cover_url'],
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(artistName),
        backgroundColor: Colors.transparent,
        foregroundColor: theme.colorScheme.onSurface,
        elevation: 0,
      ),
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  AppAvatar(
                    username: artistName,
                    imageUrl: artistImageUrl,
                    radius: 60,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    artistName,
                    style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Artist",
                    style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          if (_tracks.isEmpty && _isLoading)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => const AppSkeletonShimmer(
                    child: SkeletonTrackRow(),
                  ),
                  childCount: 6,
                ),
              ),
            )
          else if (_tracks.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Text("No tracks found for this artist", style: theme.textTheme.bodyLarge),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    if (index == _tracks.length) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: MediaItemSkeleton(),
                      );
                    }

                    final track = _tracks[index];
                    return ListTile(
                      onTap: () {
                        playbackController.setPlaylistAndPlay(_tracks, startIndex: index);
                        Navigator.pushNamed(
                          context,
                          AppRoutes.player,
                          arguments: track,
                        );
                      },
                      contentPadding: EdgeInsets.zero,
                      leading: AppNetworkImage(
                        url: track['cover_url'],
                        width: 48,
                        height: 48,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      title: SlidingText(text: track['title'] ?? 'Untitled', style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: SlidingText(text: getArtistDisplay(track['artist_name'], track['user'] ?? track['username'])),
                      trailing: const Icon(Icons.play_circle_outline),
                    );
                  },
                  childCount: _tracks.length + (_hasMore ? 1 : 0),
                ),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
      bottomSheet: const MiniPlayer(),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}
