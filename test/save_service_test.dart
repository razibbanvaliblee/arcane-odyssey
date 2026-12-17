
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:arcane_odyssey/models/player_model.dart';
import 'package:arcane_odyssey/services/save_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SaveService saveService;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    saveService = SaveService();
  });

  group('Save Service Tests', () {
    test('Data pemain berhasil disimpan', () async {
      final player = Player(
        playerName: 'Test Summoner',
        gold: 2500,
        essence: 100,
        totalSummons: 25,
        epicPity: 10,
        legendaryPity: 50,
        luckLevel: 2,
        creatureCollection: const {
          'creature_001': 3,
          'creature_002': 1,
        },
        lastActive: DateTime(2026, 12, 17),
      );

      await saveService.savePlayer(player);

      final preferences = await SharedPreferences.getInstance();

      expect(
        preferences.containsKey('arcane_odyssey_player'),
        isTrue,
      );
    });

    test('Data pemain berhasil dimuat kembali', () async {
      final player = Player(
        playerName: 'Test Summoner',
        gold: 2500,
        essence: 100,
        totalSummons: 25,
        epicPity: 10,
        legendaryPity: 50,
        luckLevel: 2,
        creatureCollection: const {
          'creature_001': 3,
        },
        lastActive: DateTime(2026, 12, 17),
      );

      await saveService.savePlayer(player);

      final loadedPlayer = await saveService.loadPlayer();

      expect(loadedPlayer, isNotNull);
      expect(loadedPlayer!.playerName, player.playerName);
      expect(loadedPlayer.gold, player.gold);
      expect(loadedPlayer.essence, player.essence);
      expect(loadedPlayer.totalSummons, player.totalSummons);
      expect(loadedPlayer.epicPity, player.epicPity);
      expect(loadedPlayer.legendaryPity, player.legendaryPity);
      expect(loadedPlayer.luckLevel, player.luckLevel);
      expect(
        loadedPlayer.creatureCollection,
        player.creatureCollection,
      );
      expect(loadedPlayer.lastActive, player.lastActive);
    });

    test('Mengembalikan null jika belum ada data', () async {
      final loadedPlayer = await saveService.loadPlayer();

      expect(loadedPlayer, isNull);
    });

    test('Data pemain berhasil dihapus', () async {
      final player = Player(
        lastActive: DateTime(2026, 12, 17),
      );

      await saveService.savePlayer(player);
      await saveService.clearSave();

      final loadedPlayer = await saveService.loadPlayer();

      expect(loadedPlayer, isNull);
    });

    test('Data rusak ditangani tanpa menyebabkan crash', () async {
      final preferences = await SharedPreferences.getInstance();

      await preferences.setString(
        'arcane_odyssey_player',
        'data_rusak',
      );

      final loadedPlayer = await saveService.loadPlayer();

      expect(loadedPlayer, isNull);
    });
  });
}
