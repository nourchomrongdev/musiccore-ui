import 'package:frontend/app.dart';
import 'base_auth_controller.dart';
import 'package:http/http.dart' as http;

class LoginController extends BaseAuthController {
  final AuthController _authController;

  LoginController(this._authController);

  bool _isGuestLoading = false;
  bool get isGuestLoading => _isGuestLoading;

  Future<void> continueAsGuest() async {
    setLoading(true);
    _isGuestLoading = true;
    notifyListeners();
    
    try {
      await Future.delayed(const Duration(milliseconds: 800));
      _authController.setAsGuest();
    } finally {
      _isGuestLoading = false;
      setLoading(false);
    }
  }

  Future<bool> login(String email, String password) async {
    setLoading(true, timeoutSeconds: 30);
    clearMessages();

    Logger.api("Attempting backend login for email: $email");

    try {
      final cleanEmail = email.trim().toLowerCase();

      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/login'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
        body: jsonEncode({
          'email': cleanEmail,
          'password': password,
          ...devicePayload,
        }),
      ).timeout(const Duration(seconds: 20));

      Map<String, dynamic> body = {};
      try {
        body = response.body.isNotEmpty ? jsonDecode(response.body) : {};
      } catch (e) {
        Logger.error("Failed to parse JSON response: $e");
        throw Exception("Server error. Please try again later.");
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        await _authController.onAuthSuccess(body, provider: 'email');
        setSuccess(body['message']?.toString() ?? 'Welcome.');
        setLoading(false);
        return true;
      } else {
        final error = extractErrorMessage(body, fallback: 'Login failed. Check your credentials.');
        setError(error);
        setLoading(false);
        return false;
      }
    } catch (e) {
      setError(handleException(e));
      setLoading(false);
      return false;
    }
  }

  Future<bool> verifyLegacyCredentials(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/login/legacy-verify'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      ).timeout(const Duration(seconds: 20));

      return response.statusCode == 200;
    } catch (e) {
      Logger.error("Legacy credential verification failed: $e");
      return false;
    }
  }
}
