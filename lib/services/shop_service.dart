
import '../data/limited_creature_data.dart';
import '../data/shop_data.dart';
import '../models/limited_creature_model.dart';
import '../models/player_model.dart';
import '../models/shop_package_model.dart';
import 'player_service.dart';

class ShopService {
  final PlayerService _playerService;

  ShopService({
    PlayerService? playerService,
  }) : _playerService = playerService ?? PlayerService();

  /// Mengklaim paket Gold atau Essence tanpa batas.
  Player claimPackage(
    Player player,
    ShopPackage package,
  ) {
    if (package.amount <= 0) {
      throw ArgumentError('Jumlah hadiah harus lebih dari 0.');
    }

    final isValidPackage = [
      ...ShopData.goldPackages,
      ...ShopData.essencePackages,
    ].any(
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
        return _playerService.updateGold(
          player,
          package.amount,
        );

      case ShopRewardType.essence:
        return _playerService.addEssence(
          player,
          package.amount,
        );
    }
  }

  /// Membeli Limited Creature menggunakan Gold.
  Player purchaseLimitedCreature(
    Player player,
    LimitedCreature limitedCreature,
  ) {
    final creature = limitedCreature.creature;

    // Pastikan creature berasal dari katalog resmi.
    final isValidCreature =
        LimitedCreatureData.creatures.any(
      (item) =>
          item.creature.id == creature.id &&
          item.price == limitedCreature.price &&
          item.currency == limitedCreature.currency,
    );

    if (!isValidCreature) {
      throw ArgumentError(
        'Limited Creature tidak valid.',
      );
    }

    // Pastikan harga valid.
    if (limitedCreature.price <= 0) {
      throw ArgumentError(
        'Harga creature tidak valid.',
      );
    }

    // Limited Creature hanya menggunakan Gold.
    if (limitedCreature.currency != ShopCurrency.gold) {
      throw ArgumentError(
        'Mata uang pembelian tidak valid.',
      );
    }

    // Cegah pembelian creature yang sudah dimiliki.
    if ((player.creatureCollection[creature.id] ?? 0) > 0) {
      throw StateError(
        'Kamu sudah memiliki creature ini.',
      );
    }

    // Kurangi Gold terlebih dahulu.
    // Jika Gold tidak cukup, proses berhenti tanpa perubahan.
    final updatedPlayer = _playerService.updateGold(
      player,
      -limitedCreature.price,
    );

    // Tambahkan creature ke koleksi pemain.
    return _playerService.addCreature(
      updatedPlayer,
      creature.id,
    );
  }
}
