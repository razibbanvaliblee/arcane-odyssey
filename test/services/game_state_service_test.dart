import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:arcane_odyssey/models/player_model.dart';
import 'package:arcane_odyssey/data/limited_event_data.dart';
import 'package:arcane_odyssey/services/game_state_service.dart';
import 'package:arcane_odyssey/services/save_service.dart';
import 'package:arcane_odyssey/services/limited_summon_service.dart';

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

  setUp(() async {
    SharedPreferences.setMockInitialValues({});

    saveService = SaveService(userId: 'game_state_test');

    createGameState();
  });

  tearDown(() {
    gameState.dispose();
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
