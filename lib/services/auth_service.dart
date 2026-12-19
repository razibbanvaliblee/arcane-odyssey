
import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';

class AuthService {
  static const String _usersKey = 'arcane_odyssey_users';
  static const String _currentUserKey = 'arcane_odyssey_current_user';

  static const int _iterations = 120000;

  final Pbkdf2 _pbkdf2 = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: _iterations,
    bits: 256,
  );

  final Random _random = Random.secure();

  List<int> _generateRandomBytes(int length) {
    return List<int>.generate(
      length,
      (_) => _random.nextInt(256),
    );
  }

  Future<String> _hashPassword(
    String password,
    List<int> salt,
  ) async {
    final key = await _pbkdf2.deriveKey(
      secretKey: SecretKey(utf8.encode(password)),
      nonce: salt,
    );

    final bytes = await key.extractBytes();

    return base64Encode(bytes);
  }

  Future<List<UserModel>> _getUsers() async {
    final preferences = await SharedPreferences.getInstance();
    final savedUsers = preferences.getString(_usersKey);

    if (savedUsers == null) {
      return [];
    }

    try {
      final decoded = jsonDecode(savedUsers) as List<dynamic>;

      return decoded
          .map(
            (item) => UserModel.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList();
    } catch (_) {
      throw StateError('Data akun rusak.');
    }
  }

  Future<void> _saveUsers(List<UserModel> users) async {
    final preferences = await SharedPreferences.getInstance();

    final encoded = jsonEncode(
      users.map((user) => user.toJson()).toList(),
    );

    await preferences.setString(_usersKey, encoded);
  }

  Future<UserModel> register({
    required String playerName,
    required String username,
    required String password,
  }) async {
    final cleanName = playerName.trim();
    final cleanUsername = username.trim().toLowerCase();

    if (cleanName.isEmpty ||
        cleanUsername.isEmpty ||
        password.isEmpty) {
      throw ArgumentError('Semua data wajib diisi.');
    }

    if (password.length < 8) {
      throw ArgumentError(
        'Password minimal 8 karakter.',
      );
    }

    final users = await _getUsers();

    final usernameExists = users.any(
      (user) => user.username == cleanUsername,
    );

    if (usernameExists) {
      throw StateError('Username sudah digunakan.');
    }

    final salt = _generateRandomBytes(16);
    final passwordHash = await _hashPassword(password, salt);

    final user = UserModel(
      id: base64UrlEncode(_generateRandomBytes(16)),
      playerName: cleanName,
      username: cleanUsername,
      passwordHash: passwordHash,
      passwordSalt: base64Encode(salt),
      createdAt: DateTime.now(),
    );

    users.add(user);

    await _saveUsers(users);

    return user;
  }

  Future<UserModel> login({
    required String username,
    required String password,
  }) async {
    final cleanUsername = username.trim().toLowerCase();

    final users = await _getUsers();

    UserModel? matchedUser;

    for (final user in users) {
      if (user.username == cleanUsername) {
        matchedUser = user;
        break;
      }
    }

    if (matchedUser == null) {
      throw StateError('Username atau password salah.');
    }

    final salt = base64Decode(matchedUser.passwordSalt);

    final enteredHash = await _hashPassword(
      password,
      salt,
    );

    if (enteredHash != matchedUser.passwordHash) {
      throw StateError('Username atau password salah.');
    }

    final preferences = await SharedPreferences.getInstance();

    await preferences.setString(
      _currentUserKey,
      matchedUser.id,
    );

    return matchedUser;
  }

  Future<UserModel?> getCurrentUser() async {
    final preferences = await SharedPreferences.getInstance();

    final currentUserId = preferences.getString(_currentUserKey);

    if (currentUserId == null) {
      return null;
    }

    final users = await _getUsers();

    for (final user in users) {
      if (user.id == currentUserId) {
        return user;
      }
    }

    return null;
  }

  Future<void> logout() async {
    final preferences = await SharedPreferences.getInstance();

    await preferences.remove(_currentUserKey);
  }
}
