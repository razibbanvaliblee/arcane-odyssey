import '../models/item_model.dart';
import '../models/limited_event_model.dart';
import '../models/rarity_model.dart';
import '../models/creature_role.dart';
import 'eternal_creature_data.dart';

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
    baseHp: 1900,
    baseAtk: 480,
    baseDef: 170,
    baseSpd: 43,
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

  // ============================================================
  // ELDEN RING LIMITED EVENT
  // THE SHATTERED LANDS
  // ============================================================

  static const String eldenRingId = 'elden_ring_01';

  // 23 December 2026, 17:42:18 WIB (10:42:18 UTC).
  // Event berlangsung tepat 48 jam.
  static final DateTime eldenRingStartAt = DateTime.utc(
    2026,
    12,
    23,
    10,
    42,
    18,
  );

  static const int eldenRingTicketGoldCost = 1000;

  // ------------------------------------------------------------
  // MALENIA - CELESTIAL
  // ------------------------------------------------------------

  static const Creature eldenRingMalenia = Creature(
    id: 'elden_ring_001',
    name: 'Malenia, Blade of Miquella',
    description: 'The Goddess of Rot. An undefeated swordswoman who carries the devastating power of Scarlet Rot.',
    rarity: Rarity.celestial,
    element: 'Nature',
    power: 20500,
    imagePath: 'assets/images/creatures/elden_ring_malenia.png',
    baseHp: 1750,
    baseAtk: 370,
    baseDef: 145,
    baseSpd: 62,
    primaryRole: CreatureRole.dps,
    secondaryRole: CreatureRole.healer,
  );

  // ------------------------------------------------------------
  // STARSCOURGE RADAHN - DIVINE
  // ------------------------------------------------------------

  static const Creature eldenRingRadahn = Creature(
    id: 'elden_ring_002',
    name: 'Starscourge Radahn',
    description: 'The Conqueror of the Stars. A mighty demigod who commands gravitational magic and holds the stars in place.',
    rarity: Rarity.divine,
    element: 'Earth',
    power: 17500,
    imagePath: 'assets/images/creatures/elden_ring_radahn.png',
    baseHp: 1800,
    baseAtk: 330,
    baseDef: 160,
    baseSpd: 48,
    primaryRole: CreatureRole.dps,
    secondaryRole: CreatureRole.support,
  );

  // ------------------------------------------------------------
  // MALIKETH - DIVINE
  // ------------------------------------------------------------

  static const Creature eldenRingMaliketh = Creature(
    id: 'elden_ring_003',
    name: 'Maliketh, The Black Blade',
    description: 'The Death Incarnate. The loyal shadowbound beast who wields the Rune of Death.',
    rarity: Rarity.divine,
    element: 'Dark',
    power: 16000,
    imagePath: 'assets/images/creatures/elden_ring_maliketh.png',
    baseHp: 1450,
    baseAtk: 360,
    baseDef: 125,
    baseSpd: 72,
    primaryRole: CreatureRole.dps,
    secondaryRole: CreatureRole.support,
  );

  // ------------------------------------------------------------
  // MOHG - MYTHICAL
  // ------------------------------------------------------------

  static const Creature eldenRingMohg = Creature(
    id: 'elden_ring_004',
    name: 'Mohg, Lord of Blood',
    description: 'The Lord of Blood. A sinister demigod who commands cursed bloodflame and seeks to establish his own dynasty.',
    rarity: Rarity.mythical,
    element: 'Fire',
    power: 9000,
    imagePath: 'assets/images/creatures/elden_ring_mohg.png',
    baseHp: 1350,
    baseAtk: 290,
    baseDef: 115,
    baseSpd: 58,
    primaryRole: CreatureRole.dps,
    secondaryRole: CreatureRole.support,
  );

  // ------------------------------------------------------------
  // RANNI - MYTHICAL
  // ------------------------------------------------------------

  static const Creature eldenRingRanni = Creature(
    id: 'elden_ring_005',
    name: 'Ranni, the Witch',
    description: 'The Lunar Princess. A mysterious witch who follows the path of the Dark Moon and seeks a new order.',
    rarity: Rarity.mythical,
    element: 'Ice',
    power: 8000,
    imagePath: 'assets/images/creatures/elden_ring_ranni.png',
    baseHp: 1100,
    baseAtk: 245,
    baseDef: 105,
    baseSpd: 68,
    primaryRole: CreatureRole.support,
    secondaryRole: CreatureRole.dps,
  );

  static const List<Creature> eldenRingCreatures = [
    eldenRingMalenia,
    eldenRingRadahn,
    eldenRingMaliketh,
    eldenRingMohg,
    eldenRingRanni,
  ];

  // Summon hanya menghasilkan Great Rune, bukan creature.
  static const Map<Rarity, int> eldenRingRarityWeights = {};

  // ------------------------------------------------------------
  // ELDEN RING EVENT CREATION
  // ------------------------------------------------------------

  static LimitedEvent createEldenRingEvent({required DateTime startAt}) {
    final utcStart = startAt.toUtc();

    return LimitedEvent(
      id: eldenRingId,
      name: 'Elden Ring: The Shattered Lands',
      description: 'When the Golden Order Falls, a New Age Begins.',
      startAt: utcStart,
      endAt: utcStart.add(const Duration(hours: 48)),
      ticketGoldCost: eldenRingTicketGoldCost,
      creatures: eldenRingCreatures,
      rarityWeights: eldenRingRarityWeights,
      featuredCreatureId: eldenRingMalenia.id,
      exchangeRewards: const [
        LimitedEventExchangeReward(
          creatureId: 'elden_ring_001',
          tokenCost: 5000,
        ),
        LimitedEventExchangeReward(
          creatureId: 'elden_ring_002',
          tokenCost: 3000,
        ),
        LimitedEventExchangeReward(
          creatureId: 'elden_ring_003',
          tokenCost: 2500,
        ),
        LimitedEventExchangeReward(
          creatureId: 'elden_ring_004',
          tokenCost: 1500,
        ),
        LimitedEventExchangeReward(
          creatureId: 'elden_ring_005',
          tokenCost: 1000,
        ),
      ],
    );
  }

  static final LimitedEvent eldenRingEvent = createEldenRingEvent(
    startAt: eldenRingStartAt,
  );

  // ============================================================
  // SOLO LEVELING LIMITED EVENT
  // RISE OF THE SHADOW MONARCH
  // ============================================================

  static const String soloLevelingId = 'solo_leveling_01';

  // 25 December 2026, 16:00 WIB (09:00 UTC).
  // Event berlangsung tepat 48 jam.
  static final DateTime soloLevelingStartAt = DateTime.utc(2026, 12, 25, 9, 0);

  static const int soloLevelingTicketGoldCost = 1000;

  // ------------------------------------------------------------
  // IGRIS - LEGENDARY
  // ------------------------------------------------------------

  static const Creature soloLevelingIgris = Creature(
    id: 'solo_leveling_001',
    name: 'Igris',
    description: 'The Blood-Red Commander. A loyal shadow knight who wields his blade with deadly precision.',
    rarity: Rarity.legendary,
    element: 'Dark',
    power: 9000,
    imagePath: 'assets/images/creatures/solo_leveling_igris.png',
    baseHp: 1250,
    baseAtk: 320,
    baseDef: 130,
    baseSpd: 70,
    primaryRole: CreatureRole.dps,
    secondaryRole: CreatureRole.support,
  );

  // ------------------------------------------------------------
  // BERU - DIVINE
  // ------------------------------------------------------------

  static const Creature soloLevelingBeru = Creature(
    id: 'solo_leveling_002',
    name: 'Beru',
    description: 'The Shadow Monarch’s Fierce Ant. A terrifying shadow soldier with overwhelming speed and destructive power.',
    rarity: Rarity.divine,
    element: 'Dark',
    power: 14000,
    imagePath: 'assets/images/creatures/solo_leveling_beru.png',
    baseHp: 1600,
    baseAtk: 360,
    baseDef: 140,
    baseSpd: 80,
    primaryRole: CreatureRole.dps,
    secondaryRole: CreatureRole.healer,
  );

  // ------------------------------------------------------------
  // BELLION - DIVINE
  // ------------------------------------------------------------

  static const Creature soloLevelingBellion = Creature(
    id: 'solo_leveling_003',
    name: 'Bellion',
    description: 'The Grand Marshal of Shadows. The oldest and most powerful servant of the Shadow Monarch.',
    rarity: Rarity.divine,
    element: 'Dark',
    power: 16000,
    imagePath: 'assets/images/creatures/solo_leveling_bellion.png',
    baseHp: 1700,
    baseAtk: 390,
    baseDef: 160,
    baseSpd: 75,
    primaryRole: CreatureRole.dps,
    secondaryRole: CreatureRole.support,
  );

  // ------------------------------------------------------------
  // ASHBORN - CELESTIAL
  // ------------------------------------------------------------

  static const Creature soloLevelingAshborn = Creature(
    id: 'solo_leveling_004',
    name: 'Ashborn',
    description: 'The Original Shadow Monarch. The King of the Dead who commands an endless army of shadows.',
    rarity: Rarity.celestial,
    element: 'Dark',
    power: 19500,
    imagePath: 'assets/images/creatures/solo_leveling_ashborn.png',
    baseHp: 1850,
    baseAtk: 430,
    baseDef: 165,
    baseSpd: 80,
    primaryRole: CreatureRole.dps,
    secondaryRole: CreatureRole.support,
  );

  // ------------------------------------------------------------
  // ANTARES - CELESTIAL
  // ------------------------------------------------------------

  static const Creature soloLevelingAntares = Creature(
    id: 'solo_leveling_005',
    name: 'Antares',
    description: 'The Monarch of Destruction. The Dragon King whose devastating power threatens the very existence of worlds.',
    rarity: Rarity.celestial,
    element: 'Fire',
    power: 20000,
    imagePath: 'assets/images/creatures/solo_leveling_antares.png',
    baseHp: 1900,
    baseAtk: 460,
    baseDef: 170,
    baseSpd: 65,
    primaryRole: CreatureRole.dps,
  );

  // ------------------------------------------------------------
  // SUNG JIN-WOO - CELESTIAL
  // ------------------------------------------------------------

  static const Creature soloLevelingSungJinWoo = Creature(
    id: 'solo_leveling_006',
    name: 'Sung Jin-Woo',
    description: 'The Shadow Monarch. The strongest hunter who transcended death and gained dominion over an endless shadow army.',
    rarity: Rarity.celestial,
    element: 'Dark',
    power: 20500,
    imagePath: 'assets/images/creatures/solo_leveling_sung_jin_woo.png',
    baseHp: 1750,
    baseAtk: 440,
    baseDef: 150,
    baseSpd: 90,
    primaryRole: CreatureRole.dps,
    secondaryRole: CreatureRole.support,
  );

  static const List<Creature> soloLevelingCreatures = [
    soloLevelingIgris,
    soloLevelingBeru,
    soloLevelingBellion,
    soloLevelingAshborn,
    soloLevelingAntares,
    soloLevelingSungJinWoo,
  ];

  // Summon Solo Leveling hanya menghasilkan Shadow Tokens.
  static const Map<Rarity, int> soloLevelingRarityWeights = {};

  // ------------------------------------------------------------
  // SOLO LEVELING EVENT CREATION
  // ------------------------------------------------------------

  static LimitedEvent createSoloLevelingEvent({required DateTime startAt}) {
    final utcStart = startAt.toUtc();

    return LimitedEvent(
      id: soloLevelingId,
      name: 'Solo Leveling: Rise of the Shadow Monarch',
      description: 'Gather Shadow Tokens and recruit the legendary shadows and Monarchs.',
      startAt: utcStart,
      endAt: utcStart.add(const Duration(hours: 48)),
      ticketGoldCost: soloLevelingTicketGoldCost,
      creatures: soloLevelingCreatures,
      rarityWeights: soloLevelingRarityWeights,
      featuredCreatureId: soloLevelingSungJinWoo.id,
      exchangeRewards: const [
        LimitedEventExchangeReward(
          creatureId: 'solo_leveling_001',
          tokenCost: 1000,
        ),
        LimitedEventExchangeReward(
          creatureId: 'solo_leveling_002',
          tokenCost: 2000,
        ),
        LimitedEventExchangeReward(
          creatureId: 'solo_leveling_003',
          tokenCost: 3000,
        ),
        LimitedEventExchangeReward(
          creatureId: 'solo_leveling_004',
          tokenCost: 4500,
        ),
        LimitedEventExchangeReward(
          creatureId: 'solo_leveling_005',
          tokenCost: 5000,
        ),
        LimitedEventExchangeReward(
          creatureId: 'solo_leveling_006',
          tokenCost: 6000,
        ),
      ],
    );
  }

  static final LimitedEvent soloLevelingEvent = createSoloLevelingEvent(
    startAt: soloLevelingStartAt,
  );

  // ============================================================
  // ETERNAL DAWN LIMITED EVENT
  // THE FIRST LIGHT
  // ============================================================

  static const String eternalDawnId = 'eternal_dawn_01';

  // Event Eternal Dawn dimulai 2 Januari 2027 pukul 12:00 WIB.
  // Waktu UTC: 2 Januari 2027 pukul 05:00.
  static final DateTime eternalDawnStartAt = DateTime.utc(2027, 1, 2, 5, 0, 0);

  static const int eternalDawnTicketGoldCost = 2500;
  static const int eternalDawnX5GoldCost = 10000;
  static const int vaeloraTokenCost = 10;

  // ------------------------------------------------------------
  // VAELORA - ETERNAL
  // ------------------------------------------------------------

  static const List<Creature> eternalDawnCreatures = [
    EternalCreatureData.vaelora,
  ];

  // Summon Eternal Dawn hanya menghasilkan Primordial Essence
  // dan memiliki peluang 0.3% untuk mendapatkan 1 Primordial Token.
  static const Map<Rarity, int> eternalDawnRarityWeights = {};

  // ------------------------------------------------------------
  // ETERNAL DAWN EVENT CREATION
  // ------------------------------------------------------------

  static LimitedEvent createEternalDawnEvent({required DateTime startAt}) {
    final utcStart = startAt.toUtc();

    return LimitedEvent(
      id: eternalDawnId,
      name: 'Eternal Dawn: The First Light',
      description:
          'Witness the awakening of Vaelora, the Goddess of '
          'the Eternal Wind. Gather Primordial Tokens and recruit '
          'the Eternal Goddess.',
      startAt: utcStart,
      endAt: utcStart.add(const Duration(hours: 72)),
      ticketGoldCost: eternalDawnTicketGoldCost,
      creatures: eternalDawnCreatures,
      rarityWeights: eternalDawnRarityWeights,
      featuredCreatureId: EternalCreatureData.vaelora.id,
      exchangeRewards: const [
        LimitedEventExchangeReward(
          creatureId: 'eternal_003',
          tokenCost: vaeloraTokenCost,
        ),
      ],
    );
  }

  static final LimitedEvent eternalDawnEvent = createEternalDawnEvent(
    startAt: eternalDawnStartAt,
  );

  // ============================================================
  // BEN 10 LIMITED EVENT
  // OMNITRIX AWAKENING
  // ============================================================

  static const String ben10Id = 'ben10_01';

  // 26 December 2026, 14:20 WIB (07:20 UTC).
  // Event berlangsung tepat 48 jam.
  static final DateTime ben10StartAt = DateTime.utc(2026, 12, 26, 7, 20);

  static const int ben10TicketGoldCost = 1000;

  // ------------------------------------------------------------
  // ALIEN X - CELESTIAL
  // ------------------------------------------------------------

  static const Creature ben10AlienX = Creature(
    id: 'ben10_001',
    name: 'Alien X',
    description:
        'The Celestial Supreme Being. A force capable of reshaping reality.',
    rarity: Rarity.celestial,
    element: 'Light',
    power: 21500,
    imagePath: 'assets/images/creatures/ben10_001.png',
    baseHp: 2000,
    baseAtk: 480,
    baseDef: 180,
    baseSpd: 75,
    primaryRole: CreatureRole.dps,
  );

  // ------------------------------------------------------------
  // FEEDBACK - DIVINE
  // ------------------------------------------------------------

  static const Creature ben10Feedback = Creature(
    id: 'ben10_002',
    name: 'Feedback',
    description: 'The energy absorber who turns enemy power into strength for his allies.',
    rarity: Rarity.divine,
    element: 'Lightning',
    power: 18000,
    imagePath: 'assets/images/creatures/ben10_002.png',
    baseHp: 1500,
    baseAtk: 280,
    baseDef: 135,
    baseSpd: 85,
    primaryRole: CreatureRole.support,
  );

  // ------------------------------------------------------------
  // ULTIMATE HUMUNGOUSAUR - DIVINE
  // ------------------------------------------------------------

  static const Creature ben10UltimateHumungousaur = Creature(
    id: 'ben10_003',
    name: 'Ultimate Humungousaur',
    description:
        'An ultimate evolved warrior with overwhelming physical strength.',
    rarity: Rarity.divine,
    element: 'Earth',
    power: 16500,
    imagePath: 'assets/images/creatures/ben10_003.png',
    baseHp: 1900,
    baseAtk: 420,
    baseDef: 170,
    baseSpd: 55,
    primaryRole: CreatureRole.dps,
  );

  // ------------------------------------------------------------
  // BIG CHILL - MYTHICAL
  // ------------------------------------------------------------

  static const Creature ben10BigChill = Creature(
    id: 'ben10_004',
    name: 'Big Chill',
    description:
        'A mysterious alien who commands freezing cold and spectral ice.',
    rarity: Rarity.mythical,
    element: 'Ice',
    power: 12000,
    imagePath: 'assets/images/creatures/ben10_004.png',
    baseHp: 1250,
    baseAtk: 300,
    baseDef: 110,
    baseSpd: 80,
    primaryRole: CreatureRole.dps,
  );

  // ------------------------------------------------------------
  // HEATBLAST - MYTHICAL
  // ------------------------------------------------------------

  static const Creature ben10Heatblast = Creature(
    id: 'ben10_005',
    name: 'Heatblast',
    description: 'A living flame warrior capable of unleashing devastating fire attacks.',
    rarity: Rarity.mythical,
    element: 'Fire',
    power: 10500,
    imagePath: 'assets/images/creatures/ben10_005.png',
    baseHp: 1100,
    baseAtk: 320,
    baseDef: 100,
    baseSpd: 65,
    primaryRole: CreatureRole.dps,
  );

  static const List<Creature> ben10Creatures = [
    ben10AlienX,
    ben10Feedback,
    ben10UltimateHumungousaur,
    ben10BigChill,
    ben10Heatblast,
  ];

  // Summon Ben 10 hanya menghasilkan Omnitrix Energy.
  static const Map<Rarity, int> ben10RarityWeights = {};

  // ------------------------------------------------------------
  // BEN 10 EVENT CREATION
  // ------------------------------------------------------------

  static LimitedEvent createBen10Event({required DateTime startAt}) {
    final utcStart = startAt.toUtc();

    return LimitedEvent(
      id: ben10Id,
      name: 'Ben 10: Omnitrix Awakening',
      description:
          'The Omnitrix has awakened. Summon legendary alien heroes '
          'from across the Ben 10 universe!',
      startAt: utcStart,
      endAt: utcStart.add(const Duration(hours: 48)),
      ticketGoldCost: ben10TicketGoldCost,
      creatures: ben10Creatures,
      rarityWeights: ben10RarityWeights,
      featuredCreatureId: ben10AlienX.id,
      exchangeRewards: const [
        LimitedEventExchangeReward(creatureId: 'ben10_001', tokenCost: 6500),
        LimitedEventExchangeReward(creatureId: 'ben10_002', tokenCost: 5000),
        LimitedEventExchangeReward(creatureId: 'ben10_003', tokenCost: 4000),
        LimitedEventExchangeReward(creatureId: 'ben10_004', tokenCost: 3000),
        LimitedEventExchangeReward(creatureId: 'ben10_005', tokenCost: 2000),
      ],
    );
  }

  static final LimitedEvent ben10Event = createBen10Event(
    startAt: ben10StartAt,
  );

  // ============================================================
  // LEVIATHAN'S DOMINION LIMITED EVENT
  // WHEN ANCIENT TERRORS RISE FROM THE ENDLESS DEEP
  // ============================================================

  static const String leviathansDominionId = 'leviathans_dominion_01';

  // 27 December 2026, 19:00 WIB (12:00 UTC).
  // Event berlangsung tepat 48 jam.
  static final DateTime leviathansDominionStartAt = DateTime.utc(
    2026,
    12,
    27,
    12,
    0,
  );

  static const int leviathansDominionTicketGoldCost = 1500;

  static const int leviathanTokenCost = 6000;
  static const int granMajaTokenCost = 4000;
  static const int megalodonTokenCost = 3500;
  static const int abyssalKrakenTokenCost = 2000;
  static const int ancientSeaBehemothTokenCost = 1500;

  // ------------------------------------------------------------
  // LEVIATHAN - CELESTIAL
  // ------------------------------------------------------------

  static const Creature leviathansDominionLeviathan = Creature(
    id: 'leviathans_dominion_001',
    name: 'Leviathan',
    description:
        'The Ancient Sea Sovereign. A colossal primordial terror whose '
        'presence commands the endless ocean and crushes all who challenge it.',
    rarity: Rarity.celestial,
    element: 'Water',
    power: 22000,
    imagePath: 'assets/images/creatures/leviathan.png',
    baseHp: 2600,
    baseAtk: 360,
    baseDef: 240,
    baseSpd: 48,
    primaryRole: CreatureRole.tank,
  );

  // ------------------------------------------------------------
  // GRAN MAJA - DIVINE
  // ------------------------------------------------------------

  static const Creature leviathansDominionGranMaja = Creature(
    id: 'leviathans_dominion_002',
    name: 'Gran Maja',
    description:
        'The Ancient Sea Titan. A legendary oceanic beast whose immense '
        'strength unleashes catastrophic tidal destruction.',
    rarity: Rarity.divine,
    element: 'Water',
    power: 19000,
    imagePath: 'assets/images/creatures/gran_maja.png',
    baseHp: 1900,
    baseAtk: 440,
    baseDef: 170,
    baseSpd: 55,
    primaryRole: CreatureRole.dps,
  );

  // ------------------------------------------------------------
  // MEGALODON - DIVINE
  // ------------------------------------------------------------

  static const Creature leviathansDominionMegalodon = Creature(
    id: 'leviathans_dominion_003',
    name: 'Megalodon',
    description:
        'The Primordial Predator. An ancient apex shark that hunts its '
        'prey with terrifying speed and devastating bite force.',
    rarity: Rarity.divine,
    element: 'Water',
    power: 18000,
    imagePath: 'assets/images/creatures/megalodon.png',
    baseHp: 1650,
    baseAtk: 470,
    baseDef: 140,
    baseSpd: 75,
    primaryRole: CreatureRole.dps,
  );

  // ------------------------------------------------------------
  // ABYSSAL KRAKEN - MYTHICAL
  // ------------------------------------------------------------

  static const Creature leviathansDominionAbyssalKraken = Creature(
    id: 'leviathans_dominion_004',
    name: 'Abyssal Kraken',
    description:
        'The Deep-Sea Nightmare. A monstrous tentacled entity that '
        'ensnares enemies and weakens their ability to fight.',
    rarity: Rarity.mythical,
    element: 'Water',
    power: 15000,
    imagePath: 'assets/images/creatures/abyssal_kraken.png',
    baseHp: 1550,
    baseAtk: 320,
    baseDef: 155,
    baseSpd: 52,
    primaryRole: CreatureRole.support,
  );

  // ------------------------------------------------------------
  // ANCIENT SEA BEHEMOTH - MYTHICAL
  // ------------------------------------------------------------

  static const Creature leviathansDominionAncientSeaBehemoth = Creature(
    id: 'leviathans_dominion_005',
    name: 'Ancient Sea Behemoth',
    description:
        'The Living Ocean Fortress. An ancient aquatic giant protected '
        'by an almost unbreakable shell and immense primordial vitality.',
    rarity: Rarity.mythical,
    element: 'Water',
    power: 14000,
    imagePath: 'assets/images/creatures/ancient_sea_behemoth.png',
    baseHp: 1900,
    baseAtk: 270,
    baseDef: 210,
    baseSpd: 38,
    primaryRole: CreatureRole.tank,
  );

  static const List<Creature> leviathansDominionCreatures = [
    leviathansDominionLeviathan,
    leviathansDominionGranMaja,
    leviathansDominionMegalodon,
    leviathansDominionAbyssalKraken,
    leviathansDominionAncientSeaBehemoth,
  ];

  // Summon Leviathan's Dominion hanya menghasilkan Leviathan Tokens.
  static const Map<Rarity, int> leviathansDominionRarityWeights = {};

  // ------------------------------------------------------------
  // LEVIATHAN'S DOMINION EVENT CREATION
  // ------------------------------------------------------------

  static LimitedEvent createLeviathansDominionEvent({
    required DateTime startAt,
  }) {
    final utcStart = startAt.toUtc();

    return LimitedEvent(
      id: leviathansDominionId,
      name: "Leviathan's Dominion",
      description:
          'When Ancient Terrors Rise from the Endless Deep. '
          'Gather Leviathan Tokens and claim five legendary sea monsters '
          'from the depths of the ancient ocean.',
      startAt: utcStart,
      endAt: utcStart.add(const Duration(hours: 48)),
      ticketGoldCost: leviathansDominionTicketGoldCost,
      creatures: leviathansDominionCreatures,
      rarityWeights: leviathansDominionRarityWeights,
      featuredCreatureId: leviathansDominionLeviathan.id,
      exchangeRewards: const [
        LimitedEventExchangeReward(
          creatureId: 'leviathans_dominion_001',
          tokenCost: leviathanTokenCost,
        ),
        LimitedEventExchangeReward(
          creatureId: 'leviathans_dominion_002',
          tokenCost: granMajaTokenCost,
        ),
        LimitedEventExchangeReward(
          creatureId: 'leviathans_dominion_003',
          tokenCost: megalodonTokenCost,
        ),
        LimitedEventExchangeReward(
          creatureId: 'leviathans_dominion_004',
          tokenCost: abyssalKrakenTokenCost,
        ),
        LimitedEventExchangeReward(
          creatureId: 'leviathans_dominion_005',
          tokenCost: ancientSeaBehemothTokenCost,
        ),
      ],
    );
  }

  static final LimitedEvent leviathansDominionEvent =
      createLeviathansDominionEvent(startAt: leviathansDominionStartAt);

  // ============================================================
  // ECLIPSE OF THE LOST SOULS LIMITED EVENT
  // THE LAST ECHOES OF THE DEPARTED
  // ============================================================

  static const String eclipseLostSoulsId = 'eclipse_lost_souls_01';

  // 28 December 2026, 00:00 WIB (27 December 2026, 17:00 UTC).
  // Event berlangsung tepat 48 jam.
  static final DateTime eclipseLostSoulsStartAt = DateTime.utc(
    2026,
    12,
    27,
    17,
    0,
  );

  static const int eclipseLostSoulsTicketGoldCost = 1000;
  static const int eclipseLostSoulsX5GoldCost = 5000;

  static const int kaelenTokenCost = 5;
  static const int nerissaTokenCost = 5;
  static const int orvathTokenCost = 5;

  // ------------------------------------------------------------
  // KAELEN - CELESTIAL SUPPORT
  // ------------------------------------------------------------

  static const Creature eclipseLostSoulsKaelen = Creature(
    id: 'eclipse_lost_souls_001',
    name: 'Kaelen',
    description:
        'The Ashen Bellkeeper. A solemn guardian whose ancient bell '
        'resonates through the veil of death, strengthening those who '
        'stand against the darkness.',
    rarity: Rarity.celestial,
    element: 'Dark',
    power: 23500,
    imagePath: 'assets/images/creatures/eclipse_kaelen.png',
    baseHp: 2200,
    baseAtk: 300,
    baseDef: 220,
    baseSpd: 55,
    primaryRole: CreatureRole.support,
  );

  // ------------------------------------------------------------
  // NERISSA - CELESTIAL HEALER
  // ------------------------------------------------------------

  static const Creature eclipseLostSoulsNerissa = Creature(
    id: 'eclipse_lost_souls_002',
    name: 'Nerissa',
    description:
        'The Tidebound Oracle. A mysterious seer who draws healing '
        'power from the eternal tides and guides lost souls back '
        'from the edge of oblivion.',
    rarity: Rarity.celestial,
    element: 'Water',
    power: 23500,
    imagePath: 'assets/images/creatures/eclipse_nerissa.png',
    baseHp: 2100,
    baseAtk: 330,
    baseDef: 190,
    baseSpd: 75,
    primaryRole: CreatureRole.healer,
  );

  // ------------------------------------------------------------
  // ORVATH - CELESTIAL MULTI-TARGET DPS
  // ------------------------------------------------------------

  static const Creature eclipseLostSoulsOrvath = Creature(
    id: 'eclipse_lost_souls_003',
    name: 'Orvath',
    description:
        'The Last Ferryman King. A forgotten sovereign who commands '
        'the passage between life and death, delivering judgment '
        'upon every soul that dares resist his final crossing.',
    rarity: Rarity.celestial,
    element: 'Dark',
    power: 23500,
    imagePath: 'assets/images/creatures/eclipse_orvath.png',
    baseHp: 1850,
    baseAtk: 500,
    baseDef: 160,
    baseSpd: 53,
    primaryRole: CreatureRole.dps,
  );

  static const List<Creature> eclipseLostSoulsCreatures = [
    eclipseLostSoulsKaelen,
    eclipseLostSoulsNerissa,
    eclipseLostSoulsOrvath,
  ];

  // Summon Eclipse of the Lost Souls menghasilkan Essence 1-50
  // dan memiliki peluang 0.1% untuk mendapatkan 1 Eclipse Token.
  // Rarity weights tidak digunakan oleh event ini.
  static const Map<Rarity, int> eclipseLostSoulsRarityWeights = {};

  // ------------------------------------------------------------
  // ECLIPSE OF THE LOST SOULS EVENT CREATION
  // ------------------------------------------------------------

  static LimitedEvent createEclipseLostSoulsEvent({required DateTime startAt}) {
    final utcStart = startAt.toUtc();

    return LimitedEvent(
      id: eclipseLostSoulsId,
      name: 'Eclipse of the Lost Souls',
      description:
          'When the final bell tolls beneath the eclipsed sky, '
          'gather Essence and rare Eclipse Tokens to recruit '
          'three Celestial guardians of the lost souls.',
      startAt: utcStart,
      endAt: utcStart.add(const Duration(hours: 48)),
      ticketGoldCost: eclipseLostSoulsTicketGoldCost,
      creatures: eclipseLostSoulsCreatures,
      rarityWeights: eclipseLostSoulsRarityWeights,
      featuredCreatureId: eclipseLostSoulsOrvath.id,
      exchangeRewards: const [
        LimitedEventExchangeReward(
          creatureId: 'eclipse_lost_souls_001',
          tokenCost: kaelenTokenCost,
        ),
        LimitedEventExchangeReward(
          creatureId: 'eclipse_lost_souls_002',
          tokenCost: nerissaTokenCost,
        ),
        LimitedEventExchangeReward(
          creatureId: 'eclipse_lost_souls_003',
          tokenCost: orvathTokenCost,
        ),
      ],
    );
  }

  static final LimitedEvent eclipseLostSoulsEvent = createEclipseLostSoulsEvent(
    startAt: eclipseLostSoulsStartAt,
  );

  // ============================================================
  // RENEGADE IMMORTAL LIMITED EVENT
  // PATH BEYOND HEAVEN
  // ============================================================

  static const String renegadeImmortalId = 'renegade_immortal_01';

  // 29 December 2026, 12:00 WIB (05:00 UTC).
  // Event berlangsung tepat 48 jam.
  static final DateTime renegadeImmortalStartAt = DateTime.utc(
    2026,
    12,
    29,
    5,
    0,
  );

  static const int renegadeImmortalTicketGoldCost = 2500;
  static const int renegadeImmortalX10GoldCost = 25000;

  static const int wangLinLifeDeathTokenCost = 2500;
  static const int liMuwanTokenCost = 3500;
  static const int situNanTokenCost = 4000;
  static const int wangLinAncientGodTokenCost = 6500;
  static const int tuoSenTokenCost = 7000;
  static const int wangLinAncientDaoTokenCost = 8000;

  // ------------------------------------------------------------
  // WANG LIN - LIFE AND DEATH DAO - MYTHICAL
  // ------------------------------------------------------------

  static const Creature renegadeWangLinLifeDeath = Creature(
    id: 'renegade_immortal_wang_lin_life_death',
    name: 'Wang Lin - Life and Death Dao',
    description:
        'The Daoist of Life and Death. A cultivator who comprehends '
        'the cycle of life, death, and reincarnation, wielding the '
        'power of Samsara against his enemies.',
    rarity: Rarity.mythical,
    element: 'Dark',
    power: 16000,
    imagePath: 'assets/images/creatures/wang_lin_life_and_death_dao.png',
    baseHp: 1500,
    baseAtk: 420,
    baseDef: 135,
    baseSpd: 70,
    primaryRole: CreatureRole.dps,
  );

  // ------------------------------------------------------------
  // WANG LIN - ANCIENT GOD 7-STAR - CELESTIAL
  // ------------------------------------------------------------

  static const Creature renegadeWangLinAncientGod = Creature(
    id: 'renegade_immortal_wang_lin_ancient_god',
    name: 'Wang Lin - Ancient God 7-Star',
    description:
        'The Seven-Star Ancient God. A supreme physical cultivator '
        'whose immense strength and ancient bloodline empower '
        'devastating strikes against powerful enemies.',
    rarity: Rarity.celestial,
    element: 'Light',
    power: 20500,
    imagePath: 'assets/images/creatures/wang_lin_ancient_god_7_star.png',
    baseHp: 2200,
    baseAtk: 460,
    baseDef: 190,
    baseSpd: 65,
    primaryRole: CreatureRole.dps,
  );

  // ------------------------------------------------------------
  // WANG LIN - ANCIENT DAO - CELESTIAL
  // ------------------------------------------------------------

  static const Creature renegadeWangLinAncientDao = Creature(
    id: 'renegade_immortal_wang_lin_ancient_dao',
    name: 'Wang Lin - Ancient Dao',
    description:
        'The Ancient Dao Sovereign. A cultivator who unites the '
        'powers of Ancient God, Ancient Demon, and Ancient '
        'Devil, suppressing all opposition with supreme Dao power.',
    rarity: Rarity.celestial,
    element: 'Dark',
    power: 22000,
    imagePath: 'assets/images/creatures/wang_lin_ancient_dao.png',
    baseHp: 2100,
    baseAtk: 520,
    baseDef: 180,
    baseSpd: 72,
    primaryRole: CreatureRole.dps,
    secondaryRole: CreatureRole.support,
  );

  // ------------------------------------------------------------
  // LI MUWAN - IMMORTAL ALCHEMIST - DIVINE
  // ------------------------------------------------------------

  static const Creature renegadeLiMuwan = Creature(
    id: 'renegade_immortal_li_muwan',
    name: 'Li Muwan - Immortal Alchemist',
    description:
        'The Immortal Alchemist. A gifted cultivator and Wang Lin’s '
        'beloved, whose mastery of alchemy and profound devotion '
        'bring healing and protection to her companions.',
    rarity: Rarity.divine,
    element: 'Nature',
    power: 18500,
    imagePath: 'assets/images/creatures/li_muwan_immortal_alchemist.png',
    baseHp: 2000,
    baseAtk: 300,
    baseDef: 180,
    baseSpd: 68,
    primaryRole: CreatureRole.healer,
    secondaryRole: CreatureRole.support,
  );

  // ------------------------------------------------------------
  // SITU NAN - ANCIENT MENTOR - DIVINE
  // ------------------------------------------------------------

  static const Creature renegadeSituNan = Creature(
    id: 'renegade_immortal_situ_nan',
    name: 'Situ Nan - Ancient Mentor',
    description:
        'The Ancient Immortal. A powerful and mysterious cultivator '
        'who guides Wang Lin through the path of cultivation, '
        'sharing his wisdom and formidable ancient techniques.',
    rarity: Rarity.divine,
    element: 'Dark',
    power: 17000,
    imagePath: 'assets/images/creatures/situ_nan_ancient_mentor.png',
    baseHp: 1750,
    baseAtk: 300,
    baseDef: 170,
    baseSpd: 75,
    primaryRole: CreatureRole.support,
  );

  // ------------------------------------------------------------
  // TUO SEN - EIGHT-STAR ANCIENT GOD - CELESTIAL
  // ------------------------------------------------------------

  static const Creature renegadeTuoSen = Creature(
    id: 'renegade_immortal_tuo_sen',
    name: 'Tuo Sen - Eight-Star Ancient God',
    description:
        'The Eight-Star Ancient God. A ruthless and terrifying '
        'ancient being whose overwhelming physical power and '
        'destructive fury threaten all who oppose him.',
    rarity: Rarity.celestial,
    element: 'Fire',
    power: 21500,
    imagePath: 'assets/images/creatures/tuo_sen_eight_star_ancient_god.png',
    baseHp: 2300,
    baseAtk: 500,
    baseDef: 200,
    baseSpd: 60,
    primaryRole: CreatureRole.dps,
  );

  static const List<Creature> renegadeImmortalCreatures = [
    renegadeWangLinLifeDeath,
    renegadeWangLinAncientGod,
    renegadeWangLinAncientDao,
    renegadeLiMuwan,
    renegadeSituNan,
    renegadeTuoSen,
  ];

  // ------------------------------------------------------------
  // BLEACH LIMITED EVENT
  // ------------------------------------------------------------

  // ------------------------------------------------------------
  // ICHIGO KUROSAKI - BANKAI (TENSA ZANGETSU) - MYTHICAL
  // ------------------------------------------------------------

  static const Creature bleachIchigoBankai = Creature(
    id: 'bleach_ichigo_bankai_tensa_zangetsu',
    name: 'Ichigo Kurosaki - Bankai',
    description:
        'The Substitute Soul Reaper who wields Tensa Zangetsu. '
        'In his Bankai form, Ichigo concentrates his immense '
        'spiritual power into overwhelming speed and devastating strikes.',
    rarity: Rarity.mythical,
    element: 'Light',
    power: 20000,
    imagePath: 'assets/images/creatures/bleach_ichigo_bankai.png',
    baseHp: 1850,
    baseAtk: 470,
    baseDef: 165,
    baseSpd: 76,
    primaryRole: CreatureRole.dps,
  );

  // ------------------------------------------------------------
  // ICHIGO KUROSAKI - FINAL GETSUGA TENSHO (MUGETSU) - CELESTIAL
  // ------------------------------------------------------------

  static const Creature bleachIchigoMugetsu = Creature(
    id: 'bleach_ichigo_mugetsu',
    name: 'Ichigo Kurosaki - Mugetsu',
    description:
        'The ultimate form of Ichigo’s Final Getsuga Tensho. '
        'By sacrificing his Soul Reaper powers, Ichigo unleashes '
        'an extraordinary force capable of devastating his enemies.',
    rarity: Rarity.celestial,
    element: 'Dark',
    power: 23000,
    imagePath: 'assets/images/creatures/bleach_ichigo_mugetsu.png',
    baseHp: 2200,
    baseAtk: 570,
    baseDef: 185,
    baseSpd: 84,
    primaryRole: CreatureRole.dps,
  );

  // ------------------------------------------------------------
  // ICHIGO KUROSAKI - TRUE BANKAI (TYBW) - CELESTIAL
  // ------------------------------------------------------------

  static const Creature bleachIchigoTrueBankai = Creature(
    id: 'bleach_ichigo_true_bankai_tybw',
    name: 'Ichigo Kurosaki - True Bankai',
    description:
        'The True Bankai of Ichigo Kurosaki, awakened during '
        'the Thousand-Year Blood War. Wielding his reforged '
        'Tensa Zangetsu, Ichigo unleashes tremendous spiritual '
        'power capable of overwhelming even the mightiest enemies.',
    rarity: Rarity.celestial,
    element: 'Light',
    power: 22500,
    imagePath: 'assets/images/creatures/bleach_ichigo_true_bankai_tybw.png',
    baseHp: 2150,
    baseAtk: 550,
    baseDef: 195,
    baseSpd: 80,
    primaryRole: CreatureRole.dps,
  );

  // ------------------------------------------------------------
  // SOSUKE AIZEN - CELESTIAL
  // ------------------------------------------------------------

  static const Creature bleachSosukeAizen = Creature(
    id: 'bleach_sosuke_aizen',
    name: 'Sosuke Aizen',
    description:
        'The former Captain of Squad 5 and master of Kyoka Suigetsu. '
        'Aizen possesses extraordinary spiritual power and '
        'overwhelming abilities capable of manipulating his enemies.',
    rarity: Rarity.celestial,
    element: 'Dark',
    power: 22800,
    imagePath: 'assets/images/creatures/bleach_sosuke_aizen.png',
    baseHp: 2300,
    baseAtk: 530,
    baseDef: 210,
    baseSpd: 78,
    primaryRole: CreatureRole.dps,
    secondaryRole: CreatureRole.support,
  );

  // ------------------------------------------------------------
  // YHWACH - CELESTIAL
  // ------------------------------------------------------------

  static const Creature bleachYhwach = Creature(
    id: 'bleach_yhwach',
    name: 'Yhwach',
    description:
        'The Father of the Quincy and ruler of the Wandenreich. '
        'Wielding the Almighty, Yhwach possesses terrifying '
        'spiritual power and the ability to perceive and alter the future.',
    rarity: Rarity.celestial,
    element: 'Dark',
    power: 23500,
    imagePath: 'assets/images/creatures/bleach_yhwach.png',
    baseHp: 2400,
    baseAtk: 600,
    baseDef: 220,
    baseSpd: 82,
    primaryRole: CreatureRole.dps,
    secondaryRole: CreatureRole.support,
  );

  // ------------------------------------------------------------
  // KISUKE URAHARA - DIVINE
  // ------------------------------------------------------------

  static const Creature bleachKisukeUrahara = Creature(
    id: 'bleach_kisuke_urahara',
    name: 'Kisuke Urahara',
    description:
        'The former Captain of Squad 12 and founder of the '
        'Shinigami Research and Development Institute. A brilliant '
        'strategist whose inventions and Benihime techniques '
        'provide powerful support in battle.',
    rarity: Rarity.divine,
    element: 'Nature',
    power: 21000,
    imagePath: 'assets/images/creatures/bleach_kisuke_urahara.png',
    baseHp: 2100,
    baseAtk: 350,
    baseDef: 185,
    baseSpd: 90,
    primaryRole: CreatureRole.support,
  );

  // ------------------------------------------------------------
  // RUKIA KUCHIKI - DIVINE
  // ------------------------------------------------------------

  static const Creature bleachRukiaKuchiki = Creature(
    id: 'bleach_rukia_kuchiki',
    name: 'Rukia Kuchiki',
    description:
        'The Soul Reaper of Squad 13 who wields Sode no Shirayuki. '
        'Her mastery of ice-based Zanpakuto techniques allows her '
        'to unleash devastating freezing attacks against her enemies.',
    rarity: Rarity.divine,
    element: 'Ice',
    power: 21000,
    imagePath: 'assets/images/creatures/bleach_rukia_kuchiki.png',
    baseHp: 1900,
    baseAtk: 470,
    baseDef: 160,
    baseSpd: 88,
    primaryRole: CreatureRole.dps,
  );

  // ------------------------------------------------------------
  // BLEACH CREATURE LIST
  // ------------------------------------------------------------

  static const List<Creature> bleachCreatures = [
    bleachIchigoBankai,
    bleachIchigoMugetsu,
    bleachIchigoTrueBankai,
    bleachSosukeAizen,
    bleachYhwach,
    bleachKisukeUrahara,
    bleachRukiaKuchiki,
  ];

  // ============================================================
  // BLEACH LIMITED EVENT CONFIGURATION
  // SOUL REAPER EMBLEM
  // ============================================================

  static const String bleachId = 'bleach_01';

  // 1 Januari 2027, 18:00 WIB (11:00 UTC).
  // Event berlangsung tepat 48 jam.
  static final DateTime bleachStartAt = DateTime.utc(2027, 1, 1, 11, 0);

  static const int bleachTicketGoldCost = 2500;
  static const int bleachX10GoldCost = 25000;

  // ------------------------------------------------------------
  // BLEACH EXCHANGE COSTS
  // ------------------------------------------------------------

  static const int bleachIchigoBankaiTokenCost = 3000;
  static const int bleachIchigoMugetsuTokenCost = 7000;
  static const int bleachIchigoTrueBankaiTokenCost = 6500;
  static const int bleachAizenTokenCost = 7000;
  static const int bleachYhwachTokenCost = 8000;
  static const int bleachUraharaTokenCost = 4000;
  static const int bleachRukiaTokenCost = 4000;

  // Summon BLEACH hanya menghasilkan Soul Reaper Emblem.
  static const Map<Rarity, int> bleachRarityWeights = {};

  // ------------------------------------------------------------
  // BLEACH EVENT CREATION
  // ------------------------------------------------------------

  static LimitedEvent createBleachEvent({required DateTime startAt}) {
    final utcStart = startAt.toUtc();

    return LimitedEvent(
      id: bleachId,
      name: 'BLEACH: Soul Reaper Emblem',
      description:
          'Enter the world of Soul Reapers, Quincy, and Zanpakuto. '
          'Gather Soul Reaper Emblems and recruit seven legendary '
          'warriors from the BLEACH universe.',
      startAt: utcStart,
      endAt: utcStart.add(const Duration(hours: 48)),
      ticketGoldCost: bleachTicketGoldCost,
      creatures: bleachCreatures,
      rarityWeights: bleachRarityWeights,
      featuredCreatureId: bleachYhwach.id,
      exchangeRewards: const [
        LimitedEventExchangeReward(
          creatureId: 'bleach_ichigo_bankai_tensa_zangetsu',
          tokenCost: bleachIchigoBankaiTokenCost,
        ),
        LimitedEventExchangeReward(
          creatureId: 'bleach_ichigo_mugetsu',
          tokenCost: bleachIchigoMugetsuTokenCost,
        ),
        LimitedEventExchangeReward(
          creatureId: 'bleach_ichigo_true_bankai_tybw',
          tokenCost: bleachIchigoTrueBankaiTokenCost,
        ),
        LimitedEventExchangeReward(
          creatureId: 'bleach_sosuke_aizen',
          tokenCost: bleachAizenTokenCost,
        ),
        LimitedEventExchangeReward(
          creatureId: 'bleach_yhwach',
          tokenCost: bleachYhwachTokenCost,
        ),
        LimitedEventExchangeReward(
          creatureId: 'bleach_kisuke_urahara',
          tokenCost: bleachUraharaTokenCost,
        ),
        LimitedEventExchangeReward(
          creatureId: 'bleach_rukia_kuchiki',
          tokenCost: bleachRukiaTokenCost,
        ),
      ],
    );
  }

  static final LimitedEvent bleachEvent = createBleachEvent(
    startAt: bleachStartAt,
  );

  // Summon Renegade Immortal hanya menghasilkan Renegade Tokens.
  static const Map<Rarity, int> renegadeImmortalRarityWeights = {};

  // ------------------------------------------------------------
  // RENEGADE IMMORTAL EVENT CREATION
  // ------------------------------------------------------------

  static LimitedEvent createRenegadeImmortalEvent({required DateTime startAt}) {
    final utcStart = startAt.toUtc();

    return LimitedEvent(
      id: renegadeImmortalId,
      name: 'Renegade Immortal: Path Beyond Heaven',
      description:
          'Walk the path beyond heaven with Wang Lin and the '
          'legendary cultivators of Renegade Immortal. Gather '
          'Renegade Tokens and recruit six powerful beings.',
      startAt: utcStart,
      endAt: utcStart.add(const Duration(hours: 48)),
      ticketGoldCost: renegadeImmortalTicketGoldCost,
      creatures: renegadeImmortalCreatures,
      rarityWeights: renegadeImmortalRarityWeights,
      featuredCreatureId: renegadeWangLinAncientDao.id,
      exchangeRewards: const [
        LimitedEventExchangeReward(
          creatureId: 'renegade_immortal_wang_lin_life_death',
          tokenCost: wangLinLifeDeathTokenCost,
        ),
        LimitedEventExchangeReward(
          creatureId: 'renegade_immortal_li_muwan',
          tokenCost: liMuwanTokenCost,
        ),
        LimitedEventExchangeReward(
          creatureId: 'renegade_immortal_situ_nan',
          tokenCost: situNanTokenCost,
        ),
        LimitedEventExchangeReward(
          creatureId: 'renegade_immortal_wang_lin_ancient_god',
          tokenCost: wangLinAncientGodTokenCost,
        ),
        LimitedEventExchangeReward(
          creatureId: 'renegade_immortal_tuo_sen',
          tokenCost: tuoSenTokenCost,
        ),
        LimitedEventExchangeReward(
          creatureId: 'renegade_immortal_wang_lin_ancient_dao',
          tokenCost: wangLinAncientDaoTokenCost,
        ),
      ],
    );
  }

  static final LimitedEvent renegadeImmortalEvent = createRenegadeImmortalEvent(
    startAt: renegadeImmortalStartAt,
  );
  // ============================================================
  // FRIEREN: BEYOND THE ETERNAL JOURNEY LIMITED EVENT
  // ============================================================

  static const String frierenId = 'frieren_01';

  // 2 Januari 2027, 18:00 WIB (11:00 UTC).
  // Event berlangsung tepat 48 jam.
  static final DateTime frierenStartAt = DateTime.utc(2027, 1, 2, 11, 0);

  static const int frierenTicketGoldCost = 2500;
  static const int frierenX10GoldCost = 25000;

  // ------------------------------------------------------------
  // FRIEREN - CELESTIAL
  // ------------------------------------------------------------
  static const Creature frieren = Creature(
    id: 'frieren_001',
    name: 'Frieren',
    description:
        'The Elven Mage. A legendary mage whose centuries of '
        'knowledge and mastery of ancient magic bring healing '
        'and protection to her companions.',
    rarity: Rarity.celestial,
    element: 'Light',
    power: 22500,
    imagePath: 'assets/images/creatures/frieren.png',
    baseHp: 2600,
    baseAtk: 450,
    baseDef: 260,
    baseSpd: 115,
    primaryRole: CreatureRole.healer,
    secondaryRole: CreatureRole.support,
  );

  // ------------------------------------------------------------
  // FERN - DIVINE
  // ------------------------------------------------------------
  static const Creature frierenFern = Creature(
    id: 'frieren_002',
    name: 'Fern',
    description:
        'The Disciple of Frieren. A talented young mage whose '
        'precise offensive and defensive magic supports her allies.',
    rarity: Rarity.divine,
    element: 'Wind',
    power: 20500,
    imagePath: 'assets/images/creatures/fern.png',
    baseHp: 2100,
    baseAtk: 550,
    baseDef: 190,
    baseSpd: 110,
    primaryRole: CreatureRole.support,
  );

  // ------------------------------------------------------------
  // HEITER - MYTHICAL
  // ------------------------------------------------------------
  static const Creature frierenHeiter = Creature(
    id: 'frieren_003',
    name: 'Heiter',
    description:
        'The Corrupt Priest. A former Hero Party member whose '
        'divine magic provides powerful healing to his companions.',
    rarity: Rarity.mythical,
    element: 'Light',
    power: 17500,
    imagePath: 'assets/images/creatures/heiter.png',
    baseHp: 2300,
    baseAtk: 400,
    baseDef: 220,
    baseSpd: 95,
    primaryRole: CreatureRole.healer,
  );

  // ------------------------------------------------------------
  // SERIE - MYTHICAL
  // ------------------------------------------------------------
  static const Creature frierenSerie = Creature(
    id: 'frieren_004',
    name: 'Serie',
    description:
        'The Great Mage. An ancient elven mage whose immense '
        'magical knowledge allows her to strengthen allies and '
        'suppress opposing forces.',
    rarity: Rarity.mythical,
    element: 'Wind',
    power: 16000,
    imagePath: 'assets/images/creatures/serie.png',
    baseHp: 1900,
    baseAtk: 480,
    baseDef: 170,
    baseSpd: 105,
    primaryRole: CreatureRole.support,
  );

  static const List<Creature> frierenCreatures = [
    frieren,
    frierenFern,
    frierenHeiter,
    frierenSerie,
  ];

  // Summon Frieren hanya menghasilkan Grimoire Tokens.
  static const Map<Rarity, int> frierenRarityWeights = {};

  // ------------------------------------------------------------
  // FRIEREN EVENT CREATION
  // ------------------------------------------------------------
  static LimitedEvent createFrierenEvent({required DateTime startAt}) {
    final utcStart = startAt.toUtc();

    return LimitedEvent(
      id: frierenId,
      name: 'Frieren: Beyond the Eternal Journey',
      description:
          'Journey beyond the end with Frieren and her companions. '
          'Gather Grimoire Tokens and recruit four legendary mages.',
      startAt: utcStart,
      endAt: utcStart.add(const Duration(hours: 48)),
      ticketGoldCost: frierenTicketGoldCost,
      creatures: frierenCreatures,
      rarityWeights: frierenRarityWeights,
      featuredCreatureId: frieren.id,
      exchangeRewards: const [
        LimitedEventExchangeReward(creatureId: 'frieren_001', tokenCost: 8500),
        LimitedEventExchangeReward(creatureId: 'frieren_002', tokenCost: 6000),
        LimitedEventExchangeReward(creatureId: 'frieren_003', tokenCost: 4000),
        LimitedEventExchangeReward(creatureId: 'frieren_004', tokenCost: 3000),
      ],
    );
  }

  static final LimitedEvent frierenEvent = createFrierenEvent(
    startAt: frierenStartAt,
  );

  // ------------------------------------------------------------
  // ALL EVENT CREATURES
  // ------------------------------------------------------------

  static const List<Creature> allEventCreatures = [
    ...ancientGodsCreatures,
    ...scpFoundationCreatures,
    ...eldenRingCreatures,
    ...soloLevelingCreatures,
    ...eternalDawnCreatures,
    ...ben10Creatures,
    ...leviathansDominionCreatures,
    ...eclipseLostSoulsCreatures,
    ...renegadeImmortalCreatures,
    ...bleachCreatures,
    ...frierenCreatures,
  ];
}
