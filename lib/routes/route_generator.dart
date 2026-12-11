import 'package:frontend/app.dart';

class RouteGenerator {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return MaterialPageRoute(
          builder: (_) => const SplashScreen(),
        );

      case AppRoutes.login:
        return MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        );

      case AppRoutes.register:
        return MaterialPageRoute(
          builder: (_) => const RegisterScreen(),
        );

      case AppRoutes.username:
        return MaterialPageRoute(
          builder: (_) => const UsernameScreen(),
        );

      case AppRoutes.forgetPassword:
        return MaterialPageRoute(
          builder: (_) => const ForgetPasswordScreen(),
        );

      case AppRoutes.verifyCode:
        return MaterialPageRoute(
          builder: (_) => const VerifyCodeScreen(),
        );

      case AppRoutes.resetPassword:
        return MaterialPageRoute(
          builder: (_) => const ResetPasswordScreen(),
        );

      case AppRoutes.home:
        return MaterialPageRoute(
          builder: (_) => const HomeScreen(),
        );

      case AppRoutes.upload:
        return MaterialPageRoute(
          builder: (_) => const UploadScreen(),
        );

      case AppRoutes.uploadForm:
        return MaterialPageRoute(
          builder: (_) => const UploadFormScreen(),
          settings: settings,
        );

      case AppRoutes.showAll:
        return MaterialPageRoute(
          builder: (_) => const ShowAllScreen(),
        );

      case AppRoutes.albums:
        return MaterialPageRoute(
          builder: (_) => const AlbumScreen(),
        );

      case AppRoutes.albumForm:
        return MaterialPageRoute(
          builder: (_) => const AlbumFormScreen(),
          settings: settings,
        );

      case AppRoutes.albumDetails:
        return MaterialPageRoute(
          builder: (_) => const AlbumDetailsScreen(),
          settings: settings,
        );

      case AppRoutes.stationDetails:
        final station = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => StationDetailsScreen(station: station),
        );

      case AppRoutes.artistDetails:
        final artist = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => ArtistDetailsScreen(artist: artist),
        );

      case AppRoutes.genres:
        return MaterialPageRoute(
          builder: (_) => const GenresScreen(),
        );

      case AppRoutes.discovery:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => DiscoveryScreen(
            type: args['type'] as DiscoveryType,
            title: args['title'] as String,
          ),
        );

      case AppRoutes.search:
        return MaterialPageRoute(
          builder: (_) => const SearchScreen(),
        );

      case AppRoutes.player:
        return MaterialPageRoute(
          builder: (_) => const PlayerScreen(),
          settings: settings,
        );

      case AppRoutes.profile:
        return MaterialPageRoute(
          builder: (_) => const ProfileScreen(),
        );

      case AppRoutes.editProfile:
        return MaterialPageRoute(
          builder: (_) => const EditProfileScreen(),
        );

      case AppRoutes.settings:
        return MaterialPageRoute(
          builder: (_) => const SettingsScreen(),
        );

      case AppRoutes.aboutUs:
        return MaterialPageRoute(
          builder: (_) => const AboutUsScreen(),
        );


      case AppRoutes.security:
        return MaterialPageRoute(
          builder: (_) => const SecurityScreen(),
        );

      case AppRoutes.updatePassword:
        return MaterialPageRoute(
          builder: (_) => const UpdatePasswordScreen(),
        );

      case AppRoutes.connectedSocials:
        return MaterialPageRoute(
          builder: (_) => const ConnectedSocialsScreen(),
        );

      case AppRoutes.accountSecurity:
        return MaterialPageRoute(
          builder: (_) => const AccountSecurityScreen(),
        );

      case AppRoutes.recent:
        return MaterialPageRoute(
          builder: (_) => const RecentScreen(),
        );

      default:
        final sharedTrackMatch = RegExp(r'^/track/([0-9]+)$').firstMatch(
          settings.name ?? '',
        );
        if (sharedTrackMatch != null) {
          return MaterialPageRoute(
            builder: (_) => SharedTrackScreen(trackId: sharedTrackMatch.group(1)!),
            settings: settings,
          );
        }
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(
              child: Text('Page Not Found'),
            ),
          ),
        );
    }
  }
}