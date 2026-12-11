import 'package:frontend/app.dart';
import 'base_auth_controller.dart';
import 'package:http/http.dart' as http;
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthController extends BaseAuthController {
  SharedPreferences? _prefs;

  Future<SharedPreferences> _getPrefs() async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  bool _isGuest = false;
  bool get isGuest => _isGuest;

  String? _token;
  String? get token => _token;

  String? _username;
  String? get username => _username;

  String? _bio;
  String? get bio => _bio;

  String? _profilePicUrl;
  String? get profilePicUrl => _profilePicUrl;

  String? _connectedProvider;
  String? get connectedProvider => _connectedProvider;

  final Set<String> _connectedProviders = {};
  List<String> get connectedProviders => _connectedProviders.toList(growable: false);
  bool isSocialProviderConnected(String provider) => _connectedProviders.contains(provider);

  bool _isPasswordSet = true;
  bool get isPasswordSet => _isPasswordSet;

  int? _userId;
  int? get userId => _userId;

  bool get isAuthenticated => _token != null;

  int _resendSeconds = 0;
  Timer? _resendTimer;

  int get resendSeconds => _resendSeconds;
  bool get canResend => _resendSeconds == 0;

  void setAsGuest() {
    _isGuest = true;
    _token = null;
    _username = 'Guest';
    notifyListeners();
  }

  Future<void> onAuthSuccess(Map<String, dynamic> body, {required String provider, String? socialName, String? usernameFallback}) async {
    final token = body['token'];
    if (token is! String || token.trim().isEmpty) {
      throw const FormatException('The authentication response did not contain a valid token.');
    }

    _isGuest = false;
    _token = token;
    _username = body['user']?['username'] ?? body['username'] ?? socialName ?? usernameFallback ?? 'User';
    _userId = body['user']?['id'] ?? body['id'];
    _bio = body['user']?['bio'];
    _profilePicUrl = _userImageUrl(body['user']);
    _setConnectedProvidersFromUser(body['user'], fallbackProvider: provider);
    _isPasswordSet = body['user']?['is_password_set'] ?? true;

    await _saveAuthData(
      token: _token,
      username: _username,
      userId: _userId,
      bio: _bio,
      profilePic: _profilePicUrl,
      connectedProvider: _connectedProvider,
      isPasswordSet: _isPasswordSet,
    );
    notifyListeners();
  }

  String? _userImageUrl(dynamic user) {
    if (user is! Map) return null;

    final rawUrl = user['profile_image_url'] ??
        user['profile_pic_url'] ??
        user['profile_pic'] ??
        user['profile_image'];

    return getFullImageUrl(rawUrl?.toString());
  }

  void _setConnectedProvidersFromUser(dynamic user, {String? fallbackProvider}) {
    _connectedProviders.clear();

    if (user is Map) {
      final providers = user['connected_providers'];
      if (providers is List) {
        _connectedProviders.addAll(providers.map((provider) => provider.toString()));
      }

      if (user['google_id'] != null) _connectedProviders.add('google');
      if (user['facebook_id'] != null) _connectedProviders.add('facebook');

      final singleProvider = user['connected_provider'] ?? user['social_provider'];
      if (singleProvider != null) {
        _connectedProviders.add(singleProvider.toString());
      }
    }

    if (fallbackProvider != null && fallbackProvider.isNotEmpty) {
      _connectedProviders.add(fallbackProvider);
    }

    _connectedProvider = _connectedProviders.isEmpty ? null : _connectedProviders.first;
  }

  void startResendTimer([int seconds = 60]) {
    _resendTimer?.cancel();
    _resendSeconds = seconds;
    notifyListeners();

    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendSeconds <= 0) {
        timer.cancel();
        _resendTimer = null;
        notifyListeners();
        return;
      }

      _resendSeconds -= 1;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    super.dispose();
  }

  Map<String, String> get authHeaders {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    if (_token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  Future<void> _saveAuthData({
    String? token,
    String? username,
    int? userId,
    String? bio,
    String? profilePic,
    String? connectedProvider,
    bool? isPasswordSet,
  }) async {
    final prefs = await _getPrefs();
    if (token != null) await prefs.setString('auth_token', token);
    if (username != null) await prefs.setString('username', username);
    if (userId != null) await prefs.setInt('user_id', userId);
    if (bio != null) await prefs.setString('user_bio', bio);
    if (profilePic != null) await prefs.setString('profile_pic', profilePic);
    if (connectedProvider != null) await prefs.setString('connected_provider', connectedProvider);
    if (isPasswordSet != null) await prefs.setBool('is_password_set', isPasswordSet);
  }

  Future<void> saveIsPasswordSet(bool isSet) async {
    _isPasswordSet = isSet;
    final prefs = await _getPrefs();
    await prefs.setBool('is_password_set', isSet);
    notifyListeners();
  }

  Future<void> loadToken() async {
    final prefs = await _getPrefs();
    _token = prefs.getString('auth_token');
    _username = prefs.getString('username');
    _bio = prefs.getString('user_bio');
    _profilePicUrl = prefs.getString('profile_pic');
    _connectedProvider = prefs.getString('connected_provider');
    _userId = prefs.getInt('user_id');
    _isPasswordSet = prefs.getBool('is_password_set') ?? true;
    
    notifyListeners();

    if (_token != null) {
      await refreshProfile().timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          Logger.error("refreshProfile timed out during loadToken");
          return false;
        },
      );
    }
  }

  Future<bool> refreshProfile() async {
    if (_token == null) return false;

    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/me'),
        headers: authHeaders,
      ).timeout(const Duration(seconds: 12));

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final userData = body['user'];
        
        if (userData != null && (userData['status'] == 'suspended' || userData['is_active'] == false)) {
          setError("Your account has been suspended.");
          await logout();
          return false;
        }

        if (userData != null) {
          _username = userData['username'] ?? _username;
          _userId = userData['id'] ?? _userId;
          _bio = userData['bio'] ?? _bio;
          _profilePicUrl = _userImageUrl(userData) ?? _profilePicUrl;
          _setConnectedProvidersFromUser(userData, fallbackProvider: _connectedProvider);
          _isPasswordSet = userData['is_password_set'] ?? _isPasswordSet;

          await _saveAuthData(
            username: _username,
            userId: _userId,
            bio: _bio,
            profilePic: _profilePicUrl,
            connectedProvider: _connectedProvider,
            isPasswordSet: _isPasswordSet,
          );
          
          notifyListeners();
          return true;
        }
      } else if (response.statusCode == 401 || response.statusCode == 403) {
        final body = response.body.isNotEmpty ? jsonDecode(response.body) : {};
        setError(body['message'] ?? (response.statusCode == 403 ? "Account suspended or access denied." : "Session expired."));
        await logout();
      }
    } catch (e) {
      Logger.error("Failed to refresh profile: $e");
    }
    return false;
  }

  Future<void> logout() async {
    setLoading(true);

    try {
      if (_token != null) {
        try {
          await http.post(
            Uri.parse('${ApiConfig.baseUrl}/logout'),
            headers: authHeaders,
          ).timeout(const Duration(seconds: 10));
        } catch (e) {
          Logger.error('Logout API failed: $e');
        }
      }

      try {
        await FirebaseAuth.instance.signOut();
      } catch (e) {
        Logger.error('Firebase signOut failed: $e');
      }

      _token = null;
      _isGuest = false;
      _username = null;
      _bio = null;
      _profilePicUrl = null;
      _connectedProvider = null;
      _userId = null;
      _isPasswordSet = true;
      clearMessages();
      
      final prefs = await _getPrefs();
      await prefs.remove('auth_token');
      await prefs.remove('username');
      await prefs.remove('user_bio');
      await prefs.remove('profile_pic');
      await prefs.remove('connected_provider');
      await prefs.remove('user_id');
      await prefs.setBool('is_password_set', true);
    } finally {
      setLoading(false);
    }
  }

  Future<bool> updateProfile({required String username, String? bio, String? profilePicPath}) async {
    setLoading(true);
    clearMessages();

    try {
      final dio = ApiClient.createDio(token: _token);

      final Map<String, dynamic> data = {
        'username': username,
        'bio': bio,
      };

      if (profilePicPath != null) {
        data['profile_image'] = await MultipartFile.fromFile(profilePicPath);
      }

      final formData = FormData.fromMap(data);

      final response = await dio.post(
        '${ApiConfig.baseUrl}/user/update',
        data: formData,
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $_token',
          },
          validateStatus: (status) => true,
        ),
      );

      final body = response.data;
      Logger.api("Profile update response [${response.statusCode}]: $body");

      if (response.statusCode == 200 || response.statusCode == 201) {
        _username = body['user']?['username'] ?? username;
        _bio = body['user']?['bio'] ?? bio;
        _profilePicUrl = _userImageUrl(body['user']);
        _setConnectedProvidersFromUser(body['user'], fallbackProvider: _connectedProvider);
        _isPasswordSet = body['user']?['is_password_set'] ?? _isPasswordSet;

        await _saveAuthData(
          username: _username,
          bio: _bio,
          profilePic: _profilePicUrl,
          connectedProvider: _connectedProvider,
          isPasswordSet: _isPasswordSet,
        );

        setSuccess(body['message'] ?? 'Profile updated successfully.');
        return true;
      } else {
        setError(extractErrorMessage(body, fallback: 'Failed to update profile.'));
        return false;
      }
    } catch (e) {
      if (e is DioException) {
        setError(extractErrorMessage(e.response?.data ?? {}, fallback: e.message ?? "Update failed"));
      } else {
        setError(handleException(e));
      }
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> disconnectSocialAccount(String provider) async {
    setLoading(true);
    clearMessages();

    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/user/social/disconnect'),
        headers: authHeaders,
        body: jsonEncode({'provider': provider}),
      ).timeout(const Duration(seconds: 20));

      Map<String, dynamic> body = {};
      try {
        body = response.body.isNotEmpty ? jsonDecode(response.body) : {};
      } catch (e) {
        Logger.error("Failed to parse JSON response: $e");
        throw Exception("Server error. Please try again later.");
      }

      if (response.statusCode == 200) {
        _setConnectedProvidersFromUser(body['user']);
        await _saveAuthData(connectedProvider: _connectedProvider);
        setSuccess(body['message'] ?? 'Social account disconnected.');
        setLoading(false);
        return true;
      }

      setError(extractErrorMessage(body, fallback: 'Failed to disconnect social account.'));
      setLoading(false);
      return false;
    } catch (e) {
      setError(handleException(e));
      setLoading(false);
      return false;
    }
  }
}
