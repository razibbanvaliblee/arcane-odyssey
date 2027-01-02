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

  static const Creature sylvaria = Creature(
    id: 'eternal_002',
    name: 'Sylvaria',
    description:
        'The Goddess of Primordial Life. An eternal goddess of Nature '
        'who embodies the origin of all living things. With the power '
        'of primordial life, Sylvaria restores wounded allies, grants '
        'the blessing of eternal regeneration, and protects her team '
        'from the brink of death itself.',
    rarity: Rarity.eternal,
    element: 'Nature',
    power: 25000,
    imagePath: 'assets/images/creatures/sylvaria.png',
    baseHp: 2200,
    baseAtk: 500,
    baseDef: 220,
    baseSpd: 110,
    primaryRole: CreatureRole.healer,
  );
  static const Creature vaelora = Creature(
    id: 'eternal_003',
    name: 'Vaelora',
    description:
        'The Eternal Wind. An eternal goddess who embodies '
        'the primordial force of wind. With absolute control '
        'over the eternal tempest, Vaelora empowers her allies '
        'and suppresses her enemies through the boundless '
        'power of the eternal wind.',
    rarity: Rarity.eternal,
    element: 'Wind',
    power: 25000,
    imagePath: 'assets/images/creatures/vaelora.png',
    baseHp: 2100,
    baseAtk: 550,
    baseDef: 190,
    baseSpd: 120,
    primaryRole: CreatureRole.support,
  );
  static const List<Creature> creatures = [azariel, sylvaria, vaelora];
}
