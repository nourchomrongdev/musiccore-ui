import 'package:frontend/app.dart';
import 'package:audio_service/audio_service.dart';
import 'package:frontend/services/audio_handler.dart';
import 'package:frontend/utils/api_client.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:dio/dio.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app_links/app_links.dart';

import 'package:flutter/foundation.dart' show kIsWeb;

late MyAudioHandler _audioHandler;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    if (kIsWeb) {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: ApiConfig.firebaseApiKey,
          appId: ApiConfig.firebaseWebAppId,
          messagingSenderId: ApiConfig.firebaseMessagingSenderId,
          projectId: ApiConfig.firebaseProjectId,
          storageBucket: ApiConfig.firebaseStorageBucket,
          authDomain: ApiConfig.firebaseAuthDomain,
        ),
      ).timeout(const Duration(seconds: 10));
    } else {
      await Firebase.initializeApp().timeout(const Duration(seconds: 10));
    }
  } catch (error, stackTrace) {
    Logger.error("Firebase initialization failed: $error\n$stackTrace");
  }
  
  try {
    _audioHandler = await AudioService.init(
      builder: () => MyAudioHandler(),
      config: const AudioServiceConfig(
        androidNotificationChannelId: 'com.example.musicplayer.channel.audio',
        androidNotificationChannelName: 'Music Playback',
        androidNotificationOngoing: true,
        androidStopForegroundOnPause: true,
      ),
    ).timeout(const Duration(seconds: 10));
  } catch (error, stackTrace) {
    Logger.error("Audio service initialization failed: $error\n$stackTrace");
    _audioHandler = MyAudioHandler();
  }

  final authController = AuthController();

  final themeController = ThemeController();
  try {
    await themeController.loadTheme().timeout(const Duration(seconds: 5));
  } catch (error, stackTrace) {
    Logger.error("Theme initialization failed: $error\n$stackTrace");
  }

  Uri? initialLink;
  if (!kIsWeb) {
    try {
      initialLink = await AppLinks().getInitialLink();
    } catch (error, stackTrace) {
      Logger.error("Initial app link lookup failed: $error\n$stackTrace");
    }
  }

  final dio = ApiClient.createDio(token: authController.token);
  
  final languageController = LanguageController(dio: dio);
  final connectivityController = ConnectivityController();

  dio.interceptors.add(InterceptorsWrapper(
      onError: (DioException e, handler) {
        if (e.response?.statusCode == 401) {
          authController.logout();
        }
        return handler.next(e);
      },
    ));

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authController),
        ChangeNotifierProvider.value(value: themeController),
        ChangeNotifierProvider.value(value: languageController),
        ChangeNotifierProvider.value(value: connectivityController),
        ChangeNotifierProxyProvider<AuthController, LoginController>(
          create: (context) => LoginController(authController),
          update: (context, auth, login) => login ?? LoginController(auth),
        ),
        ChangeNotifierProxyProvider<AuthController, SocialAuthController>(
          create: (context) => SocialAuthController(authController),
          update: (context, auth, social) => social ?? SocialAuthController(auth),
        ),
        ChangeNotifierProxyProvider<AuthController, RegisterController>(
          create: (context) => RegisterController(authController),
          update: (context, auth, register) => register ?? RegisterController(auth),
        ),
        ChangeNotifierProxyProvider<AuthController, PasswordController>(
          create: (context) => PasswordController(authController),
          update: (context, auth, password) => password ?? PasswordController(auth),
        ),
        ChangeNotifierProxyProvider<AuthController, HomeController>(
          create: (context) => HomeController(homeService: HomeService(dio: dio)),
          update: (context, auth, home) {
            final h = home ?? HomeController(homeService: HomeService(dio: dio));
            h.updateToken(auth.token);
            return h;
          },
        ),
        ChangeNotifierProvider(create: (_) => UploadController(dio: dio)),
        ChangeNotifierProvider(create: (_) => AboutController(aboutService: AboutService(dio: dio))),
        ChangeNotifierProvider(create: (_) => PlaybackController(_audioHandler)),
      ],
      child: MyApp(initialLink: initialLink),
    ),
  );
}

class MyApp extends StatefulWidget {
  final Uri? initialLink;

