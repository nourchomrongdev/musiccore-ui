import 'package:frontend/app.dart';
import 'base_auth_controller.dart';
import 'package:http/http.dart' as http;

class RegisterController extends BaseAuthController {
  final AuthController _authController;

  RegisterController(this._authController);

  // Temporary storage for multi-step registration
  String? _email;
  String? _password;

  void setRegistrationData(String email, String password) {
    _email = email;
    _password = password;
    clearMessages();
    Logger.info("Registration data staged: $email");
    notifyListeners();
  }

  Future<bool> checkEmailExists(String email) async {
    final cleanEmail = email.trim().toLowerCase();
    setLoading(true);
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/check-email'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
        body: jsonEncode({
          'email': cleanEmail,
        }),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        return body['exists'] == true;
      }
      return false;
    } catch (e) {
      setError(handleException(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> checkUsernameExists(String username) async {
    final cleanUsername = username.trim().toLowerCase();
    setLoading(true);
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/check-username'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
        body: jsonEncode({
          'username': cleanUsername,
        }),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        return body['exists'] == true;
      }
      return false;
    } catch (e) {
      setError(handleException(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<String?> register(String username) async {
    if (_email == null || _password == null) {
      return 'Email or password data is missing.';
    }

    setLoading(true);
    clearMessages();

    Logger.api("Attempting registration for username: $username");

    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/register'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
        body: jsonEncode({
          'email': _email!.trim().toLowerCase(),
          'username': username,
          'password': _password,
          'password_confirmation': _password,
          ...devicePayload,
        }),
      ).timeout(const Duration(seconds: 20));

      Map<String, dynamic> body = {};
      try {
        body = response.body.isNotEmpty ? jsonDecode(response.body) : {};
      } catch (e) {
        throw const FormatException('Server returned an invalid response.');
      }

      if (response.statusCode == 201 || response.statusCode == 200) {
        await _authController.onAuthSuccess(body, provider: 'email', usernameFallback: username);
        setSuccess(body['message']?.toString() ?? 'Registration successful.');
        return null;
      }

      final error = extractErrorMessage(body, fallback: 'Registration failed.');
      setError(error);
      return error;
    } catch (e) {
      final error = handleException(e);
      setError(error);
      return error;
    } finally {
      setLoading(false);
    }
  }
}
