import 'package:frontend/app.dart';
import 'package:frontend/widgets/navigation/adaptive_scaffold.dart';
import 'package:frontend/controller/search/search_controller.dart' as app_search;
import 'package:frontend/utils/api_client.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late app_search.AppSearchController _searchController;
  final TextEditingController _textController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _initializeController();
  }

  void _initializeController() {
    final authController = Provider.of<AuthController>(context, listen: false);
    _searchController = app_search.AppSearchController(
      searchService: SearchService(
        dio: ApiClient.createDio(token: authController.token),
      ),
    );
    _searchController.loadTrendingSearches();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _textController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    setState(() {});
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _searchController.performSearch(query);
    });
  }

  @override
  Widget build(BuildContext context) {
    final bodyContent = Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: TextField(
            controller: _textController,
            onChanged: _onSearchChanged,
            decoration: InputDecoration(
              hintText: context.tr('search_hint', fallback: "What do you want to listen to?"),
              hintStyle: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
              prefixIcon: Icon(Icons.search, color: Theme.of(context).colorScheme.onSurfaceVariant),
              suffixIcon: _textController.text.isNotEmpty
                  ? IconButton(
                      icon: Icon(Icons.clear, color: Theme.of(context).colorScheme.onSurfaceVariant),
                      onPressed: () {
                        _debounce?.cancel();
                        _textController.clear();
                        _searchController.clearResults();
                        setState(() {});
                      },
                    )
                  : null,
              filled: true,
              fillColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
          ),
        ),
        Expanded(
          child: ListenableBuilder(
            listenable: _searchController,
            builder: (context, _) {
              if (_searchController.isLoading) {
                return const AppSkeletonShimmer(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: SingleChildScrollView(
                      physics: NeverScrollableScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SkeletonText(width: 120, height: 18),
                          SizedBox(height: 12),
                          SkeletonTrackRow(),
                          SkeletonTrackRow(),
                          SkeletonTrackRow(),
                          SkeletonTrackRow(),
                          SkeletonTrackRow(),
                          SkeletonTrackRow(),
                        ],
                      ),
                    ),
                  ),
                );
              }

              if (_searchController.error != null) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
                        const SizedBox(height: 16),
                        Text(
                          "Search Error",
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _searchController.error!,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: () => _searchController.performSearch(_textController.text),
                          child: const Text("Try Again"),
                        ),
                      ],
                    ),
                  ),
                );
              }

              if (_searchController.trackResults.isEmpty &&
                  _searchController.albumResults.isEmpty &&
                  _searchController.artistResults.isEmpty) {
                return _buildTrendingOrEmpty();
              }

              return ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  if (_searchController.trackResults.isNotEmpty) ...[
                    _buildSectionTitle("Songs"),
                    ..._searchController.trackResults.map((track) => _buildTrackTile(track)),
                  ],
                  if (_searchController.albumResults.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    _buildSectionTitle("Albums"),
                    _buildHorizontalList(_searchController.albumResults, 'album'),
                  ],
                  if (_searchController.artistResults.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    _buildSectionTitle("Artists"),
                    _buildHorizontalList(_searchController.artistResults, 'artist'),
                  ],
                  const SizedBox(height: 100),
                ],
              );
            },
          ),
        ),
      ],
    );

    return AdaptiveScaffold(
      currentIndex: 1,
      body: bodyContent,
    );
  }

  Widget _buildTrendingOrEmpty() {
    final theme = Theme.of(context);
    if (_textController.text.isEmpty && _searchController.isTrendingLoading) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            SkeletonBox(width: 90, height: 32, borderRadius: 20),
            SkeletonBox(width: 110, height: 32, borderRadius: 20),
            SkeletonBox(width: 80, height: 32, borderRadius: 20),
            SkeletonBox(width: 120, height: 32, borderRadius: 20),
          ],
        ),
      );
    }

    if (_textController.text.isEmpty &&
        _searchController.trendingError != null) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Could not load trending searches.',
              style: TextStyle(color: theme.colorScheme.onSurface),
              textAlign: TextAlign.center,
            ),
            TextButton(
              onPressed: _searchController.loadTrendingSearches,
              child: Text(context.tr('retry', fallback: 'Retry')),
            ),
          ],
        ),
      );
    }

    if (_textController.text.isEmpty && _searchController.trendingSearches.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Trending Searches", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: theme.colorScheme.onSurface)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _searchController.trendingSearches.map((query) => ActionChip(
                label: Text(query),
                labelStyle: TextStyle(color: theme.colorScheme.onSurface),
                backgroundColor: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                side: BorderSide.none,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                onPressed: () {
                  _textController.text = query;
                  setState(() {});
                  _searchController.performSearch(query);
                },
              )).toList(),
            ),
          ],
        ),
      );
    }

    if (_textController.text.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(height: 16),
            Text(
              "${context.tr('no_results', fallback: 'No results found for')} \"${_textController.text}\"",
              style: TextStyle(color: theme.colorScheme.onSurface),
            ),
          ],
        ),
      );
    }

    return Center(child: Text("Search for your favorite music", style: TextStyle(color: theme.colorScheme.onSurfaceVariant)));
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Text(
        title,
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Theme.of(context).colorScheme.onSurface),
      ),
    );
  }

  Widget _buildTrackTile(dynamic track) {
    final theme = Theme.of(context);
    final playbackController = Provider.of<PlaybackController>(context, listen: false);
    return ListTile(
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
      title: Text(track['title'] ?? 'Unknown', style: TextStyle(fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface)),
      subtitle: Text(getArtistDisplay(track['artist_name'], track['user'] ?? track['username']), style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
      onTap: () {
        playbackController.setPlaylistAndPlay(
          List<Map<String, dynamic>>.from(_searchController.trackResults.map((t) => t as Map<String, dynamic>)),
          startIndex: _searchController.trackResults.indexOf(track),
        );
        Navigator.pushNamed(context, AppRoutes.player, arguments: track);
      },
    );
  }

  Widget _buildHorizontalList(List<dynamic> items, String type) {
    final theme = Theme.of(context);
    return SizedBox(
      height: 160,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return GestureDetector(
            onTap: () {
              if (type == 'album') {
                Navigator.pushNamed(context, AppRoutes.albumDetails, arguments: item['id']);
              } else if (type == 'artist') {
                Navigator.pushNamed(context, AppRoutes.artistDetails, arguments: Map<String, dynamic>.from(item));
              }
            },
            child: Container(
              width: 120,
              margin: const EdgeInsets.only(right: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(type == 'artist' ? 60 : 12),
                    child: AppNetworkImage(
                      url: (item['profile_image_url'] ?? item['profile_pic_url'] ?? item['cover_url'] ?? item['image_url'])?.toString(),
                      width: 120,
                      height: 120,
                      fit: BoxFit.cover,
                      placeholderIcon: type == 'artist' ? Icons.person : Icons.album,
                      placeholderIconSize: 42,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SlidingText(
                    text: item['title'] ?? item['name'] ?? 'Unknown',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: theme.colorScheme.onSurface),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
