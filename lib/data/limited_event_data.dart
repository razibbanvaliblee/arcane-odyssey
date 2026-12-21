
import '../models/item_model.dart';
import '../models/limited_event_model.dart';
import '../models/rarity_model.dart';
import '../models/creature_role.dart';

class LimitedEventData {
  static const String ancientGodsId = 'ancient_gods_01';

  // Jadwal event tetap menggunakan UTC.
  static final DateTime ancientGodsStartAt =
      DateTime.utc(2026, 12, 20, 0, 0);

  static final LimitedEvent ancientGodsEvent =
      createAncientGodsEvent(
    startAt: ancientGodsStartAt,
  );

  
  static const Creature aurelthar = Creature(
    id: 'ancient_gods_001',
    name: 'Aurelthar',
    description:
        'The First Sovereign. Naga primordial bersayap enam yang menjaga hukum penciptaan.',
    rarity: Rarity.celestial,
    element: 'Light',
    power: 20000,
    imagePath: 'assets/images/creatures/aurelthar.png',
    primaryRole: CreatureRole.dps,
  );

  static const Creature ignivar = Creature(
    id: 'ancient_gods_002',
    name: 'Ignivar',
    description:
        'The Eternal Flame. Phoenix primordial yang membawa kehancuran dan kelahiran kembali.',
    rarity: Rarity.divine,
    element: 'Fire',
    power: 8000,
    imagePath: 'assets/images/creatures/ignivar.png',
    primaryRole: CreatureRole.healer,
    secondaryRole: CreatureRole.dps,
  );

  static const Creature thalassyr = Creature(
    id: 'ancient_gods_003',
    name: 'Thalassyr',
    description:
        'The Abyssal Oracle. Leviathan kuno yang menyimpan ingatan dan keseimbangan dunia.',
    rarity: Rarity.mythical,
    element: 'Water',
    power: 3000,
    imagePath: 'assets/images/creatures/thalassyr.png',
    primaryRole: CreatureRole.support,
    secondaryRole: CreatureRole.healer,
  );


  static const List<Creature> ancientGodsCreatures = [
    aurelthar,
    ignivar,
    thalassyr,
  ];

  // Total weight: 100.000.
  static const Map<Rarity, int> ancientGodsRarityWeights = {
    Rarity.mythical: 90000,
    Rarity.divine: 9900,
    Rarity.celestial: 100,
  };

  static const int ticketGoldCost = 50;
  static const int aureltharTokenCost = 200;

  static LimitedEvent createAncientGodsEvent({
    required DateTime startAt,
  }) {
    final utcStart = startAt.toUtc();

    return LimitedEvent(
      id: ancientGodsId,
      name: 'Ancient Gods: Primordial Covenant',
      description:
          'Awaken the three primordial beings who shaped the world.',
      startAt: utcStart,
      endAt: utcStart.add(const Duration(days: 7)),
      ticketGoldCost: ticketGoldCost,
      creatures: ancientGodsCreatures,
      rarityWeights: ancientGodsRarityWeights,
      featuredCreatureId: aurelthar.id,
      exchangeRewards: const [
        LimitedEventExchangeReward(
          creatureId: 'ancient_gods_001',
          tokenCost: aureltharTokenCost,
        ),
      ],
    );
  }
}
