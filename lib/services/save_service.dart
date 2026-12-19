
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/player_model.dart';

class SaveService {
  static const String _legacyPlayerKey = 'arcane_odyssey_player';
  static const String _playerKeyPrefix = 'arcane_odyssey_player_';
  static const String _legacyMigrationKey =
      'arcane_odyssey_legacy_migrated';

  final String? userId;

  SaveService({this.userId});

  String get _playerKey {
    if (userId == null) {
      return _legacyPlayerKey;
    }

    return '$_playerKeyPrefix$userId';
  }

  Future<void> savePlayer(Player player) async {
    final preferences = await SharedPreferences.getInstance();
    final playerJson = jsonEncode(player.toJson());

    await preferences.setString(_playerKey, playerJson);
  }

  Future<Player?> loadPlayer() async {
    final preferences = await SharedPreferences.getInstance();
    final savedData = preferences.getString(_playerKey);

    if (savedData == null) return null;

    try {
      final decodedData = jsonDecode(savedData);
      final playerData = Map<String, dynamic>.from(decodedData as Map);

      return Player.fromJson(playerData);
    } catch (_) {
      await preferences.remove(_playerKey);
      return null;
    }
  }

  Future<bool> hasLegacySave() async {
    final preferences = await SharedPreferences.getInstance();

    return preferences.containsKey(_legacyPlayerKey);
  }

  Future<bool> migrateLegacySave() async {
    if (userId == null) return false;

    final preferences = await SharedPreferences.getInstance();

    // Migrasi hanya boleh dilakukan satu kali.
    final alreadyMigrated =
        preferences.getBool(_legacyMigrationKey) ?? false;

    if (alreadyMigrated) return false;

    final legacyData = preferences.getString(_legacyPlayerKey);

    if (legacyData == null) return false;

    // Jangan menimpa save akun yang sudah tersedia.
    if (preferences.containsKey(_playerKey)) {
      await preferences.setBool(_legacyMigrationKey, true);
      return false;
    }

    try {
      final decodedData = jsonDecode(legacyData);
      final playerData = Map<String, dynamic>.from(decodedData as Map);

      // Pastikan data lama masih valid.
      Player.fromJson(playerData);

      await preferences.setString(_playerKey, legacyData);

      // Tandai migrasi berhasil.
      await preferences.setBool(_legacyMigrationKey, true);

      return true;
    } catch (_) {
      // Jangan mencoba migrasi data rusak berulang kali.
      await preferences.setBool(_legacyMigrationKey, true);
      return false;
    }
  }

  Future<void> clearSave() async {
    final preferences = await SharedPreferences.getInstance();

    await preferences.remove(_playerKey);
  }
}
