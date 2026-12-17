
import '../models/player_model.dart';
import 'player_service.dart';

class LuckService {
  static const int maxLuckLevel = 10;
  static const int baseUpgradeCost = 25;

  final PlayerService _playerService;

  LuckService({PlayerService? playerService})
      : _playerService = playerService ?? PlayerService();

  int getUpgradeCost(int currentLevel) {
    if (currentLevel >= maxLuckLevel) {
      throw StateError('Luck sudah mencapai level maksimal.');
    }

    if (currentLevel < 0) {
      throw ArgumentError('Level Luck tidak valid.');
    }

    return baseUpgradeCost * (currentLevel + 1);
  }

  Player upgradeLuck(Player player) {
    if (player.luckLevel >= maxLuckLevel) {
      throw StateError('Luck sudah mencapai level maksimal.');
    }

    final cost = getUpgradeCost(player.luckLevel);

    if (player.essence < cost) {
      throw StateError('Essence tidak mencukupi.');
    }

    final updatedPlayer = _playerService.spendEssence(
      player,
      cost,
    );

    return updatedPlayer.copyWith(
      luckLevel: player.luckLevel + 1,
    );
  }
}
