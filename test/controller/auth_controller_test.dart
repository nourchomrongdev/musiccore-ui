import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/controller/auth/auth_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('rejects an authentication response without a backend token', () async {
    final controller = AuthController();

    await expectLater(
      controller.onAuthSuccess({
        'user': {'username': 'listener'},
      }, provider: 'email'),
      throwsA(isA<FormatException>()),
    );

    expect(controller.isAuthenticated, isFalse);
    controller.dispose();
  });

  test('persists a valid backend token and user profile', () async {
    final controller = AuthController();

    await controller.onAuthSuccess({
      'token': 'server-issued-token',
      'user': {'id': 42, 'username': 'listener'},
    }, provider: 'email');

    final preferences = await SharedPreferences.getInstance();
    expect(controller.isAuthenticated, isTrue);
    expect(preferences.getString('auth_token'), 'server-issued-token');
    expect(preferences.getInt('user_id'), 42);
    controller.dispose();
  });
}
