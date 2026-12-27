import 'dart:math';

import '../models/player_model.dart';
import '../models/limited_event_model.dart';
import '../models/limited_summon_result_model.dart';
import '../data/limited_event_data.dart';
import 'player_service.dart';

class LimitedSummonService {
  final Random _random;
  final PlayerService _playerService;

  LimitedSummonService({Random? random, PlayerService? playerService})
    : _random = random ?? Random(),
      _playerService = playerService ?? PlayerService();

  /// Legacy method untuk pembelian Event Ticket.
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

    final updatedPlayer = _playerService.updateGold(player, -totalCost);

    return updatedPlayer.copyWith(eventTickets: player.eventTickets + quantity);
  }

  /// Harga Limited Summon.
  ///
  /// Eclipse of the Lost Souls:
  /// x1 = 1.000 Gold
  /// x5 = 5.000 Gold
  ///
  /// Event lain tetap menggunakan x1/x10.
  int getSummonGoldCost(LimitedEvent event, int quantity) {
    if (event.id == LimitedEventData.eclipseLostSoulsId) {
      if (quantity != 1 && quantity != 5) {
        throw ArgumentError(
          'Eclipse of the Lost Souls hanya menyediakan summon x1 atau x5.',
        );
      }

      return LimitedEventData.eclipseLostSoulsTicketGoldCost * quantity;
    }

    if (quantity != 1 && quantity != 10) {
      throw ArgumentError('Jumlah Limited Summon hanya boleh 1 atau 10.');
    }

    if (event.ticketGoldCost <= 0) {
      throw StateError('Harga Limited Summon tidak valid.');
    }

    // Ben 10 tetap menggunakan harga summon khusus.
    if (event.id == LimitedEventData.ben10Id) {
      return 2000 * quantity;
    }

    // Event lain menggunakan harga berdasarkan ticketGoldCost.
    return event.ticketGoldCost * quantity;
  }

  /// Limited Summon.
  ///
  /// Eclipse of the Lost Souls:
  /// - x1 atau x5.
  /// - Setiap summon memberi Essence random 1-50.
  /// - Setiap summon punya peluang 0.1% mendapatkan 1 Eclipse Token.
  /// - Tidak memberikan creature langsung.
  ///
  /// Event lain tetap menghasilkan token random 1-10 per summon.
  LimitedSummonResult summon(
    Player player,
    LimitedEvent event, {
    required int quantity,
    DateTime? now,
  }) {
    _validateActiveEvent(event, now);

    final totalCost = getSummonGoldCost(event, quantity);

    if (player.gold < totalCost) {
      throw StateError('Gold tidak mencukupi.');
    }

    var updatedPlayer = _playerService.updateGold(player, -totalCost);

    final tokenRewards = <int>[];
    var essenceGained = 0;

    if (event.id == LimitedEventData.eclipseLostSoulsId) {
      for (var i = 0; i < quantity; i++) {
        // Essence random 1-50 per summon.
        essenceGained += _random.nextInt(50) + 1;

        // Peluang 0.1% per summon untuk memperoleh 1 token.
        // 1 dari 1000 kemungkinan.
        final tokenDropped = _random.nextInt(1000) == 0;

        tokenRewards.add(tokenDropped ? 1 : 0);
      }

      // Tambahkan Essence ke saldo player yang sudah dikurangi Gold.
      updatedPlayer = updatedPlayer.copyWith(
        essence: updatedPlayer.essence + essenceGained,
      );
    } else {
      // Mekanik token event lama tetap dipertahankan.
      for (var i = 0; i < quantity; i++) {
        tokenRewards.add(_random.nextInt(10) + 1);
      }
    }

    final tokensGained = tokenRewards.fold<int>(
      0,
      (total, tokens) => total + tokens,
    );

    final updatedTokens = Map<String, int>.from(updatedPlayer.eventTokens);

    updatedTokens[event.id] = (updatedTokens[event.id] ?? 0) + tokensGained;

    final updatedSummons = Map<String, int>.from(updatedPlayer.eventSummons);

    updatedSummons[event.id] = (updatedSummons[event.id] ?? 0) + quantity;

    updatedPlayer = updatedPlayer.copyWith(
      eventTokens: updatedTokens,
      eventSummons: updatedSummons,
    );

    return LimitedSummonResult(
      updatedPlayer: updatedPlayer,
      essenceGained: essenceGained,
      tokensGained: tokensGained,
      tokenRewards: tokenRewards,
    );
  }

  /// Menukar Event Token dengan creature dari Exchange Shop.
  Player exchangeReward(
    Player player,
    LimitedEvent event,
    String creatureId, {
    DateTime? now,
  }) {
    _validateActiveEvent(event, now);

    final reward = event.exchangeRewards
        .where((item) => item.creatureId == creatureId)
        .firstOrNull;

    if (reward == null) {
      throw StateError('Creature tersebut tidak tersedia di Exchange Shop.');
    }

    if (reward.tokenCost <= 0) {
      throw StateError('Harga Event Token tidak valid.');
    }

    final creature = event.creatures
        .where((item) => item.id == creatureId)
        .firstOrNull;

    if (creature == null) {
      throw StateError('Data creature reward tidak ditemukan.');
    }

    // Creature dari event-event ini hanya boleh ditukar satu kali.
    if ((event.id == LimitedEventData.eldenRingId ||
            event.id == LimitedEventData.eternalDawnId ||
            event.id == LimitedEventData.ben10Id ||
            event.id == LimitedEventData.leviathansDominionId ||
            event.id == LimitedEventData.eclipseLostSoulsId) &&
        (player.creatureCollection[creature.id] ?? 0) > 0) {
      throw StateError('Creature ini sudah dimiliki.');
    }

    final currentTokens = player.eventTokens[event.id] ?? 0;

    if (currentTokens < reward.tokenCost) {
      throw StateError('Event Token tidak mencukupi.');
    }

    final updatedTokens = Map<String, int>.from(player.eventTokens);

    updatedTokens[event.id] = currentTokens - reward.tokenCost;

    var updatedPlayer = _playerService.addCreature(player, creature.id);

    updatedPlayer = updatedPlayer.copyWith(eventTokens: updatedTokens);

    return updatedPlayer;
  }

  /// Memastikan event sedang aktif.
  void _validateActiveEvent(LimitedEvent event, DateTime? now) {
    final currentTime = (now ?? DateTime.now()).toUtc();

    if (!event.isActive(currentTime)) {
      throw StateError('Limited Event sedang tidak aktif.');
    }
  }
}
