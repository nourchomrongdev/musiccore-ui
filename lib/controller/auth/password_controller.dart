import 'package:frontend/app.dart';
import 'base_auth_controller.dart';
import 'package:http/http.dart' as http;

class PasswordController extends BaseAuthController {
  final AuthController _authController;

  PasswordController(this._authController);

  String? _email;
  String? _resetCode;

  Future<bool> forgotPassword(String email) async {
    setLoading(true);
    clearMessages();
    
    final cleanEmail = email.trim().toLowerCase();
    _email = cleanEmail;

    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/forgot-password'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
        body: jsonEncode({'email': _email}),
      ).timeout(const Duration(seconds: 20));

      final body = response.body.isNotEmpty ? jsonDecode(response.body) : {};

      if (response.statusCode == 200) {
        setSuccess(body['message'] ?? 'Verification code sent.');
        _authController.startResendTimer();
        setLoading(false);
        return true;
      } else {
        setError(body['message'] ?? 'Failed to send code.');
        setLoading(false);
        return false;
      }
    } catch (e) {
      setError(handleException(e));
      setLoading(false);
      return false;
    }
  }

  Future<bool> verifyCode(String code) async {
    final cleanCode = code.trim();
    setLoading(true);
    clearMessages();

    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/verify-code'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
        body: jsonEncode({
          'email': _email,
          'code': cleanCode,
        }),
      ).timeout(const Duration(seconds: 20));

      Map<String, dynamic> body = {};
      try {
        body = response.body.isNotEmpty ? jsonDecode(response.body) : {};
      } catch (e) {
        throw Exception("Server error. Please try again later.");
      }

      if (response.statusCode == 200) {
        _resetCode = cleanCode;
        setSuccess(body['message'] ?? 'Code verified.');
        setLoading(false);
        return true;
      } else {
        setError(body['message'] ?? 'Invalid code.');
        setLoading(false);
        return false;
      }
    } catch (e) {
      setError(handleException(e));
      setLoading(false);
      return false;
    }
  }

  Future<bool> resetPassword(String password) async {
    setLoading(true);
    clearMessages();

    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/reset-password'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
        body: jsonEncode({
          'email': _email,
          'code': _resetCode,
          'password': password,
          'password_confirmation': password,
        }),
      ).timeout(const Duration(seconds: 20));

      Map<String, dynamic> body = {};
      try {
        body = response.body.isNotEmpty ? jsonDecode(response.body) : {};
      } catch (e) {
        throw Exception("Server error. Please try again later.");
      }

      if (response.statusCode == 200) {
        setSuccess(body['message'] ?? 'Password reset successfully.');
        _resetCode = null;
        setLoading(false);
        return true;
      } else {
        setError(body['message'] ?? 'Failed to reset password.');
        setLoading(false);
        return false;
      }
    } catch (e) {
      setError(handleException(e));
      setLoading(false);
      return false;
    }
  }

  Future<bool> changePassword({
    String? currentPassword,
    String? code,
    required String password,
  }) async {
    setLoading(true);
    clearMessages();

    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/user/change-password'),
        headers: _authController.authHeaders,
        body: jsonEncode({
          'current_password': currentPassword?.trim().isEmpty == true ? null : currentPassword,
          'code': code?.trim(),
          'password': password,
          'password_confirmation': password,
        }),
      ).timeout(const Duration(seconds: 20));

      Map<String, dynamic> body = {};
      try {
        body = response.body.isNotEmpty ? jsonDecode(response.body) : {};
      } catch (e) {
        throw Exception("Server error. Please try again later.");
      }

      if (response.statusCode == 200) {
        await _authController.saveIsPasswordSet(true);
        setSuccess(body['message'] ?? 'Password changed successfully.');
        setLoading(false);
        return true;
      }

      final error = extractErrorMessage(body, fallback: 'Failed to change password.');
      setError(error);
      setLoading(false);
      return false;
    } catch (e) {
      setError(handleException(e));
      setLoading(false);
      return false;
    }
  }

  Future<bool> sendSecurityCode() async {
    setLoading(true);
    clearMessages();

    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/user/security-code'),
        headers: _authController.authHeaders,
      ).timeout(const Duration(seconds: 20));

      Map<String, dynamic> body = {};
      try {
        body = response.body.isNotEmpty ? jsonDecode(response.body) : {};
      } catch (e) {
        throw Exception("Server error. Please try again later.");
      }

      if (response.statusCode == 200) {
        setSuccess(body['message'] ?? 'Security code sent.');
        _authController.startResendTimer();
        setLoading(false);
        return true;
      }

      final error = extractErrorMessage(body, fallback: 'Failed to send security code.');
      setError(error);
      setLoading(false);
      return false;
    } catch (e) {
      setError(handleException(e));
      setLoading(false);
      return false;
    }
  }
}
