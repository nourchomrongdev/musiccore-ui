import 'package:frontend/app.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    final authController = Provider.of<AuthController>(context, listen: false);
    final splashTimer = Future.delayed(const Duration(seconds: 2));
    final aboutController = Provider.of<AboutController>(context, listen: false);
    unawaited(aboutController.loadAboutData(forceRefresh: true));

    try {
      await authController.loadToken();
    } catch (e) {
      Logger.error("Error in Splash initialization: $e");
    }

    await splashTimer;

    final routeName = (authController.isAuthenticated || authController.isGuest) 
        ? AppRoutes.home 
        : AppRoutes.login;

    if (!mounted) return;
    Navigator.pushReplacementNamed(context, routeName);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const MusicCoreLogo(
              iconSize: 72,
              fontSize: 36,
              textColor: Colors.white,
            ),
            const SizedBox(height: 36),
            const CircularProgressIndicator(
              color: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }
}