  const MyApp({super.key, this.initialLink});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  StreamSubscription<Uri>? _linkSubscription;
  Timer? _initialLinkTimer;
  String? _initialLinkRoute;
  bool _ignoreInitialStreamLink = true;

  @override
  void initState() {
    super.initState();
    _initialLinkRoute = _trackRouteFromUri(widget.initialLink);

    if (!kIsWeb) {
      _linkSubscription = AppLinks().uriLinkStream.listen(
        _handleIncomingLink,
        onError: (Object error) {
          Logger.error("App link stream failed: $error");
        },
      );
      _initialLinkTimer = Timer(const Duration(seconds: 2), () {
        _ignoreInitialStreamLink = false;
      });
    }
  }

  String? _trackRouteFromUri(Uri? uri) {
    if (uri == null) return null;
    if (uri.scheme == 'musicapp' && uri.host == 'track') {
      if (uri.pathSegments.length == 1 &&
          RegExp(r'^[0-9]+$').hasMatch(uri.pathSegments.single)) {
        return '/track/${uri.pathSegments.single}';
      }
      return null;
    }

    final match = RegExp(r'^/track/([0-9]+)$').firstMatch(uri.path);
    return match == null ? null : '/track/${match.group(1)}';
  }

  void _handleIncomingLink(Uri uri) {
    final route = _trackRouteFromUri(uri);
    if (route == null) return;
    if (_ignoreInitialStreamLink && route == _initialLinkRoute) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _navigatorKey.currentState?.pushNamed(route);
    });
  }

  @override
  void dispose() {
    _initialLinkTimer?.cancel();
    _linkSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeController = Provider.of<ThemeController>(context);
    final initialRoute = _trackRouteFromUri(widget.initialLink) ??
        (kIsWeb ? _trackRouteFromUri(Uri.base) : null) ??
        AppRoutes.splash;

    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: themeController.isDarkMode ? Colors.transparent : Colors.black.withValues(alpha: 0.05),
      statusBarIconBrightness: themeController.isDarkMode ? Brightness.light : Brightness.dark,
      systemNavigationBarColor: themeController.isDarkMode ? AppColors.darkBackground : AppColors.lightBackground,
      systemNavigationBarIconBrightness: themeController.isDarkMode ? Brightness.light : Brightness.dark,
    ));

    return MaterialApp(
      navigatorKey: _navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'Music App',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        primaryColor: AppColors.primary,
        scaffoldBackgroundColor: AppColors.lightBackground,
        textTheme: GoogleFonts.kantumruyProTextTheme(ThemeData.light().textTheme),
        colorScheme: ColorScheme.light(
          primary: AppColors.primary,
          secondary: AppColors.secondary,
          surface: AppColors.lightBackground,
          onSurface: AppColors.textPrimary,
          error: AppColors.error,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          titleTextStyle: GoogleFonts.kantumruyPro(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          systemOverlayStyle: SystemUiOverlayStyle(
            statusBarColor: Colors.black.withValues(alpha: 0.05),
            statusBarIconBrightness: Brightness.dark,
            statusBarBrightness: Brightness.light,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.lightSurface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          hintStyle: const TextStyle(color: AppColors.textSecondary),
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        primaryColor: AppColors.primary,
        scaffoldBackgroundColor: AppColors.darkBackground,
        textTheme: GoogleFonts.kantumruyProTextTheme(ThemeData.dark().textTheme),
        colorScheme: ColorScheme.dark(
          primary: AppColors.primary,
          secondary: AppColors.secondary,
          surface: AppColors.darkBackground,
          onSurface: AppColors.lightBackground,
          error: AppColors.error,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          titleTextStyle: GoogleFonts.kantumruyPro(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          systemOverlayStyle: const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.light,
            statusBarBrightness: Brightness.dark,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.darkSurface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          hintStyle: const TextStyle(color: AppColors.textSecondary),
        ),
      ),
      themeMode: themeController.themeMode,
      initialRoute: initialRoute,
      onGenerateInitialRoutes: (routeName) => [
        RouteGenerator.generateRoute(RouteSettings(name: routeName)),
      ],
      onGenerateRoute: RouteGenerator.generateRoute,
    );
  }
}
