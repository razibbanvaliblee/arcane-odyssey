import '../models/item_model.dart';
import '../models/limited_event_model.dart';
import '../models/rarity_model.dart';
import '../models/creature_role.dart';

class LimitedEventData {
  // ============================================================
  // ANCIENT GODS EVENT (OLD EVENT)
  // ============================================================

  static const String ancientGodsId = 'ancient_gods_01';

  static final DateTime ancientGodsStartAt = DateTime.utc(2026, 12, 20, 0, 0);

  static const int ancientGodsTicketGoldCost = 50;
  static const int aureltharTokenCost = 200;

  static const Creature aurelthar = Creature(
    id: 'ancient_gods_001',
    name: 'Aurelthar',
    description: 'The First Sovereign. Naga primordial bersayap enam yang menjaga hukum penciptaan.',
    rarity: Rarity.celestial,
    element: 'Light',
    power: 20000,
    imagePath: 'assets/images/creatures/aurelthar.png',
    primaryRole: CreatureRole.dps,
  );

  static const Creature ignivar = Creature(
    id: 'ancient_gods_002',
    name: 'Ignivar',
    description: 'The Eternal Flame. Phoenix primordial yang membawa kehancuran dan kelahiran kembali.',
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
    description: 'The Abyssal Oracle. Leviathan kuno yang menyimpan ingatan dan keseimbangan dunia.',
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

  static const Map<Rarity, int> ancientGodsRarityWeights = {
    Rarity.mythical: 90000,
    Rarity.divine: 9900,
    Rarity.celestial: 100,
  };

  static LimitedEvent createAncientGodsEvent({required DateTime startAt}) {
    final utcStart = startAt.toUtc();

    return LimitedEvent(
      id: ancientGodsId,
      name: 'Ancient Gods: Primordial Covenant',
      description: 'Awaken the three primordial beings who shaped the world.',
      startAt: utcStart,
      endAt: utcStart.add(const Duration(days: 7)),
      ticketGoldCost: ancientGodsTicketGoldCost,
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

  static final LimitedEvent ancientGodsEvent = createAncientGodsEvent(
    startAt: ancientGodsStartAt,
  );

  // ============================================================
  // SCP FOUNDATION LIMITED EVENT
  // ============================================================

  static const String scpFoundationId = 'scp_foundation_01';

  // 22 December 2026, 14:03 UTC.
  // Event berlangsung tepat 48 jam.
  static final DateTime scpFoundationStartAt = DateTime.utc(
    2026,
    12,
    22,
    14,
    3,
  );

  static const int scpFoundationTicketGoldCost = 1000;

  // Exchange prices berdasarkan rarity.
  static const int mythicalExchangeCost = 1000;
  static const int divineExchangeCost = 2000;
  static const int celestialExchangeCost = 3000;

  // ------------------------------------------------------------
  // SCP-682 - DIVINE
  // ------------------------------------------------------------

  static const Creature scp682 = Creature(
    id: 'scp_foundation_001',
    name: 'SCP-682',
    description: 'Hard-to-Destroy Reptile. An extremely hostile anomalous entity with extraordinary adaptive abilities.',
    rarity: Rarity.divine,
    element: 'Dark',
    power: 15000,
    imagePath: 'assets/images/creatures/scp_682.png',
    baseHp: 1700,
    baseAtk: 260,
    baseDef: 175,
    baseSpd: 40,
    primaryRole: CreatureRole.dps,
    secondaryRole: CreatureRole.support,
  );

  // ------------------------------------------------------------
  // SCP-096 - MYTHICAL
  // ------------------------------------------------------------

  static const Creature scp096 = Creature(
    id: 'scp_foundation_002',
    name: 'SCP-096',
    description: 'The Shy Guy. A humanoid anomaly that becomes extremely aggressive when someone sees its face.',
    rarity: Rarity.mythical,
    element: 'Wind',
    power: 8000,
    imagePath: 'assets/images/creatures/scp_096.png',
    baseHp: 950,
    baseAtk: 280,
    baseDef: 90,
    baseSpd: 65,
    primaryRole: CreatureRole.dps,
    secondaryRole: CreatureRole.support,
  );

  // ------------------------------------------------------------
  // SCP-001 - THE SCARLET KING - CELESTIAL
  // ------------------------------------------------------------

  static const Creature scp001ScarletKing = Creature(
    id: 'scp_foundation_003',
    name: 'SCP-001: The Scarlet King',
    description: 'An apocalyptic anomalous entity associated with destruction, chaos, and the collapse of reality.',
    rarity: Rarity.celestial,
    element: 'Fire',
    power: 20500,
    imagePath: 'assets/images/creatures/scp_001_scarlet_king.png',
    baseHp: 1800,
    baseAtk: 390,
    baseDef: 145,
    baseSpd: 55,
    primaryRole: CreatureRole.dps,
    secondaryRole: CreatureRole.support,
  );

  // ------------------------------------------------------------
  // SCP-343 - DIVINE
  // ------------------------------------------------------------

  static const Creature scp343 = Creature(
    id: 'scp_foundation_004',
    name: 'SCP-343',
    description: 'God. A seemingly omnipotent humanoid anomaly capable of performing extraordinary miracles.',
    rarity: Rarity.divine,
    element: 'Light',
    power: 17500,
    imagePath: 'assets/images/creatures/scp_343.png',
    baseHp: 1550,
    baseAtk: 220,
    baseDef: 150,
    baseSpd: 55,
    primaryRole: CreatureRole.healer,
    secondaryRole: CreatureRole.support,
  );

  // ------------------------------------------------------------
  // SCP-2747 - MYTHICAL
  // ------------------------------------------------------------

  static const Creature scp2747 = Creature(
    id: 'scp_foundation_005',
    name: 'SCP-2747',
    description: 'The Anafabula. A powerful anti-narrative anomaly capable of erasing narratives and realities.',
    rarity: Rarity.mythical,
    element: 'Dark',
    power: 9000,
    imagePath: 'assets/images/creatures/scp_2747.png',
    baseHp: 1200,
    baseAtk: 260,
    baseDef: 105,
    baseSpd: 58,
    primaryRole: CreatureRole.support,
    secondaryRole: CreatureRole.dps,
  );

  static const List<Creature> scpFoundationCreatures = [
    scp682,
    scp096,
    scp001ScarletKing,
    scp343,
    scp2747,
  ];

  // Summon SCP Foundation tidak menggunakan rarity weights.
  // Hasil summon akan berupa 1-10 Event Tokens.
  static const Map<Rarity, int> scpFoundationRarityWeights = {};

  // ------------------------------------------------------------
  // SCP FOUNDATION EVENT CREATION
  // ------------------------------------------------------------

  static LimitedEvent createScpFoundationEvent({required DateTime startAt}) {
    final utcStart = startAt.toUtc();

    return LimitedEvent(
      id: scpFoundationId,
      name: 'SCP Foundation: Containment Breach',
      description: 'Discover five anomalous entities and survive the ultimate containment breach.',
      startAt: utcStart,
      endAt: utcStart.add(const Duration(hours: 48)),
      ticketGoldCost: scpFoundationTicketGoldCost,
      creatures: scpFoundationCreatures,
      rarityWeights: scpFoundationRarityWeights,
      featuredCreatureId: scp001ScarletKing.id,
      exchangeRewards: const [
        LimitedEventExchangeReward(
          creatureId: 'scp_foundation_001',
          tokenCost: divineExchangeCost,
        ),
        LimitedEventExchangeReward(
          creatureId: 'scp_foundation_002',
          tokenCost: mythicalExchangeCost,
        ),
        LimitedEventExchangeReward(
          creatureId: 'scp_foundation_003',
          tokenCost: celestialExchangeCost,
        ),
        LimitedEventExchangeReward(
          creatureId: 'scp_foundation_004',
          tokenCost: divineExchangeCost,
        ),
        LimitedEventExchangeReward(
          creatureId: 'scp_foundation_005',
          tokenCost: mythicalExchangeCost,
        ),
      ],
    );
  }

  static final LimitedEvent scpFoundationEvent = createScpFoundationEvent(
    startAt: scpFoundationStartAt,
  );

  // ------------------------------------------------------------
  // ALL EVENT CREATURES
  // ------------------------------------------------------------

  static const List<Creature> allEventCreatures = [
    ...ancientGodsCreatures,
    ...scpFoundationCreatures,
  ];
}
