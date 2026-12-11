import 'package:frontend/app.dart';

class AboutController extends ChangeNotifier {
  final AboutService aboutService;
  bool _isLoading = false;
  Map<String, dynamic>? _aboutData;

  AboutController({required this.aboutService});

  bool get isLoading => _isLoading;
  Map<String, dynamic>? get aboutData => _aboutData;

  Future<void> loadAboutData({bool forceRefresh = false, String? locale}) async {
    if (!forceRefresh && locale == null) {
      await _loadFromCache();
    }

    if (_aboutData == null || forceRefresh || locale != null) {
      await fetchAboutUs(locale: locale);
    }
  }

  Future<void> fetchAboutUs({String? locale}) async {
    _isLoading = true;
    // Delay notify to avoid "setState() or markNeedsBuild() called during build"
    Future.microtask(() => notifyListeners());

    try {
      final data = await aboutService.getAboutUs(locale: locale);
      if (data != null) {
        if (locale == null) {
          _aboutData = data;
          await _saveToCache(data);
        } else {
          // If we're fetching for a specific locale (admin), we don't overwrite the main cache
          // But we can return it or store it elsewhere. 
          // For simplicity, let's keep it in _aboutData if it's for the current locale
          final prefs = await SharedPreferences.getInstance();
          final currentLang = prefs.getString('language_code') ?? 'en';
          if (locale == currentLang) {
            _aboutData = data;
            await _saveToCache(data);
          }
        }
      }
    } catch (e) {
      Logger.error('AboutController Error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateAboutUs(String locale, Map<String, dynamic> data) async {
    _isLoading = true;
    notifyListeners();
    try {
      final success = await aboutService.saveAboutUs(locale, data);
      if (success) {
        final prefs = await SharedPreferences.getInstance();
        final currentLang = prefs.getString('language_code') ?? 'en';
        if (locale == currentLang) {
          await fetchAboutUs(locale: locale);
        }
      }
      return success;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _saveToCache(Map<String, dynamic> data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('cache_about_us', jsonEncode(data));
    } catch (e) {
      Logger.error('Error saving about us cache: $e');
    }
  }

  Future<void> _loadFromCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedData = prefs.getString('cache_about_us');
      if (cachedData != null) {
        _aboutData = jsonDecode(cachedData);
        Future.microtask(() => notifyListeners());
      }
    } catch (e) {
      Logger.error('Error loading about us cache: $e');
    }
  }
}
