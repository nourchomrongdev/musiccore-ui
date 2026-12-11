import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'login stays within narrow, tablet, desktop and landscape sizes',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final authController = AuthController();
      final loginController = LoginController(authController);
      final socialAuthController = SocialAuthController(authController);
      final themeController = ThemeController();
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: options.path.contains('/languages')
                    ? <dynamic>[]
                    : <String, dynamic>{},
              ),
            );
          },
        ),
      );
      final languageController = LanguageController(dio: dio);

      addTearDown(() {
        authController.dispose();
        loginController.dispose();
        socialAuthController.dispose();
        themeController.dispose();
        languageController.dispose();
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      for (final size in [
        const Size(320, 568),
        const Size(375, 812),
        const Size(768, 1024),
        const Size(1280, 720),
        const Size(1365, 768),
        const Size(568, 320),
      ]) {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider<AuthController>.value(
                value: authController,
              ),
              ChangeNotifierProvider<LoginController>.value(
                value: loginController,
              ),
              ChangeNotifierProvider<SocialAuthController>.value(
                value: socialAuthController,
              ),
              ChangeNotifierProvider<ThemeController>.value(
                value: themeController,
              ),
              ChangeNotifierProvider<LanguageController>.value(
                value: languageController,
              ),
            ],
            child: const MaterialApp(home: LoginScreen()),
          ),
        );
        await tester.pumpAndSettle();

        final cardRect = tester.getRect(find.byType(Card).first);
        expect(cardRect.left, greaterThanOrEqualTo(0), reason: 'size: $size');
        expect(
          cardRect.right,
          lessThanOrEqualTo(size.width),
          reason: 'size: $size',
        );
        expect(cardRect.width, lessThanOrEqualTo(460), reason: 'size: $size');
        if (size.width >= 1000) {
          expect(find.text('Find the music\nthat moves you.'), findsOneWidget);
          expect(
            cardRect.left,
            greaterThan(size.width / 2),
            reason: 'size: $size',
          );
          expect(cardRect.height, lessThan(size.height), reason: 'size: $size');
        } else {
          expect(find.text('Find the music\nthat moves you.'), findsNothing);
        }
        expect(find.text('Sign In'), findsOneWidget);
        expect(tester.takeException(), isNull, reason: 'size: $size');
      }
    },
  );
}
