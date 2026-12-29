import 'item_model.dart';
import 'player_model.dart';

class SummonResult {
  final List<Creature> creatures;
  final Player updatedPlayer;
  final int essenceGained;

  const SummonResult({
    required this.creatures,
    required this.updatedPlayer,
    required this.essenceGained,
  });
}
