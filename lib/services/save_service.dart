
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/player_model.dart';

class SaveService {
  static const String _playerKey = 'arcane_odyssey_player';

  /// Menyimpan seluruh data pemain ke penyimpanan lokal.
  Future<void> savePlayer(Player player) async {
    final preferences = await SharedPreferences.getInstance();

    final playerJson = jsonEncode(player.toJson());

    await preferences.setString(_playerKey, playerJson);
  }

  /// Memuat data pemain dari penyimpanan lokal.
  /// Mengembalikan null jika belum ada data atau data rusak.
  Future<Player?> loadPlayer() async {
    final preferences = await SharedPreferences.getInstance();

    final savedData = preferences.getString(_playerKey);

    if (savedData == null) {
      return null;
    }

    try {
      final decodedData = jsonDecode(savedData);

      final playerData = Map<String, dynamic>.from(
        decodedData as Map,
      );

      return Player.fromJson(playerData);
    } catch (_) {
      // Hapus data yang rusak agar tidak mengganggu game.
      await preferences.remove(_playerKey);
      return null;
    }
  }

  /// Menghapus data penyimpanan pemain.
  Future<void> clearSave() async {
    final preferences = await SharedPreferences.getInstance();

    await preferences.remove(_playerKey);
  }
}
