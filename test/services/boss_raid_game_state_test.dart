import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:arcane_odyssey/models/player_model.dart';
import 'package:arcane_odyssey/services/game_state_service.dart';
import 'package:arcane_odyssey/services/save_service.dart';
import 'package:arcane_odyssey/services/boss_raid_progress_service.dart';
import 'package:arcane_odyssey/services/creature_progression_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SaveService saveService;
  late GameStateService gameState;

  const creatureIds = [
    'creature_001',
    'creature_002',
    'creature_003',
    'creature_004',
  ];

  Player createTestPlayer({
    bool bossRaidUnlocked = false,
    int highestCleared = 0,
  }) {
    return Player(
      playerName: 'Boss Raid Tester',
      gold: 5000,
      essence: 250,
      lastActive: DateTime.now(),
      creatureCollection: const {
        'creature_001': 1,
        'creature_002': 1,
        'creature_003': 1,
        'creature_004': 1,
      },
      clearedBosses: bossRaidUnlocked
          ? [BossRaidProgressService.unlockBossId]
          : [],
      highestBossRaidLevelCleared: highestCleared,
    );
  }

  void createGameState({
    bool bossRaidUnlocked = false,
    int highestCleared = 0,
  }) {
    gameState = GameStateService(
      initialPlayer: createTestPlayer(
        bossRaidUnlocked: bossRaidUnlocked,
        highestCleared: highestCleared,
      ),
      saveService: saveService,
    );
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});

    saveService = SaveService(userId: 'boss_raid_game_state_test');

    createGameState();
  });

  tearDown(() {
    gameState.dispose();
  });

  group('GameStateService - Boss Raid', () {
    test('Boss Raid terkunci sebelum Sylvarion dikalahkan', () {
      expect(gameState.isBossRaidUnlocked, isFalse);
      expect(gameState.nextBossRaidLevel, isNull);
      expect(gameState.getBossRaidLevel(1), isNull);
    });

    test('Boss Raid terbuka setelah Sylvarion dikalahkan', () {
      gameState.dispose();

      createGameState(bossRaidUnlocked: true);

      expect(gameState.isBossRaidUnlocked, isTrue);
      expect(gameState.nextBossRaidLevel, 1);
      expect(gameState.isBossRaidLevelUnlocked(1), isTrue);
      expect(gameState.getBossRaidLevel(1), isNotNull);
    });

    test('Level 2 terkunci sebelum Level 1 selesai', () {
      gameState.dispose();

      createGameState(bossRaidUnlocked: true);

      expect(gameState.isBossRaidLevelUnlocked(1), isTrue);
      expect(gameState.isBossRaidLevelUnlocked(2), isFalse);
      expect(gameState.getBossRaidLevel(2), isNull);
    });

    test(
      'First Clear Level 1 memberikan reward dan mencatat progress',
      () async {
        gameState.dispose();

        createGameState(bossRaidUnlocked: true);

        final originalGold = gameState.player.gold;
        final originalEssence = gameState.player.essence;

        final reward = await gameState.claimBossRaidReward(
          battleId: 'raid_level_1_first',
          raidLevel: 1,
          creatureIds: creatureIds,
        );

        expect(reward, isNotNull);
        expect(reward!.gold, 2250);
        expect(reward.essence, 750);
        expect(reward.creatureExp, 225);

        expect(gameState.player.gold, originalGold + 2250);
        expect(gameState.player.essence, originalEssence + 750);

        expect(gameState.highestBossRaidLevelCleared, 1);
        expect(gameState.bossRaidClearedLevelCount, 1);
        expect(gameState.nextBossRaidLevel, 2);

        expect(gameState.isBossRaidLevelCleared(1), isTrue);
        expect(gameState.isBossRaidLevelUnlocked(2), isTrue);
      },
    );

    test('First Clear memberikan EXP kepada keempat creature', () async {
      gameState.dispose();

      createGameState(bossRaidUnlocked: true);

      await gameState.claimBossRaidReward(
        battleId: 'raid_exp_test',
        raidLevel: 1,
        creatureIds: creatureIds,
      );

      final expected = CreatureProgressionService.addExp(
        currentLevel: 1,
        currentExp: 0,
        gainedExp: 225,
      );

      for (final creatureId in creatureIds) {
        expect(gameState.player.creatureLevels[creatureId], expected.level);

        expect(gameState.player.creatureExp[creatureId], expected.exp);
      }
    });

    test('Repeat Clear memberikan reward normal', () async {
      gameState.dispose();

      createGameState(bossRaidUnlocked: true, highestCleared: 1);

      final originalGold = gameState.player.gold;
      final originalEssence = gameState.player.essence;

      final reward = await gameState.claimBossRaidReward(
        battleId: 'raid_level_1_repeat',
        raidLevel: 1,
        creatureIds: creatureIds,
      );

      expect(reward, isNotNull);
      expect(reward!.gold, 1500);
      expect(reward.essence, 500);
      expect(reward.creatureExp, 150);

      expect(gameState.player.gold, originalGold + 1500);
      expect(gameState.player.essence, originalEssence + 500);

      expect(gameState.highestBossRaidLevelCleared, 1);
      expect(gameState.nextBossRaidLevel, 2);
    });

    test('Klaim reward dua kali dengan battle ID sama ditolak', () async {
      gameState.dispose();

      createGameState(bossRaidUnlocked: true);

      final firstReward = await gameState.claimBossRaidReward(
        battleId: 'raid_duplicate_test',
        raidLevel: 1,
        creatureIds: creatureIds,
      );

      final goldAfterFirstClaim = gameState.player.gold;
      final essenceAfterFirstClaim = gameState.player.essence;

      final secondReward = await gameState.claimBossRaidReward(
        battleId: 'raid_duplicate_test',
        raidLevel: 1,
        creatureIds: creatureIds,
      );

      expect(firstReward, isNotNull);
      expect(secondReward, isNull);

      expect(gameState.player.gold, goldAfterFirstClaim);
      expect(gameState.player.essence, essenceAfterFirstClaim);
    });

    test('Level yang terkunci tidak dapat memberikan reward', () async {
      gameState.dispose();

      createGameState(bossRaidUnlocked: true);

      final originalGold = gameState.player.gold;
      final originalEssence = gameState.player.essence;

      final reward = await gameState.claimBossRaidReward(
        battleId: 'raid_locked_level',
        raidLevel: 2,
        creatureIds: creatureIds,
      );

      expect(reward, isNull);
      expect(gameState.player.gold, originalGold);
      expect(gameState.player.essence, originalEssence);
      expect(gameState.highestBossRaidLevelCleared, 0);
    });

    test('Tim tidak valid tidak dapat mengklaim reward', () async {
      gameState.dispose();

      createGameState(bossRaidUnlocked: true);

      final reward = await gameState.claimBossRaidReward(
        battleId: 'raid_invalid_team',
        raidLevel: 1,
        creatureIds: const ['creature_001', 'creature_002', 'creature_003'],
      );

      expect(reward, isNull);
      expect(gameState.highestBossRaidLevelCleared, 0);
    });

    test('Progress Boss Raid tersimpan ke SaveService', () async {
      gameState.dispose();

      createGameState(bossRaidUnlocked: true);

      await gameState.claimBossRaidReward(
        battleId: 'raid_save_test',
        raidLevel: 1,
        creatureIds: creatureIds,
      );

      final savedPlayer = await saveService.loadPlayer();

      expect(savedPlayer, isNotNull);
      expect(savedPlayer!.highestBossRaidLevelCleared, 1);
      expect(savedPlayer.gold, 7250);
      expect(savedPlayer.essence, 1000);
    });

    test('Klaim reward memanggil notifyListeners', () async {
      gameState.dispose();

      createGameState(bossRaidUnlocked: true);

      var notificationCount = 0;

      gameState.addListener(() {
        notificationCount++;
      });

      await gameState.claimBossRaidReward(
        battleId: 'raid_notification_test',
        raidLevel: 1,
        creatureIds: creatureIds,
      );

      expect(notificationCount, 1);
    });
  });
}
