
import 'item_model.dart';
import 'player_model.dart';

class LimitedSummonResult {
  final List<Creature> creatures;
  final Player updatedPlayer;
  final int essenceGained;
  final int tokensGained;

  /// Jumlah token dari setiap summon secara individual.
  final List<int> tokenRewards;

  const LimitedSummonResult({
    this.creatures = const [],
    required this.updatedPlayer,
    this.essenceGained = 0,
    required this.tokensGained,
    this.tokenRewards = const [],
  });
}
