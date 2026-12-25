import '../models/item_model.dart';
import '../models/rarity_model.dart';
import '../models/creature_role.dart';

class EternalCreatureData {
  static const Creature azariel = Creature(
    id: 'eternal_001',
    name: 'Azariel',
    description:
        'The Eternal Dawn. A primordial god of Light who stands beyond '
        'the boundaries of time. With radiant wings, a divine sword, '
        'and the power of the first light, Azariel delivers absolute '
        'judgment upon those who oppose the eternal order.',
    rarity: Rarity.eternal,
    element: 'Light',
    power: 25000,
    imagePath: 'assets/images/creatures/azariel.png',
    baseHp: 1850,
    baseAtk: 700,
    baseDef: 150,
    baseSpd: 105,
    primaryRole: CreatureRole.dps,
  );

  static const List<Creature> creatures = [azariel];
}
