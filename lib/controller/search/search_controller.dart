import 'package:frontend/app.dart';

class AppSearchController extends ChangeNotifier {
  final SearchService searchService;

  AppSearchController({required this.searchService});

  // State variables
  List<dynamic> trackResults = [];
  List<dynamic> albumResults = [];
  List<dynamic> artistResults = [];
  List<String> trendingSearches = [];
  
  bool isLoading = false;
  bool isTrendingLoading = false;
  String? error;
  String? trendingError;
  String currentQuery = '';
  int _searchGeneration = 0;

  /// Perform search
  Future<void> performSearch(String query) async {
    if (query.trim().isEmpty) {
      clearResults();
      return;
    }

    currentQuery = query;
    final generation = ++_searchGeneration;
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final results = await searchService.search(query);
      if (generation != _searchGeneration) return;
      trackResults = results['tracks'] ?? [];
      albumResults = results['albums'] ?? [];
      artistResults = results['artists'] ?? [];
      error = null;
    } catch (e) {
      if (generation != _searchGeneration) return;
      error = e.toString();
      trackResults = [];
      albumResults = [];
      artistResults = [];
    } finally {
      if (generation == _searchGeneration) {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  /// Load trending searches
  Future<void> loadTrendingSearches() async {
    if (isTrendingLoading) return;
    isTrendingLoading = true;
    trendingError = null;
    notifyListeners();

    try {
      trendingSearches = await searchService.getTrendingSearches();
    } catch (e) {
      trendingError = e.toString();
    } finally {
      isTrendingLoading = false;
      notifyListeners();
    }
  }

  /// Clear all results
  void clearResults({bool keepQuery = false}) {
    _searchGeneration++;
    if (!keepQuery) currentQuery = '';
    trackResults = [];
    albumResults = [];
    artistResults = [];
    isLoading = false;
    error = null;
    notifyListeners();
  }
}
