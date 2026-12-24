import 'package:flutter_test/flutter_test.dart';

import 'package:arcane_odyssey/data/nexus_exchange_data.dart';
import 'package:arcane_odyssey/models/nexus_exchange_model.dart';
import 'package:arcane_odyssey/models/player_model.dart';
import 'package:arcane_odyssey/services/shop_service.dart';

void main() {
  late ShopService shopService;
  late Player player;

  setUp(() {
    shopService = ShopService();

    player = Player(
      lastActive: DateTime(2026, 12, 24),
      gold: 1000,
      nexusTokens: 5000,
    );
  });

  group('Shattered Nexus Exchange', () {
    test('katalog memiliki tiga creature resmi', () {
      expect(NexusExchangeData.rewards.length, 3);

      expect(
        NexusExchangeData.rewards.map((reward) => reward.creature.id),
        containsAll(['nexus_001', 'nexus_002', 'nexus_003']),
      );
    });

    test('Elyndra berhasil ditukar dengan 2000 Nexus Token', () {
      final reward = NexusExchangeData.rewards.firstWhere(
        (item) => item.creature.id == 'nexus_001',
      );

      final result = shopService.exchangeNexusCreature(player, reward);

      expect(result.nexusTokens, 3000);
      expect(result.creatureCollection['nexus_001'], 1);
      expect(result.gold, 1000);
    });

    test('Vorthak berhasil ditukar dengan 1500 Nexus Token', () {
      final reward = NexusExchangeData.rewards.firstWhere(
        (item) => item.creature.id == 'nexus_002',
      );

      final result = shopService.exchangeNexusCreature(player, reward);

      expect(result.nexusTokens, 3500);
      expect(result.creatureCollection['nexus_002'], 1);
    });

    test('Nyxara berhasil ditukar dengan 1000 Nexus Token', () {
      final reward = NexusExchangeData.rewards.firstWhere(
        (item) => item.creature.id == 'nexus_003',
      );

      final result = shopService.exchangeNexusCreature(player, reward);

      expect(result.nexusTokens, 4000);
      expect(result.creatureCollection['nexus_003'], 1);
    });

    test('semua creature dapat ditukar satu per satu', () {
      var currentPlayer = player;

      for (final reward in NexusExchangeData.rewards) {
        currentPlayer = shopService.exchangeNexusCreature(
          currentPlayer,
          reward,
        );
      }

      expect(currentPlayer.nexusTokens, 500);
      expect(currentPlayer.creatureCollection['nexus_001'], 1);
      expect(currentPlayer.creatureCollection['nexus_002'], 1);
      expect(currentPlayer.creatureCollection['nexus_003'], 1);
    });

    test('menolak transaksi jika Nexus Token tidak cukup', () {
      final poorPlayer = player.copyWith(nexusTokens: 999);

      final reward = NexusExchangeData.rewards.firstWhere(
        (item) => item.creature.id == 'nexus_003',
      );

      expect(
        () => shopService.exchangeNexusCreature(poorPlayer, reward),
        throwsA(isA<StateError>()),
      );
    });

    test('menolak penukaran creature yang sudah dimiliki', () {
      final ownedPlayer = player.copyWith(creatureCollection: {'nexus_001': 1});

      final reward = NexusExchangeData.rewards.firstWhere(
        (item) => item.creature.id == 'nexus_001',
      );

      expect(
        () => shopService.exchangeNexusCreature(ownedPlayer, reward),
        throwsA(isA<StateError>()),
      );
    });

    test('menolak reward dengan harga yang dimanipulasi', () {
      final officialReward = NexusExchangeData.rewards.first;

      final manipulatedReward = NexusExchangeReward(
        creature: officialReward.creature,
        tokenCost: 1,
      );

      expect(
        () => shopService.exchangeNexusCreature(player, manipulatedReward),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('menolak reward creature yang tidak terdaftar', () {
      final officialReward = NexusExchangeData.rewards.first;

      final fakeReward = NexusExchangeReward(
        creature: officialReward.creature.copyWith(id: 'fake_creature'),
        tokenCost: officialReward.tokenCost,
      );

      expect(
        () => shopService.exchangeNexusCreature(player, fakeReward),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('transaksi gagal tidak mengubah data player asli', () {
      final poorPlayer = player.copyWith(nexusTokens: 500);

      final reward = NexusExchangeData.rewards.first;

      expect(
        () => shopService.exchangeNexusCreature(poorPlayer, reward),
        throwsA(isA<StateError>()),
      );

      expect(poorPlayer.nexusTokens, 500);
      expect(poorPlayer.creatureCollection, isEmpty);
    });
  });
}
