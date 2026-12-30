import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:arcane_odyssey/models/player_model.dart';
import 'package:arcane_odyssey/services/save_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final testDate = DateTime(2026, 12, 19);

  Player createTestPlayer({String name = 'Test Summoner', int gold = 5000}) {
    return Player(
      playerName: name,
      gold: gold,
      essence: 250,
      totalSummons: 50,
      epicPity: 10,
      legendaryPity: 20,
      luckLevel: 3,
      creatureCollection: const {'creature_001': 5, 'creature_002': 2},
      savedLineup: const ['creature_001', 'creature_002'],
      lastActive: testDate,
    );
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('SaveService', () {
    test('Save dan load player berhasil', () async {
      final saveService = SaveService();
      final player = createTestPlayer();

      await saveService.savePlayer(player);

      final loadedPlayer = await saveService.loadPlayer();

      expect(loadedPlayer?.playerName, 'Test Summoner');
      expect(loadedPlayer?.gold, 5000);
      expect(loadedPlayer?.essence, 250);
      expect(loadedPlayer?.creatureCollection['creature_001'], 5);
      expect(loadedPlayer?.savedLineup.length, 2);
    });
    test('Level creature dan EXP tersimpan setelah save dan load', () async {
      final saveService = SaveService();

      final player = createTestPlayer().copyWith(
        gold: 950000,
        essence: 9500,
        creatureLevels: const {'creature_001': 250, 'creature_002': 201},
        creatureExp: const {'creature_001': 0, 'creature_002': 125},
      );

      await saveService.savePlayer(player);

      final loadedPlayer = await saveService.loadPlayer();

      expect(loadedPlayer?.creatureLevels['creature_001'], 250);
      expect(loadedPlayer?.creatureLevels['creature_002'], 201);
      expect(loadedPlayer?.creatureExp['creature_001'], 0);
      expect(loadedPlayer?.creatureExp['creature_002'], 125);
      expect(loadedPlayer?.gold, 950000);
      expect(loadedPlayer?.essence, 9500);
    });
    test('Setiap akun memiliki save terpisah', () async {
      final accountOne = SaveService(userId: 'user_001');
      final accountTwo = SaveService(userId: 'user_002');

      await accountOne.savePlayer(
        createTestPlayer(name: 'Player One', gold: 5000),
      );

      await accountTwo.savePlayer(
        createTestPlayer(name: 'Player Two', gold: 2000),
      );

      final playerOne = await accountOne.loadPlayer();
      final playerTwo = await accountTwo.loadPlayer();

      expect(playerOne?.playerName, 'Player One');
      expect(playerOne?.gold, 5000);

      expect(playerTwo?.playerName, 'Player Two');
      expect(playerTwo?.gold, 2000);
    });

    test('Save lama berhasil dimigrasikan ke akun baru', () async {
      final legacyService = SaveService();
      final legacyPlayer = createTestPlayer();

      await legacyService.savePlayer(legacyPlayer);

      final accountService = SaveService(userId: 'user_001');

      final migrated = await accountService.migrateLegacySave();
      final loadedPlayer = await accountService.loadPlayer();

      expect(migrated, isTrue);
      expect(loadedPlayer?.gold, 5000);
      expect(loadedPlayer?.essence, 250);
      expect(loadedPlayer?.savedLineup.length, 2);

      // Save lama tetap tersedia.
      expect(await legacyService.loadPlayer(), isNotNull);
    });

    test('Save lama hanya bisa dimigrasikan ke satu akun', () async {
      final legacyService = SaveService();

      await legacyService.savePlayer(
        createTestPlayer(name: 'Legacy Player', gold: 5000),
      );

      final accountOne = SaveService(userId: 'user_001');
      final accountTwo = SaveService(userId: 'user_002');

      final firstMigration = await accountOne.migrateLegacySave();
      final secondMigration = await accountTwo.migrateLegacySave();

      expect(firstMigration, isTrue);
      expect(secondMigration, isFalse);

      expect((await accountOne.loadPlayer())?.gold, 5000);

      expect(await accountTwo.loadPlayer(), isNull);
    });

    test('Migrasi tidak menimpa save akun yang sudah ada', () async {
      final legacyService = SaveService();

      await legacyService.savePlayer(
        createTestPlayer(name: 'Legacy Player', gold: 5000),
      );

      final accountService = SaveService(userId: 'user_001');

      await accountService.savePlayer(
        createTestPlayer(name: 'New Player', gold: 1000),
      );

      final migrated = await accountService.migrateLegacySave();
      final loadedPlayer = await accountService.loadPlayer();

      expect(migrated, isFalse);
      expect(loadedPlayer?.playerName, 'New Player');
      expect(loadedPlayer?.gold, 1000);
    });

    test('Clear save hanya menghapus save akun tersebut', () async {
      final accountOne = SaveService(userId: 'user_001');
      final accountTwo = SaveService(userId: 'user_002');

      await accountOne.savePlayer(createTestPlayer(name: 'Player One'));
      await accountTwo.savePlayer(createTestPlayer(name: 'Player Two'));

      await accountOne.clearSave();

      expect(await accountOne.loadPlayer(), isNull);
      expect(await accountTwo.loadPlayer(), isNotNull);
    });
  });
}
