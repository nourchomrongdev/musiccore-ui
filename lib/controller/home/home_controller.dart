import 'package:frontend/app.dart';

class HomeController extends ChangeNotifier {
  final HomeService homeService;
  bool _isDisposed = false;
  bool _isInitialLoading = false;

  HomeController({required this.homeService});

  /// Update the auth token for the underlying service
  void updateToken(String? token) {
    final oldHeader = homeService.dio.options.headers['Authorization'];
    final newHeader = token != null ? 'Bearer $token' : null;

    if (token != null) {
      homeService.dio.options.headers['Authorization'] = 'Bearer $token';
    } else {
      homeService.dio.options.headers.remove('Authorization');
      radioTracks = [];
      _saveToCache();
    }

    if (oldHeader != newHeader) {
      Future.microtask(() => loadHomeData());
    }
  }

  // State variables
  List<dynamic> radioStations = [];
  List<dynamic> newReleaseTracks = [];
  List<dynamic> newReleaseAlbums = [];
  List<dynamic> radioTracks = [];

  bool isLoadingRadio = false;
  bool isLoadingNewReleases = false;
  bool isLoadingNewAlbums = false;
  bool isLoadingRadioTracks = false;

  String? errorRadio;
  String? errorNewReleases;
  String? errorNewAlbums;
  String? errorRadioTracks;

  /// Load home page data
  Future<void> loadHomeData() async {
    if (_isInitialLoading) return;
    
    _isInitialLoading = true;
    // Load from cache first for instant UI
    await _loadFromCache();
    
    try {
      // Fetch data. Note: loadRadioTracks usually requires auth on backend, 
      // but we try it anyway as service handles empty results.
      await Future.wait([
        loadRadioStations(),
        loadNewReleaseTracks(),
        loadNewReleaseAlbums(),
        loadRadioTracks(),
      ]).timeout(const Duration(seconds: 25));
    } catch (e) {
      Logger.error('Error loading home data: $e');
    } finally {
      _isInitialLoading = false;
    }
  }

  /// Save current data to local cache
  Future<void> _saveToCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('cache_radio_stations', jsonEncode(radioStations));
      await prefs.setString('cache_new_release_tracks', jsonEncode(newReleaseTracks));
      await prefs.setString('cache_new_release_albums', jsonEncode(newReleaseAlbums));
      await prefs.setString('cache_radio_tracks', jsonEncode(radioTracks));
    } catch (e) {
      Logger.error('Error saving home cache: $e');
    }
  }

  /// Load data from local cache
  Future<void> _loadFromCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      final cachedStations = prefs.getString('cache_radio_stations');
      if (cachedStations != null) radioStations = jsonDecode(cachedStations);
      
      final cachedTracks = prefs.getString('cache_new_release_tracks');
      if (cachedTracks != null) newReleaseTracks = jsonDecode(cachedTracks);
      
      final cachedAlbums = prefs.getString('cache_new_release_albums');
      if (cachedAlbums != null) newReleaseAlbums = jsonDecode(cachedAlbums);

      final cachedRadioTracks = prefs.getString('cache_radio_tracks');
      if (cachedRadioTracks != null) radioTracks = jsonDecode(cachedRadioTracks);
      
      if (radioStations.isNotEmpty || newReleaseTracks.isNotEmpty || newReleaseAlbums.isNotEmpty) {
        notifyListeners();
      }
    } catch (e) {
      Logger.error('Error loading home cache: $e');
    }
  }

  /// Load radio tracks
  Future<void> loadRadioTracks() async {
    isLoadingRadioTracks = true;
    errorRadioTracks = null;
    notifyListeners();

    try {
      radioTracks = await homeService.getRadioTracks(limit: 10);
      errorRadioTracks = null;
      _saveToCache(); // Update cache
    } catch (e) {
      errorRadioTracks = e.toString();
    } finally {
      isLoadingRadioTracks = false;
      notifyListeners();
    }
  }

  /// Load radio stations (genres)
  Future<void> loadRadioStations() async {
    isLoadingRadio = true;
    errorRadio = null;
    notifyListeners();

    try {
      radioStations = await homeService.getGenres();
      errorRadio = null;
      _saveToCache(); // Update cache
    } catch (e) {
      errorRadio = e.toString();
    } finally {
      isLoadingRadio = false;
      notifyListeners();
    }
  }

  /// Get 10 random tracks for a specific genre
  Future<List<dynamic>> getStationTracks(int genreId) async {
    return await homeService.getGenreTracks(genreId, limit: 10);
  }

  /// Load new release tracks
  Future<void> loadNewReleaseTracks() async {
    isLoadingNewReleases = true;
    errorNewReleases = null;
    notifyListeners();

    try {
      newReleaseTracks = await homeService.getNewReleaseTracks(limit: 10);
      errorNewReleases = null;
      _saveToCache(); // Update cache
    } catch (e) {
      errorNewReleases = e.toString();
    } finally {
      isLoadingNewReleases = false;
      notifyListeners();
    }
  }

  /// Load new release albums
  Future<void> loadNewReleaseAlbums() async {
    isLoadingNewAlbums = true;
    errorNewAlbums = null;
    notifyListeners();

    try {
      newReleaseAlbums = await homeService.getNewReleaseAlbums(limit: 10);
      errorNewAlbums = null;
      _saveToCache(); // Update cache
    } catch (e) {
      errorNewAlbums = e.toString();
    } finally {
      isLoadingNewAlbums = false;
      notifyListeners();
    }
  }

  @override
  void notifyListeners() {
    if (_isDisposed) return;
    super.notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    homeService.cancelRequests();
    super.dispose();
  }
}
