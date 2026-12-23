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
  /// Akan dihapus setelah UI event baru selesai diperbarui.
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

  /// Limited Summon x1 atau x10.
  ///
  /// Setiap summon:
  /// - Menghabiskan Gold secara langsung.
  /// - Menghasilkan random 1-10 Event Token.
  /// - Tidak memberikan creature.
  /// - Tidak memberikan Essence.
  /// - Tidak mengubah Normal Summon pity.
  LimitedSummonResult summon(
    Player player,
    LimitedEvent event, {
    required int quantity,
    DateTime? now,
  }) {
    _validateActiveEvent(event, now);

    if (quantity != 1 && quantity != 10) {
      throw ArgumentError('Jumlah Limited Summon hanya boleh 1 atau 10.');
    }

    if (event.ticketGoldCost <= 0) {
      throw StateError('Harga Limited Summon tidak valid.');
    }

    final totalCost = event.ticketGoldCost * quantity;

    if (player.gold < totalCost) {
      throw StateError('Gold tidak mencukupi.');
    }

    // Mengurangi Gold secara langsung.
    var updatedPlayer = _playerService.updateGold(player, -totalCost);

    // Setiap summon mendapatkan random token 1-10.
    final tokenRewards = <int>[];

    for (var i = 0; i < quantity; i++) {
      final tokens = _random.nextInt(10) + 1;
      tokenRewards.add(tokens);
    }

    // Menghitung total token yang diperoleh.
    final tokensGained = tokenRewards.fold<int>(
      0,
      (total, tokens) => total + tokens,
    );

    // Menambahkan token ke event yang sedang dimainkan.
    final updatedTokens = Map<String, int>.from(updatedPlayer.eventTokens);

    updatedTokens[event.id] = (updatedTokens[event.id] ?? 0) + tokensGained;

    // Mencatat jumlah summon event.
    final updatedSummons = Map<String, int>.from(updatedPlayer.eventSummons);

    updatedSummons[event.id] = (updatedSummons[event.id] ?? 0) + quantity;

    updatedPlayer = updatedPlayer.copyWith(
      eventTokens: updatedTokens,
      eventSummons: updatedSummons,
    );

    return LimitedSummonResult(
      updatedPlayer: updatedPlayer,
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

    // Memastikan reward tersedia di Exchange Shop.
    final reward = event.exchangeRewards
        .where((item) => item.creatureId == creatureId)
        .firstOrNull;

    if (reward == null) {
      throw StateError('Creature tersebut tidak tersedia di Exchange Shop.');
    }

    if (reward.tokenCost <= 0) {
      throw StateError('Harga Event Token tidak valid.');
    }

    // Memastikan creature merupakan bagian dari event.
    final creature = event.creatures
        .where((item) => item.id == creatureId)
        .firstOrNull;

    if (creature == null) {
      throw StateError('Data creature reward tidak ditemukan.');
    }

    // Elden Ring: setiap creature hanya boleh ditukar satu kali.
    if (event.id == LimitedEventData.eldenRingId &&
        (player.creatureCollection[creature.id] ?? 0) > 0) {
      throw StateError('Creature ini sudah dimiliki.');
    }

    final currentTokens = player.eventTokens[event.id] ?? 0;

    if (currentTokens < reward.tokenCost) {
      throw StateError('Event Token tidak mencukupi.');
    }

    // Mengurangi token event.
    final updatedTokens = Map<String, int>.from(player.eventTokens);

    updatedTokens[event.id] = currentTokens - reward.tokenCost;

    // Menambahkan creature ke koleksi pemain.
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
