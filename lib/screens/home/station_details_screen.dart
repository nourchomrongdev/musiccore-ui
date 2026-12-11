import 'package:frontend/app.dart';
import 'package:frontend/services/home_service.dart';

class StationDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> station;
  const StationDetailsScreen({super.key, required this.station});

  @override
  State<StationDetailsScreen> createState() => _StationDetailsScreenState();
}

class _StationDetailsScreenState extends State<StationDetailsScreen> {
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
    _homeService = HomeService(dio: ApiClient.createDio());
    _loadMore();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
        if (!_isLoading && _hasMore) {
          _loadMore();
        }
      }
    });
  }

  Future<void> _loadMore() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    try {
      final List<dynamic> newData;
      if (widget.station['id'] == -1) {
        newData = await _homeService.getRadioTracks(
          limit: _limit,
          offset: _offset,
        );
      } else {
        newData = await _homeService.getGenreTracks(
          widget.station['id'],
          limit: _limit,
          offset: _offset,
        );
      }

      if (!mounted) return;
      setState(() {
        _tracks.addAll(newData.cast<Map<String, dynamic>>());
        _offset += _limit;
        _hasMore = newData.length == _limit;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error loading tracks: $e")),
      );
    }
  }

  @override
  void dispose() {
    _homeService.cancelRequests();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authController = Provider.of<AuthController>(context);

    if (authController.isGuest) {
      return Scaffold(
        appBar: AppBar(
          title: Text("${widget.station['name']} Station"),
        ),
        body: const LoginRequiredWidget(
          message: "Login to listen to this station's tracks",
        ),
      );
    }

    final playbackController = context.read<PlaybackController>();

    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.station['name']} Station"),
        backgroundColor: Colors.transparent,
        foregroundColor: theme.colorScheme.onSurface,
        elevation: 0,
      ),
      body: _tracks.isEmpty && _isLoading
          ? const AppSkeletonShimmer(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: [
                    SkeletonTrackRow(),
                    SkeletonTrackRow(),
                    SkeletonTrackRow(),
                    SkeletonTrackRow(),
                    SkeletonTrackRow(),
                    SkeletonTrackRow(),
                  ],
                ),
              ),
            )
          : _tracks.isEmpty
              ? Center(child: Text("No tracks found in this station", style: theme.textTheme.bodyLarge))
              : ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: _tracks.length + (_hasMore ? 1 : 0),
                  itemBuilder: (context, index) {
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
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: getFullImageUrl(track['cover_url']) != null
                            ? Image.network(
                                getFullImageUrl(track['cover_url'])!,
                                width: 48,
                                height: 48,
                                fit: BoxFit.cover,
                                errorBuilder: (c, e, s) => const Icon(Icons.music_note),
                              )
                            : Container(
                                width: 48,
                                height: 48,
                                color: theme.colorScheme.primaryContainer,
                                child: const Icon(Icons.music_note),
                              ),
                      ),
                      title: SlidingText(text: track['title'] ?? 'Untitled', style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: SlidingText(text: getArtistDisplay(track['artist_name'], track['user'] ?? track['username'])),
                      trailing: const Icon(Icons.play_circle_outline),
                    );
                  },
                ),
    );
  }

}
