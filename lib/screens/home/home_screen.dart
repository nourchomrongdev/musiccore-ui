import 'package:frontend/app.dart';
import 'package:frontend/widgets/navigation/adaptive_scaffold.dart';
import 'package:frontend/widgets/common/responsive_layout.dart';
import 'package:permission_handler/permission_handler.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String _selectedCategory = 'All';

  late AuthController _authController;
  late PlaybackController _playbackController;

  @override
  void initState() {
    super.initState();
    _requestPermissions();
    
    _authController = Provider.of<AuthController>(context, listen: false);
    _playbackController = Provider.of<PlaybackController>(context, listen: false);
    _authController.addListener(_onAuthChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<HomeController>().loadHomeData();
      }
    });
  }

  void _onAuthChanged() {
    if (!mounted) return;

    if (_authController.isAuthenticated || _authController.isGuest) {
      context.read<HomeController>().loadHomeData();
    } else {
      _playbackController.clearAll();

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        
        Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (route) => false);

        if (_authController.errorMessage != null) {
          TopNotification.show(context, _authController.errorMessage!, success: false);
        }
      });
    }
  }

  Future<void> _requestPermissions() async {
    final status = await Permission.notification.status;
    if (status.isDenied) {
      if (!mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: Text(context.tr('notifications_allow', fallback: "Allow Notifications")),
          content: Text(context.tr('notifications_msg', fallback: "This app needs notification permission to show the music player on your lock screen and notification shade.")),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(context.tr('later', fallback: "Later")),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                await Permission.notification.request();
              },
              child: Text(context.tr('allow', fallback: "Allow")),
            ),
          ],
        ),
      );
    }
  }

  void _openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  String _getGreeting(String username) {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return "${context.tr('good_morning', fallback: 'Good morning')}, $username 👋";
    } else if (hour < 17) {
      return "${context.tr('good_afternoon', fallback: 'Good afternoon')}, $username 👋";
    } else {
      return "${context.tr('good_evening', fallback: 'Good evening')}, $username 👋";
    }
  }

  Widget _buildSectionHeader(String title, {VoidCallback? onShowAll}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: Theme.of(context).textTheme.headlineSmall?.color,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        if (onShowAll != null)
          TextButton(
            onPressed: onShowAll,
            child: Text(context.tr('show_all', fallback: "Show All")),
          ),
      ],
    );
  }

  Widget _buildMusicCardSkeletons() {
    return AppSkeletonShimmer(
      child: SizedBox(
        height: 200,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 4,
          itemBuilder: (context, index) => const Padding(
            padding: EdgeInsets.only(right: 12),
            child: SkeletonMusicCard(width: 150),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionEmptyState({
    required String? error,
    required String emptyMessage,
    required Future<void> Function() onRetry,
  }) {
    return SizedBox(
      height: 100,
      child: Center(
        child: error == null
            ? Text(emptyMessage, style: Theme.of(context).textTheme.bodyMedium)
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    context.tr('load_failed', fallback: 'Could not load this section.'),
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    error,
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  TextButton(
                    onPressed: onRetry,
                    child: Text(context.tr('retry', fallback: 'Retry')),
                  ),
                ],
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeController = Provider.of<ThemeController>(context);
    final authController = Provider.of<AuthController>(context);
    final playbackController = Provider.of<PlaybackController>(context, listen: false);
    final homeController = Provider.of<HomeController>(context);

    final username = authController.username ?? 'Listener';

    final bodyContent = RefreshIndicator(
      onRefresh: () => context.read<HomeController>().loadHomeData(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListenableBuilder(
              listenable: homeController,
              builder: (context, _) {
                final errors = [
                  homeController.errorRadioTracks,
                  homeController.errorRadio,
                  homeController.errorNewReleases,
                  homeController.errorNewAlbums,
                ].whereType<String>().toList();
                if (errors.isEmpty) return const SizedBox.shrink();

                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Row(
                    children: [
                      const Icon(Icons.cloud_off, color: Colors.redAccent),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Some music could not be refreshed.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            Text(
                              errors.first,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: homeController.loadHomeData,
                        child: Text(context.tr('retry', fallback: 'Retry')),
                      ),
                    ],
                  ),
                );
              },
            ),
            // Connectivity banner
            Consumer<ConnectivityController>(
              builder: (context, connectivity, child) {
                if (connectivity.isConnected) return const SizedBox.shrink();
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.redAccent, Colors.red.shade800],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.cloud_off, color: Colors.white, size: 24),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.tr('no_internet', fallback: "No Connection"),
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                            Text(
                              context.tr('check_connection', fallback: "Please check your network"),
                              style: const TextStyle(color: Colors.white70, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.read<HomeController>().loadHomeData(),
                        child: Text(
                          context.tr('retry', fallback: "Retry"),
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

            // Greeting Header
            Text(
              _getGreeting(username),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 16),

            // Top Category Chips
            HomeTopChips(
              username: username,
              profilePicUrl: authController.profilePicUrl,
              onAvatarTap: _openDrawer,
              selectedCategory: _selectedCategory,
              onCategorySelected: (category) {
                setState(() {
                  _selectedCategory = category;
                });
              },
            ),

            const SizedBox(height: 24),

            if (_selectedCategory == 'All') ...[
              if (authController.isAuthenticated) _buildRecentlyPlayed(playbackController),
              _buildRadioSection(homeController),
              _buildNewReleases(themeController, playbackController, homeController),
              _buildRecentAlbums(themeController, homeController),
            ] else ...[
              _buildRadioTracksSection(playbackController, homeController),
              _buildNewReleases(themeController, playbackController, homeController),
              _buildRecentAlbums(themeController, homeController),
              if (authController.isAuthenticated) _buildRecentlyPlayed(playbackController),
            ],

            const SizedBox(height: 100),
          ],
        ),
      ),
    );

    return AdaptiveScaffold(
      scaffoldKey: _scaffoldKey,
      currentIndex: 0,
      drawer: AppDrawer(
        username: authController.username ?? 'User',
        profilePicUrl: authController.profilePicUrl,
        isDarkMode: themeController.isDarkMode,
        onThemeToggle: (enabled) => themeController.setDarkMode(enabled),
        onProfileTap: () {
          Navigator.pop(context);
          Navigator.pushNamed(context, AppRoutes.profile);
        },
        onRecentTap: () {
          Navigator.pop(context);
          Navigator.pushNamed(context, AppRoutes.recent);
        },
        onSettingsTap: () {
          Navigator.pop(context);
          Navigator.pushNamed(context, AppRoutes.settings);
        },
        onLogoutTap: () async {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => Center(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 16),
                      Text(context.tr('logging_out', fallback: "Logging out...")),
                    ],
                  ),
                ),
              ),
            ),
          );

          final nav = Navigator.of(context);
          try {
            playbackController.clearAll();
            Provider.of<UploadController>(context, listen: false).clearAll();
            await authController.logout();
            
            if (mounted) {
              nav.pop();
              nav.pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
            }
          } catch (e) {
            if (mounted) {
              nav.pop();
              TopNotification.show(context, context.tr('logout_failed', fallback: "Logout failed"), success: false);
            }
          }
        },
      ),
      body: bodyContent,
    );
  }

  Widget _buildRadioTracksSection(PlaybackController playbackController, HomeController homeController) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          context.tr('made_for_you', fallback: "Made For You"),
          onShowAll: () {
            Navigator.pushNamed(
              context,
              AppRoutes.discovery,
              arguments: {'type': DiscoveryType.tracks, 'title': context.tr('made_for_you', fallback: 'Made For You')}
            );
          },
        ),
        const SizedBox(height: 15),
        ListenableBuilder(
          listenable: homeController,
          builder: (context, _) {
            if (homeController.isLoadingRadioTracks &&
                homeController.radioTracks.isEmpty) {
              return _buildMusicCardSkeletons();
            }

            if (homeController.radioTracks.isEmpty) {
              return _buildSectionEmptyState(
                error: homeController.errorRadioTracks,
                emptyMessage: 'No radio tracks available',
                onRetry: homeController.loadRadioTracks,
              );
            }

            return SizedBox(
              height: 200,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: homeController.radioTracks.length,
                itemBuilder: (context, index) {
                  final track = homeController.radioTracks[index];
                  return GestureDetector(
                    onTap: () {
                      playbackController.setPlaylistAndPlay(
                        List<Map<String, dynamic>>.from(
                          homeController.radioTracks.map((t) => t as Map<String, dynamic>)
                        ),
                        startIndex: index,
                      );
                      Navigator.pushNamed(context, AppRoutes.player, arguments: track);
                    },
                    child: Padding(
                      padding: const EdgeInsets.only(right: 12.0),
                      child: SizedBox(
                        width: 150,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: AppNetworkImage(
                                url: track['cover_url'],
                                width: 150,
                                height: 150,
                              ),
                            ),
                            const SizedBox(height: 8),
                            SlidingText(
                              text: track['title'] ?? 'Unknown',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                            GestureDetector(
                              onTap: () {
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
                              },
                              child: SlidingText(
                                text: getArtistDisplay(track['artist_name'], track['user'] ?? track['username']),
                                style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 11),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
        const SizedBox(height: 25),
      ],
    );
  }

  Widget _buildRecentlyPlayed(PlaybackController playbackController) {
    if (playbackController.recentTracks.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          context.tr('recently_played', fallback: "Recently Played"),
          onShowAll: () {
            Navigator.pushNamed(
              context,
              AppRoutes.discovery,
              arguments: {'type': DiscoveryType.recentlyPlayed, 'title': context.tr('recently_played', fallback: 'Recently Played')}
            );
          },
        ),
        const SizedBox(height: 15),
        SizedBox(
          height: 70,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: playbackController.recentTracks.length,
            itemBuilder: (context, index) {
              final track = playbackController.recentTracks[index];
              return GestureDetector(
                onTap: () {
                  Navigator.pushNamed(context, AppRoutes.player, arguments: track);
                },
                child: Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Container(
                    width: 220,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: AppNetworkImage(
                            url: track['cover_url'],
                            width: 48,
                            height: 48,
                            placeholderIconSize: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SlidingText(
                                text: track['title'] ?? 'Unknown',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                              SlidingText(
                                text: getArtistDisplay(track['artist_name'], track['user'] ?? track['username']),
                                style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 25),
      ],
    );
  }

  Widget _buildRadioSection(HomeController homeController) {
    final columnCount = ResponsiveLayout.getGridColumnCount(
      context,
      mobile: 2,
      tablet: 3,
      desktop: 4,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          context.tr('radio_stations', fallback: "Radio - Stations"),
          onShowAll: () {
            Navigator.pushNamed(context, AppRoutes.genres);
          },
        ),
        const SizedBox(height: 15),
        ListenableBuilder(
          listenable: homeController,
          builder: (context, _) {
            if (homeController.isLoadingRadio &&
                homeController.radioStations.isEmpty) {
              return const StationSkeleton();
            }

            final stations = List.from(homeController.radioStations);
            if (stations.isNotEmpty && !stations.any((s) => s['name'] == 'Other')) {
              stations.add({'id': -1, 'name': 'Other'});
            }

            if (stations.isEmpty) {
              return _buildSectionEmptyState(
                error: homeController.errorRadio,
                emptyMessage: 'No radio stations available',
                onRetry: homeController.loadRadioStations,
              );
            }

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columnCount,
                childAspectRatio: 3.2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: stations.length,
              itemBuilder: (context, index) {
                final station = stations[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      AppRoutes.stationDetails,
                      arguments: Map<String, dynamic>.from(station),
                    );
                  },
                  child: RadioCard(
                    title: station['name'] ?? 'Unknown Station',
                  ),
                );
              },
            );
          },
        ),
        const SizedBox(height: 25),
      ],
    );
  }

  Widget _buildNewReleases(ThemeController themeController, PlaybackController playbackController, HomeController homeController) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          context.tr('new_releases', fallback: "New Releases"),
          onShowAll: () {
            Navigator.pushNamed(
              context,
              AppRoutes.discovery,
              arguments: {'type': DiscoveryType.tracks, 'title': context.tr('all_tracks', fallback: 'All Tracks')}
            );
          },
        ),
        const SizedBox(height: 15),
        ListenableBuilder(
          listenable: homeController,
          builder: (context, _) {
            if (homeController.isLoadingNewReleases &&
                homeController.newReleaseTracks.isEmpty) {
              return _buildMusicCardSkeletons();
            }

            if (homeController.newReleaseTracks.isEmpty) {
              return _buildSectionEmptyState(
                error: homeController.errorNewReleases,
                emptyMessage: 'No new releases available',
                onRetry: homeController.loadNewReleaseTracks,
              );
            }

            return SizedBox(
              height: 200,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: homeController.newReleaseTracks.length,
                itemBuilder: (context, index) {
                  final track = homeController.newReleaseTracks[index];
                  return GestureDetector(
                    onTap: () {
                      playbackController.setPlaylistAndPlay(
                        List<Map<String, dynamic>>.from(
                          homeController.newReleaseTracks.map((t) => t as Map<String, dynamic>)
                        ),
                        startIndex: index,
                      );
                      Navigator.pushNamed(context, AppRoutes.player, arguments: track);
                    },
                    child: Padding(
                      padding: const EdgeInsets.only(right: 12.0),
                      child: SizedBox(
                        width: 150,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: AppNetworkImage(
                                url: track['cover_url'],
                                width: 150,
                                height: 150,
                              ),
                            ),
                            const SizedBox(height: 8),
                            SlidingText(
                              text: track['title'] ?? 'Unknown',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                            GestureDetector(
                              onTap: () {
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
                              },
                              child: SlidingText(
                                text: getArtistDisplay(track['artist_name'], track['user'] ?? track['username']),
                                style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 11),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
        const SizedBox(height: 25),
      ],
    );
  }

  Widget _buildRecentAlbums(ThemeController themeController, HomeController homeController) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          context.tr('recent_albums', fallback: "Recent Albums"),
          onShowAll: () {
            Navigator.pushNamed(
              context,
              AppRoutes.discovery,
              arguments: {'type': DiscoveryType.albums, 'title': context.tr('all_albums', fallback: 'All Albums')}
            );
          },
        ),
        const SizedBox(height: 15),
        ListenableBuilder(
          listenable: homeController,
          builder: (context, _) {
            if (homeController.isLoadingNewAlbums &&
                homeController.newReleaseAlbums.isEmpty) {
              return _buildMusicCardSkeletons();
            }

            if (homeController.newReleaseAlbums.isEmpty) {
              return _buildSectionEmptyState(
                error: homeController.errorNewAlbums,
                emptyMessage: 'No albums available',
                onRetry: homeController.loadNewReleaseAlbums,
              );
            }

            return SizedBox(
              height: 200,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: homeController.newReleaseAlbums.length,
                itemBuilder: (context, index) {
                  final album = homeController.newReleaseAlbums[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.albumDetails,
                        arguments: album['id'],
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.only(right: 12.0),
                      child: SizedBox(
                        width: 150,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: AppNetworkImage(
                                url: album['cover_url'],
                                width: 150,
                                height: 150,
                                placeholderIcon: Icons.album,
                              ),
                            ),
                            const SizedBox(height: 8),
                            SlidingText(
                              text: album['title'] ?? 'Unknown Album',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                            SlidingText(
                              text: getArtistDisplay(album['artist_name'], album['user'] ?? album['username']),
                              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
        const SizedBox(height: 25),
      ],
    );
  }

  @override
  void dispose() {
    _authController.removeListener(_onAuthChanged);
    super.dispose();
  }
}
