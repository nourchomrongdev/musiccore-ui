import 'package:frontend/app.dart';
import 'package:frontend/widgets/navigation/adaptive_scaffold.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final List<Map<String, dynamic>> _myTracks = [];
  bool _isLoading = false;
  String? _tracksError;
  late HomeService _homeService;
  late AuthController _authController;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _authController = Provider.of<AuthController>(context);
    _initializeHomeService();
  }

  void _initializeHomeService() {
    _homeService = HomeService(
      dio: ApiClient.createDio(token: _authController.token),
    );
    
    if (!_isLoading && _myTracks.isEmpty) {
      _authController.refreshProfile();
      _loadMyTracks();
    }
  }

  Future<void> _loadMyTracks() async {
    if (_authController.userId == null) return;
    
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _tracksError = null;
    });
    
    try {
      Logger.info("Profile: Loading tracks for user ${_authController.userId}");
      final List<dynamic> tracks = await _homeService.getArtistTracks(_authController.userId);
      
      if (mounted) {
        setState(() {
          _myTracks.clear();
          _myTracks.addAll(tracks.cast<Map<String, dynamic>>());
          _isLoading = false;
        });
        Logger.info("Profile: Loaded ${_myTracks.length} tracks");
      }
    } catch (e) {
      Logger.error("Profile: Error loading tracks: $e");
      if (mounted) {
        setState(() {
          _isLoading = false;
          _tracksError = e.toString();
        });
      }
    }
  }

  void _showTrackOptions(Map<String, dynamic> track) {
    showModalBottomSheet(
      context: context,
      builder: (modalContext) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: const Text("Edit Track"),
            onTap: () async {
              final nav = Navigator.of(modalContext);
              nav.pop();
              final result = await nav.pushNamed(
                AppRoutes.uploadForm, 
                arguments: {'track': track}
              );
              if (result == true && mounted) {
                _loadMyTracks();
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline, color: Colors.red),
            title: const Text("Delete Track", style: TextStyle(color: Colors.red)),
            onTap: () async {
              final uploadController = context.read<UploadController>();
              final auth = context.read<AuthController>();
              final nav = Navigator.of(modalContext);
              
              nav.pop();
              
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("Delete Track"),
                  content: Text("Are you sure you want to delete '${track['title']}'?"),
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
              
              if (confirmed == true && mounted) {
                if (auth.token != null) {
                  final success = await uploadController.deleteTrack(track['id'], auth.token!);
                  if (mounted) {
                    if (success) {
                      TopNotification.show(context, "Track deleted");
                      _loadMyTracks();
                    } else {
                      TopNotification.show(context, "Failed to delete track", success: false);
                    }
                  }
                }
              }
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Future<void> _handleRefresh() async {
    await Future.wait([
      _authController.refreshProfile(),
      _loadMyTracks(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final playbackController = context.read<PlaybackController>();
    final authController = Provider.of<AuthController>(context);

    if (authController.isGuest) {
      return AdaptiveScaffold(
        currentIndex: 4,
        showAppBar: true,
        title: "Profile",
        body: const LoginRequiredWidget(
          message: "Login to view your profile, stats and uploaded tracks",
        ),
      );
    }

    final bodyContent = RefreshIndicator(
      onRefresh: _handleRefresh,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () async {
                          final result = await Navigator.pushNamed(context, AppRoutes.editProfile);
                          if (result == true && mounted) {
                            _handleRefresh();
                          }
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.settings_outlined),
                        onPressed: () => Navigator.pushNamed(context, AppRoutes.settings),
                      ),
                    ],
                  ),
                  AppAvatar(
                    username: _authController.username ?? 'User',
                    imageUrl: _authController.profilePicUrl,
                    radius: 50,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _authController.username ?? "User",
                    style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _authController.bio ?? "Music Lover",
                    style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildStatColumn(theme, _isLoading ? "..." : _myTracks.length.toString(), "Uploads"),
                      _buildStatColumn(theme, "0", "Followers"),
                      _buildStatColumn(theme, "0", "Following"),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            sliver: SliverToBoxAdapter(
              child: Text(
                "My Uploads",
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          if (_tracksError != null && _myTracks.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _tracksError!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                    TextButton(
                      onPressed: _loadMyTracks,
                      child: Text(context.tr('retry', fallback: 'Retry')),
                    ),
                  ],
                ),
              ),
            ),
          if (_isLoading && _myTracks.isEmpty)
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => const AppSkeletonShimmer(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: SkeletonTrackRow(),
                  ),
                ),
                childCount: 5,
              ),
            )
          else if (_myTracks.isEmpty && _tracksError != null)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _tracksError!,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
                    ),
                    TextButton(
                      onPressed: _loadMyTracks,
                      child: Text(context.tr('retry', fallback: 'Retry')),
                    ),
                  ],
                ),
              ),
            )
          else if (_myTracks.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: Text("You haven't uploaded any tracks yet.")),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final track = _myTracks[index];
                    return ListTile(
                      onTap: () {
                        playbackController.setPlaylistAndPlay(_myTracks, startIndex: index);
                        Navigator.pushNamed(context, AppRoutes.player, arguments: track);
                      },
                      contentPadding: EdgeInsets.zero,
                      leading: AppNetworkImage(
                        url: track['cover_url'],
                        width: 48,
                        height: 48,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      title: Text(track['title'] ?? 'Untitled', style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(getArtistDisplay(track['artist_name'], track['user'] ?? track['username'])),
                      trailing: IconButton(
                        icon: const Icon(Icons.more_vert),
                        onPressed: () => _showTrackOptions(track),
                      ),
                    );
                  },
                  childCount: _myTracks.length,
                ),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );

    return AdaptiveScaffold(
      currentIndex: 4,
      body: bodyContent,
    );
  }

  Widget _buildStatColumn(ThemeData theme, String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurface,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
