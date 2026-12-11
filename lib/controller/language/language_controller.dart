import 'package:frontend/app.dart';
import 'package:dio/dio.dart';

class LanguageController extends ChangeNotifier {
  final Dio dio;
  String _currentLocale = 'en';
  Map<String, String> _translations = {};
  
  // Default base translations (English)
  final Map<String, String> _defaultEnglish = AppTranslations.en;

  bool _isLoading = false;
  List<Map<String, dynamic>> _availableLanguages = [
    {'code': 'en', 'name': 'English'},
  ];

  LanguageController({required this.dio}) {
    _loadSettings();
  }

  String get currentLocale => _currentLocale;
  bool get isLoading => _isLoading;
  List<Map<String, dynamic>> get availableLanguages => _availableLanguages;

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _currentLocale = prefs.getString('language_code') ?? 'en';
    
    // Load cached translations
    final cachedJson = prefs.getString('translations_$_currentLocale');
    if (cachedJson != null) {
      try {
        final Map<String, dynamic> decoded = jsonDecode(cachedJson);
        final Map<String, String> cachedTranslations = {};
        
        decoded.forEach((key, value) {
          if (value != null) {
            cachedTranslations[key] = value.toString();
          }
        });
        
        _translations = cachedTranslations;
      } catch (e) {
        Logger.error('Error decoding cached translations: $e');
        _translations = {};
      }
    }
    
    notifyListeners();
    // Refresh from server
    fetchTranslations(_currentLocale);
    fetchLanguages();
  }

  Future<void> fetchLanguages() async {
    try {
      final response = await dio.get(
        '${ApiConfig.baseUrl}/languages',
        options: Options(headers: {'ngrok-skip-browser-warning': 'true'}),
      );
      if (response.statusCode == 200) {
        _availableLanguages = List<Map<String, dynamic>>.from(response.data);
        notifyListeners();
      }
    } catch (e) {
      Logger.error('Error fetching languages: $e');
    }
    
    // After fetching languages, sync keys to make sure backend has all base keys
    syncKeysWithBackend();
  }

  Future<void> syncKeysWithBackend() async {
    try {
      // Sending default english keys to backend so they can be translated in admin panel
      await dio.post(
        '${ApiConfig.baseUrl}/sync-translations',
        data: {
          'locale': 'en',
          'keys': _defaultEnglish,
        },
        options: Options(headers: {'ngrok-skip-browser-warning': 'true'}),
      );
    } catch (e) {
      Logger.error('Error syncing keys: $e');
    }
  }

  Future<void> fetchTranslations(String locale) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await dio.get(
        '${ApiConfig.baseUrl}/translations/$locale',
        options: Options(headers: {'ngrok-skip-browser-warning': 'true'}),
      );
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = response.data is Map ? response.data : {};
        final Map<String, String> fetchedTranslations = {};
        
        data.forEach((key, value) {
          if (value != null) {
            fetchedTranslations[key] = value.toString();
          }
        });
        
        _translations = fetchedTranslations;
        
        // Cache them
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('translations_$locale', jsonEncode(_translations));
      }
    } catch (e) {
      Logger.error('Error fetching translations: $e');
      // If failed, we still have cached or empty translations
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> saveTranslations(String locale, Map<String, String> translations) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await dio.post(
        '${ApiConfig.baseUrl}/translations/$locale',
        data: {'translations': translations},
        options: Options(headers: {'ngrok-skip-browser-warning': 'true'}),
      );
      
      if (response.statusCode == 200) {
        if (locale == _currentLocale) {
          _translations = translations;
        }
        // Update cache
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('translations_$locale', jsonEncode(translations));
      }
    } catch (e) {
      Logger.error('Error saving translations: $e');
      throw e;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addLanguage(String code, String name) async {
    final newList = List<Map<String, dynamic>>.from(_availableLanguages);
    newList.add({'code': code, 'name': name});
    
    try {
      final response = await dio.post(
        '${ApiConfig.baseUrl}/languages',
        data: {'languages': newList},
        options: Options(headers: {'ngrok-skip-browser-warning': 'true'}),
      );
      if (response.statusCode == 200) {
        _availableLanguages = newList;
        notifyListeners();
      }
    } catch (e) {
      Logger.error('Error adding language: $e');
    }
  }

  Future<void> setLanguage(String locale) async {
    if (_currentLocale == locale) return;
    
    _currentLocale = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language_code', locale);
    
    await fetchTranslations(locale);
    notifyListeners();
  }

  String translate(String key, {String? fallback}) {
    return _translations[key] ?? _defaultEnglish[key] ?? fallback ?? key;
  }
}

// Extension to make it easier to use in UI
extension TranslationExtension on BuildContext {
  String tr(String key, {String? fallback}) {
    return Provider.of<LanguageController>(this).translate(key, fallback: fallback);
  }
}
