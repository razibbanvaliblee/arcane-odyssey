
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

    test('Event tickets, tokens, dan summon berhasil disimpan dan dimuat', () async {
      final player = Player(
        lastActive: DateTime(2026, 12, 20),
        eventTickets: 15,
        eventTokens: const {
          'ancient_gods_01': 120,
          'future_event_01': 35,
        },
        eventSummons: const {
          'ancient_gods_01': 80,
          'future_event_01': 20,
        },
      );

      await saveService.savePlayer(player);

      final loadedPlayer = await saveService.loadPlayer();

      expect(loadedPlayer, isNotNull);
      expect(loadedPlayer!.eventTickets, 15);
      expect(loadedPlayer.eventTokens, {
        'ancient_gods_01': 120,
        'future_event_01': 35,
      });
      expect(loadedPlayer.eventSummons, {
        'ancient_gods_01': 80,
        'future_event_01': 20,
      });
    });

    test('Save lama tanpa data Limited Event tetap kompatibel', () async {
      final preferences = await SharedPreferences.getInstance();

      await preferences.setString(
        'arcane_odyssey_player',
        '{"playerName":"Old Summoner","gold":1500,"essence":50,'
        '"totalSummons":10,"epicPity":5,"legendaryPity":20,'
        '"luckLevel":1,"creatureCollection":{},'
        '"savedLineup":[],"lastActive":"2026-12-17T00:00:00.000",'
        '"regionWins":{},"unlockedRegions":["forest_outskirts"],'
        '"clearedBosses":[]}',
      );

      final loadedPlayer = await saveService.loadPlayer();

      expect(loadedPlayer, isNotNull);
      expect(loadedPlayer!.playerName, 'Old Summoner');
      expect(loadedPlayer.eventTickets, 0);
      expect(loadedPlayer.eventTokens, isEmpty);
      expect(loadedPlayer.eventSummons, isEmpty);
    });

    test('Data Limited Event tidak tercampur antar event', () async {
      final player = Player(
        lastActive: DateTime(2026, 12, 20),
        eventTokens: const {
          'ancient_gods_01': 200,
          'future_event_01': 50,
        },
      );

      await saveService.savePlayer(player);

      final loadedPlayer = await saveService.loadPlayer();

      expect(loadedPlayer, isNotNull);
      expect(loadedPlayer!.eventTokens['ancient_gods_01'], 200);
      expect(loadedPlayer.eventTokens['future_event_01'], 50);
      expect(
        loadedPlayer.eventTokens.containsKey('unknown_event'),
        isFalse,
      );
    });
  });
}
