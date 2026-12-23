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
        description: 'Kaisar api purba yang menguasai neraka dan menaklukkan kerajaan dengan kobaran apinya.',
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
        description: 'Rubah suci berekor sembilan yang menyerap energi bintang dan mengendalikan cahaya surgawi.',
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
        description: 'Malaikat agung dari kehampaan yang memiliki kekuatan untuk mengendalikan kegelapan kosmik.',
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

    // LIMITED SHOP — CELESTIAL
    LimitedCreature(
      creature: Creature(
        id: 'limited_004',
        name: 'Aurelia, Divine Grace',
        description: 'Makhluk surgawi yang membawa anugerah cahaya ilahi. Aurelia mendedikasikan seluruh kekuatannya untuk memulihkan dan melindungi sekutunya.',
        rarity: Rarity.celestial,
        element: 'Light',
        power: 13500,
        imagePath: 'assets/images/creatures/aurelia.png',
        baseHp: 1650,
        baseAtk: 180,
        baseDef: 145,
        baseSpd: 55,
        primaryRole: CreatureRole.healer,
      ),
      currency: ShopCurrency.gold,
      price: 250000,
    ),

    // LIMITED SHOP — DIVINE
    LimitedCreature(
      creature: Creature(
        id: 'limited_005',
        name: 'Griffin, The Emerald Sovereign',
        description: 'Penjaga kerajaan kuno yang memiliki bulu zamrud, mahkota emas, dan inti energi hutan suci. Kehadirannya memberikan perlindungan dan kehidupan bagi sekutunya.',
        rarity: Rarity.divine,
        element: 'Nature',
        power: 10000,
        imagePath: 'assets/images/creatures/griffin.png',
        baseHp: 1500,
        baseAtk: 230,
        baseDef: 150,
        baseSpd: 48,
        primaryRole: CreatureRole.support,
        secondaryRole: CreatureRole.healer,
      ),
      currency: ShopCurrency.gold,
      price: 150000,
    ),

    // LIMITED SHOP — DIVINE
    LimitedCreature(
      creature: Creature(
        id: 'limited_006',
        name: 'Varkhazar, Stormforged Dragon',
        description: 'Naga petir ilahi yang ditempa oleh badai primordial. Varkhazar melepaskan sambaran petir dahsyat sekaligus mengendalikan kecepatan musuh.',
        rarity: Rarity.divine,
        element: 'Lightning',
        power: 9000,
        imagePath: 'assets/images/creatures/varkhazar.png',
        baseHp: 1250,
        baseAtk: 330,
        baseDef: 105,
        baseSpd: 68,
        primaryRole: CreatureRole.dps,
        secondaryRole: CreatureRole.support,
      ),
      currency: ShopCurrency.gold,
      price: 125000,
    ),

    // LIMITED SHOP — MYTHICAL
    LimitedCreature(
      creature: Creature(
        id: 'limited_007',
        name: 'Nymira, Abyssal Siren',
        description: 'Penguasa sirene dari kedalaman samudra yang mengendalikan arus laut dan gelombang abyssal. Nyanyiannya membawa pemulihan sekaligus kehancuran.',
        rarity: Rarity.mythical,
        element: 'Water',
        power: 7500,
        imagePath: 'assets/images/creatures/nymira.png',
        baseHp: 1200,
        baseAtk: 250,
        baseDef: 105,
        baseSpd: 72,
        primaryRole: CreatureRole.support,
        secondaryRole: CreatureRole.dps,
      ),
      currency: ShopCurrency.gold,
      price: 85000,
    ),

    // LIMITED SHOP — MYTHICAL
    LimitedCreature(
      creature: Creature(
        id: 'limited_008',
        name: 'Cryovex, Frostbound Wyrm',
        description: 'Wyrm es purba yang terikat pada kekuatan musim dingin abadi. Napas bekunya mampu membekukan musuh dan melemahkan kekuatan serangan mereka.',
        rarity: Rarity.mythical,
        element: 'Ice',
        power: 6500,
        imagePath: 'assets/images/creatures/cryovex.png',
        baseHp: 1250,
        baseAtk: 290,
        baseDef: 110,
        baseSpd: 55,
        primaryRole: CreatureRole.dps,
        secondaryRole: CreatureRole.support,
      ),
      currency: ShopCurrency.gold,
      price: 75000,
    ),
  ];
}
