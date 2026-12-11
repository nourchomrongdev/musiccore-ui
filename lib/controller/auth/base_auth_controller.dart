import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:frontend/app.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:io' show Platform;

abstract class BaseAuthController extends ChangeNotifier {
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  Timer? _loadingTimeout;

  String? errorMessage;
  String? successMessage;
  Map<String, dynamic>? fieldErrors;

  void setLoading(bool value, {int timeoutSeconds = 30}) {
    _isLoading = value;
    _loadingTimeout?.cancel();
    
    if (value) {
      _loadingTimeout = Timer(Duration(seconds: timeoutSeconds), () {
        if (_isLoading) {
          _isLoading = false;
          errorMessage = "Network timeout. Check if your server is running at ${ApiConfig.serverUrl}";
          notifyListeners();
        }
      });
    }
    
    notifyListeners();
  }

  @override
  void dispose() {
    _loadingTimeout?.cancel();
    super.dispose();
  }

  void setError(String? message, {Map<String, dynamic>? errors}) {
    errorMessage = message;
    fieldErrors = errors;
    successMessage = null;
    notifyListeners();
  }

  void setSuccess(String? message) {
    successMessage = message;
    errorMessage = null;
    fieldErrors = null;
    notifyListeners();
  }

  void clearMessages({bool keepSuccess = false}) {
    errorMessage = null;
    fieldErrors = null;
    if (!keepSuccess) {
      successMessage = null;
    }
    notifyListeners();
  }

  String extractErrorMessage(Map<String, dynamic> body, {String fallback = 'Action failed.'}) {
    if (body['errors'] is Map<String, dynamic>) {
      fieldErrors = body['errors'] as Map<String, dynamic>;
    }

    if (body['message'] != null) {
      return body['message'].toString();
    }

    if (fieldErrors != null && fieldErrors!.isNotEmpty) {
      final firstError = fieldErrors!.values.first;
      if (firstError is List && firstError.isNotEmpty) {
        return firstError.first.toString();
      }
      return firstError.toString();
    }

    return fallback;
  }

  Map<String, String> get devicePayload {
    if (kIsWeb) {
      return {
        'device_name': 'Web Browser',
        'platform': 'web',
        'platform_version': 'unknown',
      };
    }
    
    final platformName = Platform.operatingSystem;
    final platformVersion = Platform.operatingSystemVersion;

    return {
      'device_name': platformName == 'android' ? 'Android device' : '${platformName[0].toUpperCase()}${platformName.substring(1)} device',
      'platform': platformName,
      'platform_version': platformVersion,
    };
  }

  String handleException(dynamic e) {
    Logger.error("Auth Exception: $e");
    
    if (e is PlatformException) {
      if (e.code == 'sign_in_canceled' || e.code == 'canceled') {
        return 'Sign-in was cancelled.';
      }
      if (e.code == 'network_error') {
        return 'Network error. Please check your internet connection.';
      }
    }

    if (e is FirebaseAuthException) {
      if (e.code == 'user-disabled') return 'This account has been disabled.';
      if (e.code == 'user-not-found' || e.code == 'wrong-password') return 'Invalid email or password.';
    }

    return 'Authentication failed. Please try again.';
  }
}
