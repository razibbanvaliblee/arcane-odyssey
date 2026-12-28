import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/player_model.dart';
import '../data/limited_event_data.dart';

class SaveService {
  static const String _legacyPlayerKey = 'arcane_odyssey_player';
  static const String _playerKeyPrefix = 'arcane_odyssey_player_';
  static const String _legacyMigrationKey = 'arcane_odyssey_legacy_migrated';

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

    final success = await preferences.setString(_playerKey, playerJson);

    if (!success) {
      throw StateError('Gagal menyimpan data pemain.');
    }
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

    final alreadyMigrated = preferences.getBool(_legacyMigrationKey) ?? false;

    if (alreadyMigrated) return false;

    final legacyData = preferences.getString(_legacyPlayerKey);

    if (legacyData == null) return false;

    if (preferences.containsKey(_playerKey)) {
      await preferences.setBool(_legacyMigrationKey, true);
      return false;
    }

    try {
      final decodedData = jsonDecode(legacyData);
      final playerData = Map<String, dynamic>.from(decodedData as Map);

      Player.fromJson(playerData);

      final saved = await preferences.setString(_playerKey, legacyData);

      if (!saved) {
        return false;
      }

      await preferences.setBool(_legacyMigrationKey, true);

      return true;
    } catch (_) {
      await preferences.setBool(_legacyMigrationKey, true);
      return false;
    }
  }

  /// Reset saldo Primordial Token lama dari banner Azariel.
  /// Migrasi hanya dilakukan satu kali untuk setiap save pemain.
  Future<Player?> migrateOldEternalDawnTokens(Player? player) async {
    if (player == null) return null;

    final preferences = await SharedPreferences.getInstance();

    final migrationKey = '${_playerKey}_eternal_dawn_tokens_migrated';

    final alreadyMigrated = preferences.getBool(migrationKey) ?? false;

    if (alreadyMigrated) return player;

    final updatedTokens = Map<String, int>.from(player.eventTokens)
      ..remove(LimitedEventData.eternalDawnId);

    final updatedPlayer = player.copyWith(eventTokens: updatedTokens);

    await savePlayer(updatedPlayer);

    final success = await preferences.setBool(migrationKey, true);

    if (!success) {
      throw StateError('Gagal menyimpan status migrasi Eternal Dawn.');
    }

    return updatedPlayer;
  }

  Future<void> clearSave() async {
    final preferences = await SharedPreferences.getInstance();

    await preferences.remove(_playerKey);
  }
}
