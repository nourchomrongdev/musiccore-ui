import 'package:frontend/app.dart';
import 'base_auth_controller.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart' show kIsWeb;

class SocialAuthController extends BaseAuthController {
  final AuthController _authController;
  String? _loadingProvider;
  String? get loadingProvider => _loadingProvider;

  SocialAuthController(this._authController);

  Future<bool> socialLogin(String provider) async {
    _loadingProvider = provider;
    setLoading(true, timeoutSeconds: 30);
    clearMessages();

    try {
      Map<String, String>? socialData;

      if (provider == 'google') {
        socialData = await _signInWithGoogle(requireEmail: false);
      } else if (provider == 'facebook') {
        socialData = await _signInWithFacebook(requireEmail: false);
      }

      if (socialData == null) {
        setError('Social login cancelled.');
        _loadingProvider = null;
        setLoading(false);
        return false;
      }

      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/social-login'),
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
        body: jsonEncode({
          'provider': provider,
          'provider_token': socialData['provider_token'],
          'email': socialData['email'], 
          ...devicePayload,
        }),
      ).timeout(const Duration(seconds: 30));

      Map<String, dynamic> body = {};
      try {
        body = response.body.isNotEmpty ? jsonDecode(response.body) : {};
      } catch (e) {
        Logger.error("Failed to parse JSON response: $e");
        throw Exception("Server error. Please try again later.");
      }

      if (response.statusCode == 200) {
        await _authController.onAuthSuccess(body, provider: provider, socialName: socialData['name']);
        setSuccess(body['message'] ?? 'Login successful.');
        _loadingProvider = null;
        setLoading(false);
        return true;
      }

      final error = extractErrorMessage(body, fallback: 'Social login failed.');
      setError(error);
      _loadingProvider = null;
      setLoading(false);
      return false;
    } catch (e) {
      setError(handleException(e));
      _loadingProvider = null;
      setLoading(false);
      return false;
    }
  }

  Future<bool> connectSocialAccount(String provider) async {
    _loadingProvider = provider;
    setLoading(true, timeoutSeconds: 30);
    clearMessages();

    try {
      final socialData = provider == 'google'
          ? await _signInWithGoogle()
          : provider == 'facebook'
              ? await _signInWithFacebook(requireEmail: false)
              : null;

      if (socialData == null) {
        setError('Social connection cancelled.');
        _loadingProvider = null;
        setLoading(false);
        return false;
      }

      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/user/social/connect'),
        headers: _authController.authHeaders,
        body: jsonEncode({
          'provider': provider,
          'provider_token': socialData['provider_token'],
          ...devicePayload,
        }),
      );

      Map<String, dynamic> body = {};
      try {
        body = response.body.isNotEmpty ? jsonDecode(response.body) : {};
      } catch (e) {
        throw Exception("Server error. Please try again later.");
      }

      if (response.statusCode == 200) {
        await _authController.onAuthSuccess(body, provider: provider);
        setSuccess(body['message'] ?? 'Social account connected.');
        _loadingProvider = null;
        setLoading(false);
        return true;
      }

      final error = extractErrorMessage(body, fallback: 'Failed to connect social account.');
      setError(error);
      _loadingProvider = null;
      setLoading(false);
      return false;
    } catch (e) {
      setError(handleException(e));
      _loadingProvider = null;
      setLoading(false);
      return false;
    }
  }

  Future<Map<String, String>?> _signInWithGoogle({bool requireEmail = true}) async {
    try {
      UserCredential userCredential;

      if (kIsWeb) {
        final googleProvider = GoogleAuthProvider();
        googleProvider.addScope('email');
        googleProvider.addScope('profile');
        userCredential = await FirebaseAuth.instance.signInWithPopup(googleProvider);
      } else {
        final googleSignIn = GoogleSignIn(
          serverClientId: ApiConfig.googleServerClientId,
        );

        await googleSignIn.signOut();
        await FirebaseAuth.instance.signOut();

        Logger.info("Starting Google sign-in...");
        final account = await googleSignIn.signIn();

        if (account == null) {
          Logger.info("Google sign-in cancelled by user.");
          return null;
        }

        Logger.info("Google account obtained: ${account.email}");
        final authentication = await account.authentication;
        final idToken = authentication.idToken;

        if (idToken == null || idToken.isEmpty) {
          throw Exception('Google did not return an ID token.');
        }

        final credential = GoogleAuthProvider.credential(idToken: idToken);
        Logger.info("Signing in to Firebase with Google credential");
        userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
      }

      final firebaseUser = userCredential.user;
      if (firebaseUser == null) {
        throw Exception('Firebase user is null');
      }

      final firebaseIdToken = await firebaseUser.getIdToken(true);

      if (firebaseIdToken == null || firebaseIdToken.isEmpty) {
        throw Exception('Firebase did not return an ID token.');
      }

      final email = firebaseUser.email;
      if (requireEmail && (email == null || email.isEmpty)) {
        throw Exception("Google did not provide an email address.");
      }

      return {
        'email': email ?? "",
        'name': firebaseUser.displayName ?? email?.split('@').first ?? "User",
        'social_id': firebaseUser.uid,
        'provider_token': firebaseIdToken,
      };
    } catch (e, stackTrace) {
      Logger.error("Google SignIn error: $e");
      Logger.error(stackTrace.toString());
      rethrow;
    }
  }

  Future<Map<String, String>?> _signInWithFacebook({bool requireEmail = true}) async {
    try {
      UserCredential userCredential;

      if (kIsWeb) {
        final facebookProvider = FacebookAuthProvider();
        facebookProvider.addScope('email');
        facebookProvider.addScope('public_profile');
        userCredential = await FirebaseAuth.instance.signInWithPopup(facebookProvider);
      } else {
        final LoginResult result = await FacebookAuth.instance.login(
          permissions: ['email', 'public_profile'],
        );

        if (result.status != LoginStatus.success) {
          Logger.error("Facebook Login Failed: ${result.status} - ${result.message}");
          return null;
        }

        final token = result.accessToken?.tokenString;
        if (token == null || token.isEmpty) {
          throw Exception("Facebook did not return an access token.");
        }

        final credential = FacebookAuthProvider.credential(token);
        Logger.info("Signing in to Firebase with Facebook credential");
        userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
      }

      final user = userCredential.user;
      if (user == null) {
        throw Exception("Firebase user is null.");
      }

      final firebaseIdToken = await user.getIdToken(true);
      if (firebaseIdToken == null || firebaseIdToken.isEmpty) {
        throw Exception("Firebase ID token is null.");
      }

      String? email = user.email;
      String? name = user.displayName;

      if (email == null || email.isEmpty) {
        for (final profile in user.providerData) {
          if (profile.email != null && profile.email!.isNotEmpty) {
            email = profile.email;
            name ??= profile.displayName;
            break;
          }
        }
      }

      return {
        'email': email ?? "",
        'name': name ?? email?.split('@').first ?? "User",
        'social_id': user.uid,
        'provider_token': firebaseIdToken,
      };
    } catch (e, stackTrace) {
      Logger.error("Facebook SignIn error: $e");
      Logger.error(stackTrace.toString());
      rethrow;
    }
  }
}
