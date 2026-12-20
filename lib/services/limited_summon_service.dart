
import 'dart:math';

import '../models/player_model.dart';
import '../models/item_model.dart';
import '../models/rarity_model.dart';
import '../models/limited_event_model.dart';
import '../models/limited_summon_result_model.dart';

import 'player_service.dart';

class LimitedSummonService {
  final Random _random;
  final PlayerService _playerService;

  LimitedSummonService({
    Random? random,
    PlayerService? playerService,
  })  : _random = random ?? Random(),
        _playerService = playerService ?? PlayerService();

  /// Membeli Special Event Summon Ticket menggunakan Gold.
  Player purchaseTickets(
    Player player,
    LimitedEvent event, {
    required int quantity,
    DateTime? now,
  }) {
    _validateActiveEvent(event, now);

    if (quantity <= 0) {
      throw ArgumentError('Jumlah tiket harus lebih dari 0.');
    }

    if (event.ticketGoldCost <= 0) {
      throw StateError('Harga tiket tidak valid.');
    }

    final totalCost = event.ticketGoldCost * quantity;

    if (player.gold < totalCost) {
      throw StateError('Gold tidak mencukupi.');
    }

    final updatedPlayer = _playerService.updateGold(
      player,
      -totalCost,
    );

    return updatedPlayer.copyWith(
      eventTickets: player.eventTickets + quantity,
    );
  }

  /// Melakukan Limited Summon x1 atau x10.
  /// Tidak menggunakan pity Normal Summon maupun Limited Pity.
  LimitedSummonResult summon(
    Player player,
    LimitedEvent event, {
    required int quantity,
    DateTime? now,
  }) {
    _validateActiveEvent(event, now);

    if (quantity != 1 && quantity != 10) {
      throw ArgumentError(
        'Jumlah Limited Summon hanya boleh 1 atau 10.',
      );
    }

    if (player.eventTickets < quantity) {
      throw StateError('Event Ticket tidak mencukupi.');
    }

    _validateEventRng(event);

    var updatedPlayer = player.copyWith(
      eventTickets: player.eventTickets - quantity,
    );

    final results = <Creature>[];
    var essenceGained = 0;

    for (var i = 0; i < quantity; i++) {
      final rarity = _rollRarity(event);

      final availableCreatures = event.creatures
          .where((creature) => creature.rarity == rarity)
          .toList();

      final creature = availableCreatures[
        _random.nextInt(availableCreatures.length)
      ];

      final alreadyOwned =
          (updatedPlayer.creatureCollection[creature.id] ?? 0) > 0;

      updatedPlayer = _playerService.addCreature(
        updatedPlayer,
        creature.id,
      );

      if (alreadyOwned) {
        final essence = creature.rarity.essenceValue;

        updatedPlayer = _playerService.addEssence(
          updatedPlayer,
          essence,
        );

        essenceGained += essence;
      }

      results.add(creature);
    }

    // Setiap summon menghasilkan 1 Event Token.
    final updatedTokens = Map<String, int>.from(
      updatedPlayer.eventTokens,
    );

    updatedTokens[event.id] =
        (updatedTokens[event.id] ?? 0) + quantity;

    // Catat jumlah summon khusus event.
    final updatedSummons = Map<String, int>.from(
      updatedPlayer.eventSummons,
    );

    updatedSummons[event.id] =
        (updatedSummons[event.id] ?? 0) + quantity;

    updatedPlayer = updatedPlayer.copyWith(
      eventTokens: updatedTokens,
      eventSummons: updatedSummons,
    );

    return LimitedSummonResult(
      creatures: results,
      updatedPlayer: updatedPlayer,
      essenceGained: essenceGained,
      tokensGained: quantity,
    );
  }

  /// Menukar Event Token dengan reward dari Exchange Shop.
  Player exchangeReward(
    Player player,
    LimitedEvent event,
    String creatureId, {
    DateTime? now,
  }) {
    _validateActiveEvent(event, now);

    // Pastikan reward memang tersedia di Exchange Shop event ini.
    final reward = event.exchangeRewards.where(
      (item) => item.creatureId == creatureId,
    ).firstOrNull;

    if (reward == null) {
      throw StateError(
        'Creature tersebut tidak tersedia di Exchange Shop.',
      );
    }

    if (reward.tokenCost <= 0) {
      throw StateError('Harga Event Token tidak valid.');
    }

    // Pastikan creature merupakan bagian dari event.
    final creature = event.creatures.where(
      (item) => item.id == creatureId,
    ).firstOrNull;

    if (creature == null) {
      throw StateError(
        'Data creature reward tidak ditemukan.',
      );
    }

    final currentTokens = player.eventTokens[event.id] ?? 0;

    if (currentTokens < reward.tokenCost) {
      throw StateError('Event Token tidak mencukupi.');
    }

    // Potong token khusus event.
    final updatedTokens = Map<String, int>.from(
      player.eventTokens,
    );

    updatedTokens[event.id] =
        currentTokens - reward.tokenCost;

    // Tambahkan creature ke koleksi pemain.
    var updatedPlayer = _playerService.addCreature(
      player,
      creature.id,
    );

    updatedPlayer = updatedPlayer.copyWith(
      eventTokens: updatedTokens,
    );

    return updatedPlayer;
  }

  Rarity _rollRarity(LimitedEvent event) {
    final roll = _random.nextInt(event.totalWeight);
    var cumulativeWeight = 0;

    for (final entry in event.rarityWeights.entries) {
      cumulativeWeight += entry.value;

      if (roll < cumulativeWeight) {
        return entry.key;
      }
    }

    throw StateError('Gagal menentukan rarity Limited Summon.');
  }

  void _validateActiveEvent(
    LimitedEvent event,
    DateTime? now,
  ) {
    final currentTime = (now ?? DateTime.now()).toUtc();

    if (!event.isActive(currentTime)) {
      throw StateError('Limited Event sedang tidak aktif.');
    }
  }

  void _validateEventRng(LimitedEvent event) {
    if (event.creatures.isEmpty || event.totalWeight <= 0) {
      throw StateError('Data Limited Event tidak valid.');
    }

    for (final entry in event.rarityWeights.entries) {
      if (entry.value < 0) {
        throw StateError('Rarity weight tidak boleh negatif.');
      }

      if (entry.value > 0 &&
          !event.creatures.any(
            (creature) => creature.rarity == entry.key,
          )) {
        throw StateError(
          'Tidak ada creature untuk rarity ${entry.key.name}.',
        );
      }
    }
  }
}
