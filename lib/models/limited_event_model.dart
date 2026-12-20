
import 'item_model.dart';
import 'rarity_model.dart';

class LimitedEvent {
  final String id;
  final String name;
  final String description;
  final DateTime startAt;
  final DateTime endAt;
  final int ticketGoldCost;
  final List<Creature> creatures;
  final Map<Rarity, int> rarityWeights;
  final String featuredCreatureId;
  final List<LimitedEventExchangeReward> exchangeRewards;

  const LimitedEvent({
    required this.id,
    required this.name,
    required this.description,
    required this.startAt,
    required this.endAt,
    required this.ticketGoldCost,
    required this.creatures,
    required this.rarityWeights,
    required this.featuredCreatureId,
    required this.exchangeRewards,
  });

  bool isActive(DateTime now) {
    return !now.isBefore(startAt) && now.isBefore(endAt);
  }

  int get totalWeight {
    return rarityWeights.values.fold(0, (sum, weight) => sum + weight);
  }

  Creature? get featuredCreature {
    for (final creature in creatures) {
      if (creature.id == featuredCreatureId) {
        return creature;
      }
    }
    return null;
  }
}

class LimitedEventExchangeReward {
  final String creatureId;
  final int tokenCost;

  const LimitedEventExchangeReward({
    required this.creatureId,
    required this.tokenCost,
  });
}
