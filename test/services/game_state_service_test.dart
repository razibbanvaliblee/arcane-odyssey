import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:arcane_odyssey/models/player_model.dart';
import 'package:arcane_odyssey/data/limited_event_data.dart';
import 'package:arcane_odyssey/services/game_state_service.dart';
import 'package:arcane_odyssey/services/save_service.dart';
import 'package:arcane_odyssey/services/limited_summon_service.dart';
import 'package:arcane_odyssey/services/battle_reward_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SaveService saveService;
  late GameStateService gameState;

  final event = LimitedEventData.createScpFoundationEvent(
    startAt: DateTime.now().toUtc().subtract(const Duration(minutes: 1)),
  );

  Player createTestPlayer({
    int gold = 5000,
    int eventTickets = 0,
    Map<String, int> eventTokens = const {},
    Map<String, int> eventSummons = const {},
  }) {
    return Player(
      playerName: 'Test Summoner',
      gold: gold,
      essence: 250,
      totalSummons: 50,
      epicPity: 10,
      legendaryPity: 20,
      luckLevel: 3,
      creatureCollection: const {'creature_001': 5, 'creature_002': 2},
      savedLineup: const ['creature_001', 'creature_002'],
      lastActive: DateTime.now(),
      eventTickets: eventTickets,
      eventTokens: eventTokens,
      eventSummons: eventSummons,
    );
  }

  Player createLevelUpgradePlayer({
    int gold = 1000000,
    int essence = 10000,
    int level = 200,
  }) {
    return createTestPlayer().copyWith(
      gold: gold,
      essence: essence,
      creatureLevels: {'creature_001': level},
      creatureExp: {'creature_001': 0},
    );
  }

  void createGameState({
    int gold = 5000,
    int eventTickets = 0,
    Map<String, int> eventTokens = const {},
    Map<String, int> eventSummons = const {},
  }) {
    gameState = GameStateService(
      initialPlayer: createTestPlayer(
        gold: gold,
        eventTickets: eventTickets,
        eventTokens: eventTokens,
        eventSummons: eventSummons,
      ),
      saveService: saveService,
      limitedSummonService: LimitedSummonService(random: Random(42)),
    );
  }

  void createLevelUpgradeGameState({
    int gold = 1000000,
    int essence = 10000,
    int level = 200,
  }) {
    gameState = GameStateService(
      initialPlayer: createLevelUpgradePlayer(
        gold: gold,
        essence: essence,
        level: level,
      ),
      saveService: saveService,
      limitedSummonService: LimitedSummonService(random: Random(42)),
    );
  }

  const region7Team = [
    'creature_001',
    'creature_002',
    'creature_003',
    'creature_004',
  ];

  Player createRegion7Player({
    bool bossUnlocked = false,
    bool bossAlreadyCleared = false,
  }) {
    return createTestPlayer().copyWith(
      creatureCollection: const {
        'creature_001': 5,
        'creature_002': 2,
        'creature_003': 1,
        'creature_004': 1,
      },
      savedLineup: region7Team,
      unlockedRegions: const ['shattered_nexus'],
      regionWins: {'shattered_nexus': bossUnlocked ? 10 : 0},
      clearedBosses: bossAlreadyCleared ? const ['boss_nexus_001'] : const [],
    );
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});

    saveService = SaveService(userId: 'game_state_test');

    createGameState();
  });

  tearDown(() {
    gameState.dispose();
  });
  void createRegion7GameState({
    bool bossUnlocked = false,
    bool bossAlreadyCleared = false,
  }) {
    gameState = GameStateService(
      initialPlayer: createRegion7Player(
        bossUnlocked: bossUnlocked,
        bossAlreadyCleared: bossAlreadyCleared,
      ),
      saveService: saveService,
      battleRewardService: BattleRewardService(random: Random(42)),
    );
  }

  group('GameStateService - Creature Level Upgrade', () {
    test('Level 200 ke 201 membutuhkan 50000 Gold dan 500 Essence', () {
      expect(gameState.getCreatureLevelUpGoldCost(200), 50000);
      expect(gameState.getCreatureLevelUpEssenceCost(200), 500);
    });

    test('Level 250 tidak memiliki biaya upgrade lagi', () {
      expect(gameState.getCreatureLevelUpGoldCost(250), 0);
      expect(gameState.getCreatureLevelUpEssenceCost(250), 0);
    });

    test('Upgrade berhasil menaikkan creature satu level', () async {
      createLevelUpgradeGameState();

      final result = await gameState.upgradeCreatureLevel('creature_001');

      expect(result, isTrue);
      expect(gameState.player.creatureLevels['creature_001'], 201);
      expect(gameState.player.creatureExp['creature_001'], 0);
      expect(gameState.player.gold, 950000);
      expect(gameState.player.essence, 9500);
    });

    test('Upgrade menyimpan level dan resource ke SaveService', () async {
      createLevelUpgradeGameState();

      await gameState.upgradeCreatureLevel('creature_001');

      final savedPlayer = await saveService.loadPlayer();

      expect(savedPlayer?.creatureLevels['creature_001'], 201);
      expect(savedPlayer?.gold, 950000);
      expect(savedPlayer?.essence, 9500);
    });

    test('Upgrade Level 201 ke 202 memakai biaya berikutnya', () async {
      createLevelUpgradeGameState(level: 201);

      final result = await gameState.upgradeCreatureLevel('creature_001');

      expect(result, isTrue);
      expect(gameState.player.creatureLevels['creature_001'], 202);
      expect(gameState.player.gold, 945000);
      expect(gameState.player.essence, 9400);
    });

    test('Upgrade gagal jika Gold tidak mencukupi', () async {
      createLevelUpgradeGameState(gold: 49999);

      final result = await gameState.upgradeCreatureLevel('creature_001');

      expect(result, isFalse);
      expect(gameState.player.creatureLevels['creature_001'], 200);
      expect(gameState.player.gold, 49999);
      expect(gameState.player.essence, 10000);
    });

    test('Upgrade gagal jika Essence tidak mencukupi', () async {
      createLevelUpgradeGameState(essence: 499);

      final result = await gameState.upgradeCreatureLevel('creature_001');

      expect(result, isFalse);
      expect(gameState.player.creatureLevels['creature_001'], 200);
      expect(gameState.player.gold, 1000000);
      expect(gameState.player.essence, 499);
    });

    test('Upgrade gagal jika creature tidak dimiliki', () async {
      createLevelUpgradeGameState();

      final result = await gameState.upgradeCreatureLevel('creature_unknown');

      expect(result, isFalse);
      expect(gameState.player.gold, 1000000);
      expect(gameState.player.essence, 10000);
    });

    test('Creature Level 250 tidak bisa diupgrade lagi', () async {
      createLevelUpgradeGameState(level: 250);

      final result = await gameState.upgradeCreatureLevel('creature_001');

      expect(result, isFalse);
      expect(gameState.player.creatureLevels['creature_001'], 250);
      expect(gameState.player.gold, 1000000);
      expect(gameState.player.essence, 10000);
    });

    test('Upgrade memanggil notifyListeners', () async {
      createLevelUpgradeGameState();

      var notificationCount = 0;

      gameState.addListener(() {
        notificationCount++;
      });

      await gameState.upgradeCreatureLevel('creature_001');

      expect(notificationCount, 1);
    });
  });

  group('GameStateService - SCP Foundation Limited Event', () {
    test('Summon x1 mengurangi 1000 Gold', () async {
      final result = await gameState.limitedSummon(event, quantity: 1);

      expect(gameState.player.gold, 4000);
      expect(result.tokenRewards.length, 1);
      expect(result.tokenRewards.single, inInclusiveRange(1, 10));

      expect(gameState.player.eventTokens[event.id], result.tokensGained);

      expect(gameState.player.eventSummons[event.id], 1);

      final savedPlayer = await saveService.loadPlayer();

      expect(savedPlayer?.gold, 4000);
      expect(savedPlayer?.eventTokens[event.id], result.tokensGained);
      expect(savedPlayer?.eventSummons[event.id], 1);
    });
    group('GameStateService - Shattered Nexus Rewards', () {
      test('Normal Battle memberikan reward dan EXP Region 7', () async {
        createRegion7GameState();

        final initialGold = gameState.player.gold;
        final initialEssence = gameState.player.essence;

        final reward = await gameState.claimNormalBattleReward(
          battleId: 'region7_normal_001',
          regionId: 'shattered_nexus',
          creatureIds: region7Team,
        );

        expect(reward, isNotNull);
        expect(reward!.gold, inInclusiveRange(500, 650));
        expect(reward.essence, inInclusiveRange(12, 16));
        expect(reward.exp, 150);

        expect(gameState.player.gold, initialGold + reward.gold);
        expect(gameState.player.essence, initialEssence + reward.essence);

        for (final creatureId in region7Team) {
          expect(gameState.player.creatureExp[creatureId], 15);
          expect(gameState.player.creatureLevels[creatureId], 10);
        }

        final savedPlayer = await saveService.loadPlayer();

        expect(savedPlayer?.gold, gameState.player.gold);
        expect(savedPlayer?.essence, gameState.player.essence);
        expect(savedPlayer?.creatureExp[region7Team.first], 15);
        expect(savedPlayer?.creatureLevels[region7Team.first], 10);
      });

      test('Normal Battle tidak dapat diklaim dua kali', () async {
        createRegion7GameState();

        final firstReward = await gameState.claimNormalBattleReward(
          battleId: 'region7_duplicate_normal',
          regionId: 'shattered_nexus',
          creatureIds: region7Team,
        );

        final goldAfterFirstClaim = gameState.player.gold;

        final secondReward = await gameState.claimNormalBattleReward(
          battleId: 'region7_duplicate_normal',
          regionId: 'shattered_nexus',
          creatureIds: region7Team,
        );

        expect(firstReward, isNotNull);
        expect(secondReward, isNull);
        expect(gameState.player.gold, goldAfterFirstClaim);
      });

      test(
        'Boss First Clear memberikan reward dan menyimpan progress',
        () async {
          createRegion7GameState(bossUnlocked: true);

          final initialGold = gameState.player.gold;
          final initialEssence = gameState.player.essence;

          final reward = await gameState.claimBossReward(
            battleId: 'region7_boss_first_clear',
            regionId: 'shattered_nexus',
            creatureIds: region7Team,
          );

          expect(reward, isNotNull);
          expect(reward!.gold, 10000);
          expect(reward.essence, 350);
          expect(reward.exp, 750);

          expect(gameState.player.gold, initialGold + 10000);
          expect(gameState.player.essence, initialEssence + 350);

          expect(gameState.player.clearedBosses, contains('boss_nexus_001'));

          expect(gameState.player.unlockedRegions, contains('shattered_nexus'));

          for (final creatureId in region7Team) {
            expect(gameState.player.creatureExp[creatureId], 25);
            expect(gameState.player.creatureLevels[creatureId], 30);
          }

          final savedPlayer = await saveService.loadPlayer();

          expect(savedPlayer?.clearedBosses, contains('boss_nexus_001'));

          expect(savedPlayer?.gold, gameState.player.gold);
          expect(savedPlayer?.essence, gameState.player.essence);
        },
      );

      test('Boss Repeat memberikan reward dalam rentang yang benar', () async {
        createRegion7GameState(bossUnlocked: true, bossAlreadyCleared: true);

        final reward = await gameState.claimBossReward(
          battleId: 'region7_boss_repeat',
          regionId: 'shattered_nexus',
          creatureIds: region7Team,
        );

        expect(reward, isNotNull);
        expect(reward!.gold, inInclusiveRange(4000, 5000));
        expect(reward.essence, inInclusiveRange(120, 150));
        expect(reward.exp, 750);

        expect(
          gameState.player.clearedBosses
              .where((id) => id == 'boss_nexus_001')
              .length,
          1,
        );
      });

      test('Boss Region 7 ditolak jika belum memenuhi 10 kemenangan', () async {
        createRegion7GameState(bossUnlocked: false);

        final reward = await gameState.claimBossReward(
          battleId: 'region7_boss_locked',
          regionId: 'shattered_nexus',
          creatureIds: region7Team,
        );

        expect(reward, isNull);
        expect(gameState.player.clearedBosses, isEmpty);
      });

      test('Normal Battle menolak tim yang tidak valid', () async {
        createRegion7GameState();

        final reward = await gameState.claimNormalBattleReward(
          battleId: 'region7_invalid_team',
          regionId: 'shattered_nexus',
          creatureIds: const ['creature_001', 'creature_002', 'creature_003'],
        );

        expect(reward, isNull);
        expect(gameState.player.gold, 5000);
      });
    });
    test('Summon x10 mengurangi 10000 Gold', () async {
      gameState.dispose();

      createGameState(gold: 15000);

      final result = await gameState.limitedSummon(event, quantity: 10);

      expect(gameState.player.gold, 5000);
      expect(result.tokenRewards.length, 10);

      for (final reward in result.tokenRewards) {
        expect(reward, inInclusiveRange(1, 10));
      }

      expect(result.tokensGained, result.tokenRewards.reduce((a, b) => a + b));

      expect(result.tokensGained, inInclusiveRange(10, 100));

      expect(gameState.player.eventTokens[event.id], result.tokensGained);

      expect(gameState.player.eventSummons[event.id], 10);

      final savedPlayer = await saveService.loadPlayer();

      expect(savedPlayer?.gold, 5000);
      expect(savedPlayer?.eventTokens[event.id], result.tokensGained);
      expect(savedPlayer?.eventSummons[event.id], 10);
    });

    test('Summon tidak memberikan creature atau Essence', () async {
      final originalCollection = Map<String, int>.from(
        gameState.player.creatureCollection,
      );

      final originalEssence = gameState.player.essence;

      final result = await gameState.limitedSummon(event, quantity: 1);

      expect(result.creatures, isEmpty);
      expect(result.essenceGained, 0);

      expect(gameState.player.essence, originalEssence);
      expect(gameState.player.creatureCollection, originalCollection);
    });

    test('Summon tidak mengurangi Event Ticket', () async {
      gameState.dispose();

      createGameState(gold: 5000, eventTickets: 20);

      await gameState.limitedSummon(event, quantity: 1);

      expect(gameState.player.eventTickets, 20);
    });

    test('Summon tidak mengubah Normal Summon pity', () async {
      final originalEpicPity = gameState.player.epicPity;
      final originalLegendaryPity = gameState.player.legendaryPity;
      final originalTotalSummons = gameState.player.totalSummons;

      await gameState.limitedSummon(event, quantity: 1);

      expect(gameState.player.epicPity, originalEpicPity);
      expect(gameState.player.legendaryPity, originalLegendaryPity);
      expect(gameState.player.totalSummons, originalTotalSummons);
    });

    test('Summon memanggil notifyListeners', () async {
      var notificationCount = 0;

      gameState.addListener(() {
        notificationCount++;
      });

      await gameState.limitedSummon(event, quantity: 1);

      expect(notificationCount, 1);
    });

    test('Summon x10 gagal jika Gold tidak mencukupi', () async {
      final originalGold = gameState.player.gold;
      final originalTokens = Map<String, int>.from(
        gameState.player.eventTokens,
      );

      var notificationCount = 0;

      gameState.addListener(() {
        notificationCount++;
      });

      await expectLater(
        gameState.limitedSummon(event, quantity: 10),
        throwsA(isA<StateError>()),
      );

      expect(gameState.player.gold, originalGold);
      expect(gameState.player.eventTokens, originalTokens);
      expect(gameState.player.eventSummons, isEmpty);
      expect(notificationCount, 0);
    });

    test('Summon x1 gagal jika Gold tidak mencukupi', () async {
      gameState.dispose();

      createGameState(gold: 999);

      var notificationCount = 0;

      gameState.addListener(() {
        notificationCount++;
      });

      await expectLater(
        gameState.limitedSummon(event, quantity: 1),
        throwsA(isA<StateError>()),
      );

      expect(gameState.player.gold, 999);
      expect(gameState.player.eventTokens, isEmpty);
      expect(notificationCount, 0);
    });

    test('Exchange Shop berhasil menukar token dengan SCP creature', () async {
      final reward = event.exchangeRewards.first;
      final creature = event.creatures.firstWhere(
        (item) => item.id == reward.creatureId,
      );

      gameState.dispose();

      createGameState(eventTokens: {event.id: reward.tokenCost});

      await gameState.exchangeEventReward(event, creature.id);

      expect(gameState.player.eventTokens[event.id], 0);

      expect(gameState.player.creatureCollection[creature.id], 1);

      final savedPlayer = await saveService.loadPlayer();

      expect(savedPlayer?.eventTokens[event.id], 0);
      expect(savedPlayer?.creatureCollection[creature.id], 1);
    });

    test('Exchange Shop memanggil notifyListeners', () async {
      final reward = event.exchangeRewards.first;

      gameState.dispose();

      createGameState(eventTokens: {event.id: reward.tokenCost});

      var notificationCount = 0;

      gameState.addListener(() {
        notificationCount++;
      });

      await gameState.exchangeEventReward(event, reward.creatureId);

      expect(notificationCount, 1);
    });

    test('Exchange gagal jika Event Token tidak mencukupi', () async {
      final reward = event.exchangeRewards.first;

      gameState.dispose();

      createGameState(eventTokens: {event.id: reward.tokenCost - 1});

      var notificationCount = 0;

      gameState.addListener(() {
        notificationCount++;
      });

      await expectLater(
        gameState.exchangeEventReward(event, reward.creatureId),
        throwsA(isA<StateError>()),
      );

      expect(gameState.player.eventTokens[event.id], reward.tokenCost - 1);

      expect(gameState.player.creatureCollection[reward.creatureId], isNull);

      expect(notificationCount, 0);
    });

    test('Exchange gagal jika event sudah berakhir', () async {
      final endedEvent = LimitedEventData.createScpFoundationEvent(
        startAt: DateTime.now().toUtc().subtract(const Duration(days: 3)),
      );

      final reward = endedEvent.exchangeRewards.first;

      gameState.dispose();

      createGameState(eventTokens: {endedEvent.id: 5000});

      await expectLater(
        gameState.exchangeEventReward(endedEvent, reward.creatureId),
        throwsA(isA<StateError>()),
      );

      expect(gameState.player.eventTokens[endedEvent.id], 5000);

      expect(gameState.player.creatureCollection[reward.creatureId], isNull);
    });

    test('Creature yang tidak tersedia di Exchange Shop ditolak', () async {
      gameState.dispose();

      createGameState(eventTokens: {event.id: 5000});

      await expectLater(
        gameState.exchangeEventReward(event, 'scp_creature_not_available'),
        throwsA(isA<StateError>()),
      );

      expect(gameState.player.eventTokens[event.id], 5000);

      expect(
        gameState.player.creatureCollection['scp_creature_not_available'],
        isNull,
      );
    });

    test('Exchange kedua membutuhkan token tambahan', () async {
      final reward = event.exchangeRewards.first;

      gameState.dispose();

      createGameState(eventTokens: {event.id: reward.tokenCost * 2});

      await gameState.exchangeEventReward(event, reward.creatureId);

      expect(gameState.player.eventTokens[event.id], reward.tokenCost);

      expect(gameState.player.creatureCollection[reward.creatureId], 1);

      await gameState.exchangeEventReward(event, reward.creatureId);

      expect(gameState.player.eventTokens[event.id], 0);

      expect(gameState.player.creatureCollection[reward.creatureId], 2);
    });

    test('Token event lain tidak ikut berubah saat summon', () async {
      gameState.dispose();

      createGameState(
        eventTokens: {'other_event': 75},
        eventSummons: {'other_event': 5},
      );

      final result = await gameState.limitedSummon(event, quantity: 1);

      expect(gameState.player.eventTokens[event.id], result.tokensGained);

      expect(gameState.player.eventTokens['other_event'], 75);

      expect(gameState.player.eventSummons['other_event'], 5);
    });
  });
}
