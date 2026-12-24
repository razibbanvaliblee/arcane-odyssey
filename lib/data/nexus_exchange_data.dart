import '../models/item_model.dart';
import '../models/nexus_exchange_model.dart';
import '../models/rarity_model.dart';
import '../models/creature_role.dart';

class NexusExchangeData {
  static const List<NexusExchangeReward> rewards = [
    // ELYNDRA — DIVINE
    NexusExchangeReward(
      creature: Creature(
        id: 'nexus_001',
        name: 'Elyndra, The Crystal Seraph',
        description:
            'Malaikat kristal suci yang membawa cahaya surgawi. '
            'Elyndra memulihkan sekutu dan melindungi mereka '
            'dengan Sanctuary of Eternal Light.',
        rarity: Rarity.divine,
        element: 'Light',
        power: 11500,
        imagePath: 'assets/images/creatures/elyndra.png',
        baseHp: 1550,
        baseAtk: 190,
        baseDef: 150,
        baseSpd: 60,
        primaryRole: CreatureRole.healer,
        secondaryRole: CreatureRole.support,
      ),
      tokenCost: 2000,
    ),

    // VORTHAK — LEGENDARY
    NexusExchangeReward(
      creature: Creature(
        id: 'nexus_002',
        name: 'Vorthak, The Rift Devourer',
        description:
            'Penghancur dimensi yang menguasai badai petir Rift. '
            'Vorthak menghantam seluruh musuh dengan kekuatan '
            'dan kecepatan luar biasa.',
        rarity: Rarity.legendary,
        element: 'Lightning',
        power: 8500,
        imagePath: 'assets/images/creatures/vorthak.png',
        baseHp: 1300,
        baseAtk: 310,
        baseDef: 105,
        baseSpd: 75,
        primaryRole: CreatureRole.dps,
        secondaryRole: CreatureRole.support,
      ),
      tokenCost: 1500,
    ),

    // NYXARA — MYTHICAL
    NexusExchangeReward(
      creature: Creature(
        id: 'nexus_003',
        name: 'Nyxara, The Fractured Oracle',
        description:
            'Peramal kegelapan dari dimensi yang retak. '
            'Nyxara merobek realitas dan melemahkan pertahanan musuh.',
        rarity: Rarity.mythical,
        element: 'Dark',
        power: 7800,
        imagePath: 'assets/images/creatures/nyxara.png',
        baseHp: 1100,
        baseAtk: 285,
        baseDef: 95,
        baseSpd: 90,
        primaryRole: CreatureRole.dps,
        secondaryRole: CreatureRole.support,
      ),
      tokenCost: 1000,
    ),
  ];
}
