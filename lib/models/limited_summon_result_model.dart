
import 'item_model.dart';
import 'player_model.dart';

class LimitedSummonResult {
  final List<Creature> creatures;
  final Player updatedPlayer;
  final int essenceGained;
  final int tokensGained;

  const LimitedSummonResult({
    required this.creatures,
    required this.updatedPlayer,
    required this.essenceGained,
    required this.tokensGained,
  });
}
