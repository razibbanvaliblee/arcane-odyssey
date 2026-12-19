
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:arcane_odyssey/services/auth_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AuthService authService;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    authService = AuthService();
  });

  group('AuthService', () {
    test('Register akun baru berhasil', () async {
      final user = await authService.register(
        playerName: 'Test Summoner',
        username: 'summoner01',
        password: 'password123',
      );

      expect(user.playerName, 'Test Summoner');
      expect(user.username, 'summoner01');
      expect(user.passwordHash, isNotEmpty);
      expect(user.passwordSalt, isNotEmpty);
      expect(user.passwordHash, isNot('password123'));
    });

    test('Username yang sama tidak bisa didaftarkan', () async {
      await authService.register(
        playerName: 'Summoner One',
        username: 'summoner01',
        password: 'password123',
      );

      expect(
        () => authService.register(
          playerName: 'Summoner Two',
          username: 'summoner01',
          password: 'password456',
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('Login dengan password benar berhasil', () async {
      await authService.register(
        playerName: 'Test Summoner',
        username: 'summoner01',
        password: 'password123',
      );

      final user = await authService.login(
        username: 'summoner01',
        password: 'password123',
      );

      expect(user.username, 'summoner01');

      final currentUser = await authService.getCurrentUser();

      expect(currentUser?.id, user.id);
    });

    test('Login dengan password salah ditolak', () async {
      await authService.register(
        playerName: 'Test Summoner',
        username: 'summoner01',
        password: 'password123',
      );

      expect(
        () => authService.login(
          username: 'summoner01',
          password: 'wrongpassword',
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('Logout mengakhiri sesi tanpa menghapus akun', () async {
      await authService.register(
        playerName: 'Test Summoner',
        username: 'summoner01',
        password: 'password123',
      );

      await authService.login(
        username: 'summoner01',
        password: 'password123',
      );

      await authService.logout();

      expect(await authService.getCurrentUser(), isNull);
    });
  });
}
