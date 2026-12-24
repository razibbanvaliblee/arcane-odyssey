import '../data/limited_creature_data.dart';
import '../data/nexus_exchange_data.dart';
import '../data/shop_data.dart';
import '../models/limited_creature_model.dart';
import '../models/nexus_exchange_model.dart';
import '../models/player_model.dart';
import '../models/shop_package_model.dart';
import 'player_service.dart';

class ShopService {
  final PlayerService _playerService;

  ShopService({PlayerService? playerService})
    : _playerService = playerService ?? PlayerService();

  /// Mengklaim paket Gold atau Essence.
  Player claimPackage(Player player, ShopPackage package) {
    if (package.amount <= 0) {
      throw ArgumentError('Jumlah hadiah harus lebih dari 0.');
    }

    final isValidPackage =
        [...ShopData.goldPackages, ...ShopData.essencePackages].any(
          (item) =>
              item.id == package.id &&
              item.rewardType == package.rewardType &&
              item.amount == package.amount,
        );

    if (!isValidPackage) {
      throw ArgumentError('Paket Shop tidak valid.');
    }

    switch (package.rewardType) {
      case ShopRewardType.gold:
        return _playerService.updateGold(player, package.amount);

      case ShopRewardType.essence:
        return _playerService.addEssence(player, package.amount);
    }
  }

  /// Membeli Limited Creature menggunakan Gold.
  Player purchaseLimitedCreature(
    Player player,
    LimitedCreature limitedCreature,
  ) {
    final creature = limitedCreature.creature;

    final isValidCreature = LimitedCreatureData.creatures.any(
      (item) =>
          item.creature.id == creature.id &&
          item.price == limitedCreature.price &&
          item.currency == limitedCreature.currency,
    );

    if (!isValidCreature) {
      throw ArgumentError('Limited Creature tidak valid.');
    }

    if (limitedCreature.price <= 0) {
      throw ArgumentError('Harga creature tidak valid.');
    }

    if (limitedCreature.currency != ShopCurrency.gold) {
      throw ArgumentError('Mata uang pembelian tidak valid.');
    }

    if ((player.creatureCollection[creature.id] ?? 0) > 0) {
      throw StateError('Kamu sudah memiliki creature ini.');
    }

    final updatedPlayer = _playerService.updateGold(
      player,
      -limitedCreature.price,
    );

    return _playerService.addCreature(updatedPlayer, creature.id);
  }

  /// Menukar Nexus Token dengan creature Shattered Nexus.
  Player exchangeNexusCreature(Player player, NexusExchangeReward reward) {
    NexusExchangeReward? officialReward;

    for (final item in NexusExchangeData.rewards) {
      if (item.creature.id == reward.creature.id &&
          item.tokenCost == reward.tokenCost) {
        officialReward = item;
        break;
      }
    }

    if (officialReward == null) {
      throw ArgumentError('Nexus Exchange reward tidak valid.');
    }

    final creatureId = officialReward.creature.id;
    final price = officialReward.tokenCost;

    if (price <= 0) {
      throw ArgumentError('Harga Nexus Token tidak valid.');
    }

    if ((player.creatureCollection[creatureId] ?? 0) > 0) {
      throw StateError('Kamu sudah memiliki creature ini.');
    }

    if (player.nexusTokens < price) {
      throw StateError('Nexus Token tidak mencukupi.');
    }

    final updatedPlayer = player.copyWith(
      nexusTokens: player.nexusTokens - price,
    );

    return _playerService.addCreature(updatedPlayer, creatureId);
  }
}
