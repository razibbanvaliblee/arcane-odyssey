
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
  late Player initialPlayer;

  final event = LimitedEventData.createAncientGodsEvent(
    startAt: DateTime.utc(2026, 12, 19),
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
      creatureCollection: const {
        'creature_001': 5,
        'creature_002': 2,
      },
      savedLineup: const [
        'creature_001',
        'creature_002',
      ],
      lastActive: DateTime.utc(2026, 12, 19),
      eventTickets: eventTickets,
      eventTokens: eventTokens,
      eventSummons: eventSummons,
    );
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});

    saveService = SaveService(userId: 'game_state_test');

    initialPlayer = createTestPlayer();

    gameState = GameStateService(
      initialPlayer: initialPlayer,
      saveService: saveService,
      limitedSummonService: LimitedSummonService(
        random: Random(42),
      ),
    );
  });

  tearDown(() {
    gameState.dispose();
  });

  group('GameStateService - Limited Event', () {
    test('Membeli tiket mengurangi Gold dan menambah tiket', () async {
      await gameState.purchaseEventTickets(
        event,
        quantity: 2,
      );

      expect(gameState.player.gold, 4900);
      expect(gameState.player.eventTickets, 2);

      final savedPlayer = await saveService.loadPlayer();

      expect(savedPlayer?.gold, 4900);
      expect(savedPlayer?.eventTickets, 2);
    });

    test('Pembelian tiket memanggil notifyListeners', () async {
      var notificationCount = 0;

      gameState.addListener(() {
        notificationCount++;
      });

      await gameState.purchaseEventTickets(
        event,
        quantity: 1,
      );

      expect(notificationCount, 1);
    });

    test('Limited Summon x1 memberikan satu creature dan token',
        () async {
      gameState = GameStateService(
        initialPlayer: createTestPlayer(eventTickets: 1),
        saveService: saveService,
        limitedSummonService: LimitedSummonService(
          random: Random(42),
        ),
      );

      final result = await gameState.limitedSummon(
        event,
        quantity: 1,
      );

      expect(result.creatures.length, 1);
      expect(result.tokensGained, 1);

      expect(gameState.player.eventTickets, 0);
      expect(gameState.player.eventTokens[event.id], 1);
      expect(gameState.player.eventSummons[event.id], 1);

      final savedPlayer = await saveService.loadPlayer();

      expect(savedPlayer?.eventTickets, 0);
      expect(savedPlayer?.eventTokens[event.id], 1);
      expect(savedPlayer?.eventSummons[event.id], 1);
    });

    test('Limited Summon x10 memberikan sepuluh creature dan token',
        () async {
      gameState = GameStateService(
        initialPlayer: createTestPlayer(eventTickets: 10),
        saveService: saveService,
        limitedSummonService: LimitedSummonService(
          random: Random(42),
        ),
      );

      final result = await gameState.limitedSummon(
        event,
        quantity: 10,
      );

      expect(result.creatures.length, 10);
      expect(result.tokensGained, 10);

      expect(gameState.player.eventTickets, 0);
      expect(gameState.player.eventTokens[event.id], 10);
      expect(gameState.player.eventSummons[event.id], 10);

      final savedPlayer = await saveService.loadPlayer();

      expect(savedPlayer?.eventTokens[event.id], 10);
      expect(savedPlayer?.eventSummons[event.id], 10);
    });

    test('Limited Summon memperbarui Creature Collection', () async {
      gameState = GameStateService(
        initialPlayer: createTestPlayer(eventTickets: 1),
        saveService: saveService,
        limitedSummonService: LimitedSummonService(
          random: Random(42),
        ),
      );

      final result = await gameState.limitedSummon(
        event,
        quantity: 1,
      );

      final creatureId = result.creatures.first.id;

      expect(
        gameState.player.creatureCollection[creatureId],
        1,
      );

      final savedPlayer = await saveService.loadPlayer();

      expect(
        savedPlayer?.creatureCollection[creatureId],
        1,
      );
    });

    test('Limited Summon tidak mengubah Normal Summon pity',
        () async {
      gameState = GameStateService(
        initialPlayer: createTestPlayer(eventTickets: 1),
        saveService: saveService,
        limitedSummonService: LimitedSummonService(
          random: Random(42),
        ),
      );

      final originalEpicPity = gameState.player.epicPity;
      final originalLegendaryPity = gameState.player.legendaryPity;
      final originalTotalSummons = gameState.player.totalSummons;

      await gameState.limitedSummon(
        event,
        quantity: 1,
      );

      expect(gameState.player.epicPity, originalEpicPity);
      expect(
        gameState.player.legendaryPity,
        originalLegendaryPity,
      );
      expect(
        gameState.player.totalSummons,
        originalTotalSummons,
      );
    });

    test('Limited Summon memanggil notifyListeners', () async {
      gameState = GameStateService(
        initialPlayer: createTestPlayer(eventTickets: 1),
        saveService: saveService,
        limitedSummonService: LimitedSummonService(
          random: Random(42),
        ),
      );

      var notificationCount = 0;

      gameState.addListener(() {
        notificationCount++;
      });

      await gameState.limitedSummon(
        event,
        quantity: 1,
      );

      expect(notificationCount, 1);
    });

    test('Pembelian tiket gagal tidak mengubah state pemain',
        () async {
      final originalGold = gameState.player.gold;
      final originalTickets = gameState.player.eventTickets;

      var notificationCount = 0;

      gameState.addListener(() {
        notificationCount++;
      });

      await expectLater(
        gameState.purchaseEventTickets(
          event,
          quantity: 200,
        ),
        throwsA(isA<StateError>()),
      );

      expect(gameState.player.gold, originalGold);
      expect(gameState.player.eventTickets, originalTickets);
      expect(notificationCount, 0);
    });

    test('Summon tanpa tiket gagal dan tidak mengubah state',
        () async {
      final originalGold = gameState.player.gold;
      final originalCollection = Map<String, int>.from(
        gameState.player.creatureCollection,
      );

      var notificationCount = 0;

      gameState.addListener(() {
        notificationCount++;
      });

      await expectLater(
        gameState.limitedSummon(
          event,
          quantity: 1,
        ),
        throwsA(isA<StateError>()),
      );

      expect(gameState.player.gold, originalGold);
      expect(
        gameState.player.creatureCollection,
        originalCollection,
      );
      expect(gameState.player.eventTickets, 0);
      expect(notificationCount, 0);
    });

    test('Exchange Shop berhasil menukar 200 Token dengan Aurelthar',
        () async {
      gameState = GameStateService(
        initialPlayer: createTestPlayer(
          eventTokens: {event.id: 200},
        ),
        saveService: saveService,
      );

      await gameState.exchangeEventReward(
        event,
        'ancient_gods_001',
      );

      expect(
        gameState.player.eventTokens[event.id],
        0,
      );

      expect(
        gameState.player.creatureCollection['ancient_gods_001'],
        1,
      );

      final savedPlayer = await saveService.loadPlayer();

      expect(savedPlayer?.eventTokens[event.id], 0);
      expect(
        savedPlayer?.creatureCollection['ancient_gods_001'],
        1,
      );
    });

    test('Exchange Shop memanggil notifyListeners', () async {
      gameState = GameStateService(
        initialPlayer: createTestPlayer(
          eventTokens: {event.id: 200},
        ),
        saveService: saveService,
      );

      var notificationCount = 0;

      gameState.addListener(() {
        notificationCount++;
      });

      await gameState.exchangeEventReward(
        event,
        'ancient_gods_001',
      );

      expect(notificationCount, 1);
    });

    test('Exchange gagal jika Event Token tidak mencukupi',
        () async {
      gameState = GameStateService(
        initialPlayer: createTestPlayer(
          eventTokens: {event.id: 199},
        ),
        saveService: saveService,
      );

      var notificationCount = 0;

      gameState.addListener(() {
        notificationCount++;
      });

      await expectLater(
        gameState.exchangeEventReward(
          event,
          'ancient_gods_001',
        ),
        throwsA(isA<StateError>()),
      );

      expect(gameState.player.eventTokens[event.id], 199);
      expect(
        gameState.player.creatureCollection['ancient_gods_001'],
        isNull,
      );
      expect(notificationCount, 0);
    });

    test('Exchange gagal jika event sudah berakhir', () async {
      final endedEvent =
          LimitedEventData.createAncientGodsEvent(
        startAt: DateTime.utc(2026, 12, 1),
      );

      gameState = GameStateService(
        initialPlayer: createTestPlayer(
          eventTokens: {endedEvent.id: 500},
        ),
        saveService: saveService,
      );

      await expectLater(
        gameState.exchangeEventReward(
          endedEvent,
          'ancient_gods_001',
        ),
        throwsA(isA<StateError>()),
      );

      expect(
        gameState.player.eventTokens[endedEvent.id],
        500,
      );

      expect(
        gameState.player.creatureCollection['ancient_gods_001'],
        isNull,
      );
    });

    test('Creature yang tidak tersedia di Exchange Shop ditolak',
        () async {
      gameState = GameStateService(
        initialPlayer: createTestPlayer(
          eventTokens: {event.id: 500},
        ),
        saveService: saveService,
      );

      await expectLater(
        gameState.exchangeEventReward(
          event,
          'ancient_gods_002',
        ),
        throwsA(isA<StateError>()),
      );

      expect(gameState.player.eventTokens[event.id], 500);
      expect(
        gameState.player.creatureCollection['ancient_gods_002'],
        isNull,
      );
    });

    test('Exchange kedua membutuhkan token tambahan', () async {
      gameState = GameStateService(
        initialPlayer: createTestPlayer(
          eventTokens: {event.id: 400},
        ),
        saveService: saveService,
      );

      await gameState.exchangeEventReward(
        event,
        'ancient_gods_001',
      );

      expect(gameState.player.eventTokens[event.id], 200);
      expect(
        gameState.player.creatureCollection['ancient_gods_001'],
        1,
      );

      await gameState.exchangeEventReward(
        event,
        'ancient_gods_001',
      );

      expect(gameState.player.eventTokens[event.id], 0);
      expect(
        gameState.player.creatureCollection['ancient_gods_001'],
        2,
      );
    });

  });
}
