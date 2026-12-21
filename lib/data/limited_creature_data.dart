
import '../models/item_model.dart';
import '../models/limited_creature_model.dart';
import '../models/rarity_model.dart';
import '../models/creature_role.dart';

class LimitedCreatureData {
  static const List<LimitedCreature> creatures = [
    // LIMITED SHOP — LEGENDARY
    LimitedCreature(
      creature: Creature(
        id: 'limited_001',
        name: 'Infernal Emperor',
        description:
            'Kaisar api purba yang menguasai neraka dan menaklukkan kerajaan dengan kobaran apinya.',
        rarity: Rarity.legendary,
        element: 'Fire',
        power: 850,
        imagePath: 'assets/images/creatures/infernal_emperor.png',
primaryRole: CreatureRole.dps,
      ),
      currency: ShopCurrency.gold,
      price: 25000,
    ),

    // LIMITED SHOP — MYTHICAL
    LimitedCreature(
      creature: Creature(
        id: 'limited_002',
        name: 'Celestial Kitsune',
        description:
            'Rubah suci berekor sembilan yang menyerap energi bintang dan mengendalikan cahaya surgawi.',
        rarity: Rarity.mythical,
        element: 'Light',
        power: 2200,
        imagePath: 'assets/images/creatures/celestial_kitsune.png',
primaryRole: CreatureRole.healer,
secondaryRole: CreatureRole.support,
      ),
      currency: ShopCurrency.gold,
      price: 50000,
    ),

    // LIMITED SHOP — DIVINE
    LimitedCreature(
      creature: Creature(
        id: 'limited_003',
        name: 'Void Archangel',
        description:
            'Malaikat agung dari kehampaan yang memiliki kekuatan untuk mengendalikan kegelapan kosmik.',
        rarity: Rarity.divine,
        element: 'Dark',
        power: 6000,
       imagePath: 'assets/images/creatures/void_archangel.png',
primaryRole: CreatureRole.support,
secondaryRole: CreatureRole.dps,
      ),
      currency: ShopCurrency.gold,
      price: 100000,
    ),
  ];
}
