import 'package:frontend/app.dart';
import 'package:dio/dio.dart';
import 'package:frontend/services/home_service.dart';

enum DiscoveryType { tracks, albums, recentlyPlayed, newReleases, newAlbums }

class DiscoveryScreen extends StatefulWidget {
  final DiscoveryType type;
  final String title;

  const DiscoveryScreen({
    super.key,
    required this.type,
    required this.title,
  });

  @override
  State<DiscoveryScreen> createState() => _DiscoveryScreenState();
}

class _DiscoveryScreenState extends State<DiscoveryScreen> {
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, dynamic>> _items = [];
  bool _isLoading = false;
  bool _hasMore = true;
  int _offset = 0;
  final int _limit = 10;
  late HomeService _homeService;

  @override
  void initState() {
    super.initState();
    _initializeHomeService();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
        if (!_isLoading && _hasMore) {
          _loadMore();
        }
      }
    });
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

    if (widget.type == DiscoveryType.recentlyPlayed) {
      setState(() => _isLoading = true);
      final playback = context.read<PlaybackController>();
      if (mounted) {
        setState(() {
          _items.addAll(playback.recentTracks);
          _hasMore = false;
          _isLoading = false;
        });
      }
      return;
    }

    setState(() => _isLoading = true);

    try {
      final dynamic responseData;
      final Map<String, dynamic> params = {'limit': _limit, 'offset': _offset};
      
      if (widget.type == DiscoveryType.tracks) {
        final response = await _homeService.dio.get(
          '${ApiConfig.baseUrl}/tracks/public',
          queryParameters: params,
          options: Options(headers: {'ngrok-skip-browser-warning': 'true'}),
        );
        responseData = response.data;
      } else if (widget.type == DiscoveryType.newReleases) {
        final response = await _homeService.dio.get(
          '${ApiConfig.baseUrl}/tracks/new-releases',
          queryParameters: {'limit': _limit},
          options: Options(headers: {'ngrok-skip-browser-warning': 'true'}),
        );
        responseData = response.data;
      } else if (widget.type == DiscoveryType.newAlbums) {
        final response = await _homeService.dio.get(
          '${ApiConfig.baseUrl}/albums/new-releases',
          queryParameters: {'limit': _limit},
          options: Options(headers: {'ngrok-skip-browser-warning': 'true'}),
        );
        responseData = response.data;
      } else {
        final response = await _homeService.dio.get(
          '${ApiConfig.baseUrl}/albums',
          queryParameters: params,
          options: Options(headers: {'ngrok-skip-browser-warning': 'true'}),
        );
        responseData = response.data;
      }

      Logger.info("Discovery data for ${widget.type}: $responseData");

      List<dynamic> newData = [];
      if (responseData is List) {
        newData = responseData;
      } else if (responseData is Map) {
        if (responseData['data'] is List) {
          newData = responseData['data'];
        } else if (responseData['tracks'] is List) {
          newData = responseData['tracks'];
        } else if (responseData['albums'] is List) {
          newData = responseData['albums'];
        }
      }

      if (mounted) {
        setState(() {
          if (newData.isNotEmpty) {
            _items.addAll(newData.cast<Map<String, dynamic>>());
            _offset += _limit;
            _hasMore = newData.length >= _limit;
          } else {
            _hasMore = false;
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      Logger.error("Discovery error: $e");
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error loading content: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authController = Provider.of<AuthController>(context);

    if (authController.isGuest) {
      return Scaffold(
        appBar: AppBar(
          title: Text(widget.title),
        ),
        body: const LoginRequiredWidget(
          message: "Login to explore more content",
        ),
      );
    }

    final playback = context.read<PlaybackController>();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Colors.transparent,
        foregroundColor: theme.colorScheme.onSurface,
        elevation: 0,
      ),
      body: _items.isEmpty && _isLoading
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
          : _items.isEmpty
              ? Center(child: Text("No items found", style: theme.textTheme.bodyLarge))
              : ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: _items.length + (_hasMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == _items.length) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: MediaItemSkeleton(),
                      );
                    }

                    final item = _items[index];
                    if (widget.type == DiscoveryType.tracks ||
                        widget.type == DiscoveryType.recentlyPlayed ||
                        widget.type == DiscoveryType.newReleases) {
                      return _buildTrackItem(item, index, playback);
                    } else {
                      return _buildAlbumItem(item);
                    }
                  },
                ),
    );
  }

  Widget _buildTrackItem(Map<String, dynamic> track, int index, PlaybackController playback) {
    final theme = Theme.of(context);
    return ListTile(
      onTap: () {
        playback.setPlaylistAndPlay(_items, startIndex: index);
        Navigator.pushNamed(
          context,
          AppRoutes.player,
          arguments: track,
        );
      },
      contentPadding: EdgeInsets.zero,
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: AppNetworkImage(
          url: track['cover_url']?.toString(),
          width: 48,
          height: 48,
          fit: BoxFit.cover,
          placeholderIcon: Icons.music_note,
        ),
      ),
      title: SlidingText(text: track['title'] ?? 'Untitled', style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: GestureDetector(
        onTap: () {
          final artistData = track['user'];
          if (artistData is Map) {
            Navigator.pushNamed(
              context,
              AppRoutes.artistDetails,
              arguments: Map<String, dynamic>.from(artistData),
            );
          } else {
            // If user object is missing, try to use user_id from track
            final userId = track['user_id'];
            final artistName = track['artist_name'] ?? track['username'] ?? 'Unknown Artist';
            
            Navigator.pushNamed(
              context,
              AppRoutes.artistDetails,
              arguments: {
                'id': userId,
                'username': artistName,
                'name': artistName,
              },
            );
          }
        },
        child: SlidingText(text: getArtistDisplay(track['artist_name'], track['user'] ?? track['username'])),
      ),
      trailing: const Icon(Icons.play_circle_outline),
    );
  }

  Widget _buildAlbumItem(Map<String, dynamic> album) {
    final theme = Theme.of(context);
    return ListTile(
      onTap: () {
        Navigator.pushNamed(context, AppRoutes.albumDetails, arguments: album['id']);
      },
      contentPadding: EdgeInsets.zero,
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: AppNetworkImage(
          url: album['cover_url']?.toString(),
          width: 48,
          height: 48,
          fit: BoxFit.cover,
          placeholderIcon: Icons.album,
        ),
      ),
      title: SlidingText(text: album['title'] ?? 'Untitled', style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: GestureDetector(
        onTap: () {
          final artistData = album['user'] ?? album['username'] ?? album['artist_name'];
          if (artistData != null) {
            Navigator.pushNamed(
              context,
              AppRoutes.artistDetails,
              arguments: artistData is Map ? artistData : {'username': artistData},
            );
          }
        },
        child: SlidingText(text: getArtistDisplay(album['artist_name'], album['user'] ?? album['username'])),
      ),
      trailing: const Icon(Icons.chevron_right),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}
