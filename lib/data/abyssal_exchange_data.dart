import '../models/item_model.dart';
import '../models/abyssal_exchange_model.dart';
import '../models/rarity_model.dart';
import '../models/creature_role.dart';

class AbyssalExchangeData {
  static const List<AbyssalExchangeReward> rewards = [
    // THALRION — CELESTIAL
    AbyssalExchangeReward(
      creature: Creature(
        id: 'abyssal_001',
        name: 'Thalrion, The Eternal Abyssal Guardian',
        description:
            'Penjaga abadi kerajaan abyssal yang melindungi '
            'sekutunya dengan perisai dan kekuatan samudra purba.',
        rarity: Rarity.celestial,
        element: 'Water',
        power: 20000,
        imagePath: 'assets/images/creatures/thalrion.png',
        baseHp: 3200,
        baseAtk: 280,
        baseDef: 260,
        baseSpd: 45,
        primaryRole: CreatureRole.tank,
      ),
      abyssalCoreCost: 6000,
    ),

    // NERATHYS — DIVINE
    AbyssalExchangeReward(
      creature: Creature(
        id: 'abyssal_002',
        name: 'Nerathys, The Abyssal Tide Sovereign',
        description:
            'Penguasa pasang surut abyssal yang mengendalikan '
            'kekuatan laut purba untuk menghancurkan musuh '
            'dan memulihkan sekutunya.',
        rarity: Rarity.divine,
        element: 'Water',
        power: 17500,
        imagePath: 'assets/images/creatures/nerathys.png',
        baseHp: 1850,
        baseAtk: 440,
        baseDef: 135,
        baseSpd: 78,
        primaryRole: CreatureRole.dps,
        secondaryRole: CreatureRole.healer,
      ),
      abyssalCoreCost: 4500,
    ),
  ];
}
