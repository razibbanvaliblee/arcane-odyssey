import '../models/battle_creature.dart';

class EnemyData {
  // ============================================================
  // FOREST OUTSKIRTS
  // ============================================================

  static const List<BattleCreature> forestEnemies = [
    BattleCreature(
      id: 'enemy_001',
      name: 'Mossling',
      imagePath: 'assets/images/enemies/mossling.png',
      element: 'Nature',
      rarity: 'Common',
      maxHp: 100,
      currentHp: 100,
      attack: 18,
      defense: 8,
      speed: 16,
    ),
    BattleCreature(
      id: 'enemy_002',
      name: 'Ember Wolf',
      imagePath: 'assets/images/enemies/ember_wolf.png',
      element: 'Fire',
      rarity: 'Common',
      maxHp: 115,
      currentHp: 115,
      attack: 23,
      defense: 7,
      speed: 22,
    ),
    BattleCreature(
      id: 'enemy_003',
      name: 'Thornback',
      imagePath: 'assets/images/enemies/thornback.png',
      element: 'Nature',
      rarity: 'Uncommon',
      maxHp: 170,
      currentHp: 170,
      attack: 25,
      defense: 16,
      speed: 12,
    ),
    BattleCreature(
      id: 'enemy_004',
      name: 'Frostfang',
      imagePath: 'assets/images/enemies/frostfang.png',
      element: 'Ice',
      rarity: 'Uncommon',
      maxHp: 145,
      currentHp: 145,
      attack: 30,
      defense: 11,
      speed: 25,
    ),
    BattleCreature(
      id: 'enemy_005',
      name: 'Venom Stalker',
      imagePath: 'assets/images/enemies/venom_stalker.png',
      element: 'Dark',
      rarity: 'Rare',
      maxHp: 210,
      currentHp: 210,
      attack: 38,
      defense: 15,
      speed: 28,
    ),
    BattleCreature(
      id: 'enemy_006',
      name: 'Ancient Treant',
      imagePath: 'assets/images/enemies/ancient_treant.png',
      element: 'Nature',
      rarity: 'Rare',
      maxHp: 300,
      currentHp: 300,
      attack: 35,
      defense: 25,
      speed: 10,
    ),
  ];

  // ============================================================
  // ASHEN VOLCANO
  // ============================================================

  static const List<BattleCreature> ashenVolcanoEnemies = [
    BattleCreature(
      id: 'enemy_007',
      name: 'Cinderling',
      imagePath: 'assets/images/enemies/cinderling.png',
      element: 'Fire',
      rarity: 'Common',
      maxHp: 150,
      currentHp: 150,
      attack: 28,
      defense: 10,
      speed: 24,
    ),
    BattleCreature(
      id: 'enemy_008',
      name: 'Ash Hound',
      imagePath: 'assets/images/enemies/ash_hound.png',
      element: 'Fire',
      rarity: 'Common',
      maxHp: 175,
      currentHp: 175,
      attack: 32,
      defense: 9,
      speed: 30,
    ),
    BattleCreature(
      id: 'enemy_009',
      name: 'Emberwing',
      imagePath: 'assets/images/enemies/emberwing.png',
      element: 'Fire',
      rarity: 'Common',
      maxHp: 145,
      currentHp: 145,
      attack: 35,
      defense: 8,
      speed: 34,
    ),
    BattleCreature(
      id: 'enemy_010',
      name: 'Lava Beetle',
      imagePath: 'assets/images/enemies/lava_beetle.png',
      element: 'Fire',
      rarity: 'Uncommon',
      maxHp: 240,
      currentHp: 240,
      attack: 30,
      defense: 24,
      speed: 12,
    ),
    BattleCreature(
      id: 'enemy_011',
      name: 'Scorchfang',
      imagePath: 'assets/images/enemies/scorchfang.png',
      element: 'Fire',
      rarity: 'Uncommon',
      maxHp: 220,
      currentHp: 220,
      attack: 42,
      defense: 14,
      speed: 32,
    ),
    BattleCreature(
      id: 'enemy_012',
      name: 'Magma Brute',
      imagePath: 'assets/images/enemies/magma_brute.png',
      element: 'Fire',
      rarity: 'Uncommon',
      maxHp: 290,
      currentHp: 290,
      attack: 40,
      defense: 22,
      speed: 14,
    ),
    BattleCreature(
      id: 'enemy_013',
      name: 'Flame Wraith',
      imagePath: 'assets/images/enemies/flame_wraith.png',
      element: 'Fire',
      rarity: 'Rare',
      maxHp: 310,
      currentHp: 310,
      attack: 48,
      defense: 16,
      speed: 29,
    ),
    BattleCreature(
      id: 'enemy_014',
      name: 'Obsidian Golem',
      imagePath: 'assets/images/enemies/obsidian_golem.png',
      element: 'Fire',
      rarity: 'Rare',
      maxHp: 390,
      currentHp: 390,
      attack: 45,
      defense: 32,
      speed: 10,
    ),
    BattleCreature(
      id: 'enemy_015',
      name: 'Pyroclast Drake',
      imagePath: 'assets/images/enemies/pyroclast_drake.png',
      element: 'Fire',
      rarity: 'Rare',
      maxHp: 360,
      currentHp: 360,
      attack: 55,
      defense: 20,
      speed: 26,
    ),
    BattleCreature(
      id: 'enemy_016',
      name: 'Infernal Sentinel',
      imagePath: 'assets/images/enemies/infernal_sentinel.png',
      element: 'Fire',
      rarity: 'Epic',
      maxHp: 480,
      currentHp: 480,
      attack: 62,
      defense: 28,
      speed: 22,
    ),
  ];

  // ============================================================
  // FROZEN ABYSS
  // ============================================================

  static const List<BattleCreature> frozenAbyssEnemies = [
    BattleCreature(
      id: 'enemy_017',
      name: 'Icehorn Beast',
      imagePath: 'assets/images/enemies/icehorn_beast.png',
      element: 'Ice',
      rarity: 'Uncommon',
      maxHp: 310,
      currentHp: 310,
      attack: 48,
      defense: 25,
      speed: 18,
    ),
    BattleCreature(
      id: 'enemy_018',
      name: 'Blizzard Harpy',
      imagePath: 'assets/images/enemies/blizzard_harpy.png',
      element: 'Ice',
      rarity: 'Uncommon',
      maxHp: 270,
      currentHp: 270,
      attack: 55,
      defense: 16,
      speed: 38,
    ),
    BattleCreature(
      id: 'enemy_019',
      name: 'Frozen Sentinel',
      imagePath: 'assets/images/enemies/frozen_sentinel.png',
      element: 'Ice',
      rarity: 'Uncommon',
      maxHp: 380,
      currentHp: 380,
      attack: 50,
      defense: 34,
      speed: 12,
    ),
    BattleCreature(
      id: 'enemy_020',
      name: 'Crystal Basilisk',
      imagePath: 'assets/images/enemies/crystal_basilisk.png',
      element: 'Ice',
      rarity: 'Rare',
      maxHp: 400,
      currentHp: 400,
      attack: 62,
      defense: 25,
      speed: 27,
    ),
    BattleCreature(
      id: 'enemy_021',
      name: 'Abyssal Yeti',
      imagePath: 'assets/images/enemies/abyssal_yeti.png',
      element: 'Ice',
      rarity: 'Rare',
      maxHp: 480,
      currentHp: 480,
      attack: 65,
      defense: 32,
      speed: 16,
    ),
    BattleCreature(
      id: 'enemy_022',
      name: 'Frost Revenant',
      imagePath: 'assets/images/enemies/frost_revenant.png',
      element: 'Dark',
      rarity: 'Rare',
      maxHp: 430,
      currentHp: 430,
      attack: 70,
      defense: 24,
      speed: 30,
    ),
    BattleCreature(
      id: 'enemy_023',
      name: 'Glacial Behemoth',
      imagePath: 'assets/images/enemies/glacial_behemoth.png',
      element: 'Ice',
      rarity: 'Epic',
      maxHp: 600,
      currentHp: 600,
      attack: 78,
      defense: 42,
      speed: 14,
    ),
    BattleCreature(
      id: 'enemy_024',
      name: 'Permafrost Wyrm',
      imagePath: 'assets/images/enemies/permafrost_wyrm.png',
      element: 'Ice',
      rarity: 'Epic',
      maxHp: 650,
      currentHp: 650,
      attack: 85,
      defense: 35,
      speed: 32,
    ),
    BattleCreature(
      id: 'enemy_025',
      name: 'Borealis Titan',
      imagePath: 'assets/images/enemies/borealis_titan.png',
      element: 'Ice',
      rarity: 'Legendary',
      maxHp: 850,
      currentHp: 850,
      attack: 100,
      defense: 55,
      speed: 22,
    ),
    BattleCreature(
      id: 'enemy_026',
      name: 'Cryogenic Leviathan',
      imagePath: 'assets/images/enemies/cryogenic_leviathan.png',
      element: 'Water',
      rarity: 'Mythical',
      maxHp: 1100,
      currentHp: 1100,
      attack: 115,
      defense: 60,
      speed: 35,
    ),
  ];

  // ============================================================
  // ABYSSAL REALM
  // ============================================================

  static const List<BattleCreature> abyssalRealmEnemies = [
    BattleCreature(
      id: 'enemy_027',
      name: 'Voidfang Stalker',
      imagePath: 'assets/images/enemies/voidfang_stalker.png',
      element: 'Dark',
      rarity: 'Rare',
      maxHp: 850,
      currentHp: 850,
      attack: 105,
      defense: 42,
      speed: 42,
    ),
    BattleCreature(
      id: 'enemy_028',
      name: 'Dreadflame Hound',
      imagePath: 'assets/images/enemies/dreadflame_hound.png',
      element: 'Fire',
      rarity: 'Rare',
      maxHp: 920,
      currentHp: 920,
      attack: 112,
      defense: 45,
      speed: 36,
    ),
    BattleCreature(
      id: 'enemy_029',
      name: 'Abyssal Dreadknight',
      imagePath: 'assets/images/enemies/abyssal_dreadknight.png',
      element: 'Dark',
      rarity: 'Epic',
      maxHp: 1200,
      currentHp: 1200,
      attack: 125,
      defense: 72,
      speed: 24,
    ),
    BattleCreature(
      id: 'enemy_030',
      name: 'Glacial Banshee',
      imagePath: 'assets/images/enemies/glacial_banshee.png',
      element: 'Ice',
      rarity: 'Epic',
      maxHp: 1100,
      currentHp: 1100,
      attack: 132,
      defense: 58,
      speed: 40,
    ),
    BattleCreature(
      id: 'enemy_031',
      name: 'Voidscale Ravager',
      imagePath: 'assets/images/enemies/voidscale_ravager.png',
      element: 'Dark',
      rarity: 'Legendary',
      maxHp: 1550,
      currentHp: 1550,
      attack: 155,
      defense: 85,
      speed: 34,
    ),
    BattleCreature(
      id: 'enemy_032',
      name: 'Fallen Seraph',
      imagePath: 'assets/images/enemies/fallen_seraph.png',
      element: 'Light',
      rarity: 'Legendary',
      maxHp: 1450,
      currentHp: 1450,
      attack: 162,
      defense: 78,
      speed: 45,
    ),
    BattleCreature(
      id: 'enemy_033',
      name: 'Umbral Behemoth',
      imagePath: 'assets/images/enemies/umbral_behemoth.png',
      element: 'Dark',
      rarity: 'Mythical',
      maxHp: 1950,
      currentHp: 1950,
      attack: 185,
      defense: 110,
      speed: 26,
    ),
    BattleCreature(
      id: 'enemy_034',
      name: 'Netherflame Phoenix',
      imagePath: 'assets/images/enemies/netherflame_phoenix.png',
      element: 'Fire',
      rarity: 'Mythical',
      maxHp: 1800,
      currentHp: 1800,
      attack: 195,
      defense: 95,
      speed: 48,
    ),
    BattleCreature(
      id: 'enemy_035',
      name: 'Oblivion Sovereign',
      imagePath: 'assets/images/enemies/oblivion_sovereign.png',
      element: 'Dark',
      rarity: 'Divine',
      maxHp: 2500,
      currentHp: 2500,
      attack: 220,
      defense: 130,
      speed: 38,
    ),
    BattleCreature(
      id: 'enemy_036',
      name: 'Luminae, Eternal Radiance',
      imagePath: 'assets/images/enemies/luminae_eternal_radiance.png',
      element: 'Light',
      rarity: 'Divine',
      maxHp: 2350,
      currentHp: 2350,
      attack: 230,
      defense: 120,
      speed: 52,
    ),
  ];

  // ============================================================
  // THE CURSED HOLLOW
  // ============================================================

  static const List<BattleCreature> cursedHollowEnemies = [
    BattleCreature(
      id: 'enemy_037',
      name: 'Pumpkin Wraith',
      imagePath: 'assets/images/enemies/pumpkin_wraith.png',
      element: 'Dark',
      rarity: 'Common',
      maxHp: 1700,
      currentHp: 1700,
      attack: 210,
      defense: 84,
      speed: 84,
    ),
    BattleCreature(
      id: 'enemy_038',
      name: 'Hollow Skeleton',
      imagePath: 'assets/images/enemies/hollow_skeleton.png',
      element: 'Dark',
      rarity: 'Common',
      maxHp: 1840,
      currentHp: 1840,
      attack: 224,
      defense: 90,
      speed: 72,
    ),
    BattleCreature(
      id: 'enemy_039',
      name: 'Mourning Banshee',
      imagePath: 'assets/images/enemies/mourning_banshee.png',
      element: 'Dark',
      rarity: 'Uncommon',
      maxHp: 2400,
      currentHp: 2400,
      attack: 250,
      defense: 144,
      speed: 48,
    ),
    BattleCreature(
      id: 'enemy_040',
      name: 'Headless Rider',
      imagePath: 'assets/images/enemies/headless_rider.png',
      element: 'Dark',
      rarity: 'Uncommon',
      maxHp: 2200,
      currentHp: 2200,
      attack: 264,
      defense: 116,
      speed: 80,
    ),
    BattleCreature(
      id: 'enemy_041',
      name: 'Gravefang Beast',
      imagePath: 'assets/images/enemies/gravefang_beast.png',
      element: 'Dark',
      rarity: 'Rare',
      maxHp: 3100,
      currentHp: 3100,
      attack: 310,
      defense: 170,
      speed: 68,
    ),
    BattleCreature(
      id: 'enemy_042',
      name: 'Crimson Vampire',
      imagePath: 'assets/images/enemies/crimson_vampire.png',
      element: 'Dark',
      rarity: 'Rare',
      maxHp: 2900,
      currentHp: 2900,
      attack: 324,
      defense: 156,
      speed: 90,
    ),
    BattleCreature(
      id: 'enemy_043',
      name: 'Cursed Scarecrow',
      imagePath: 'assets/images/enemies/cursed_scarecrow.png',
      element: 'Dark',
      rarity: 'Epic',
      maxHp: 3900,
      currentHp: 3900,
      attack: 370,
      defense: 220,
      speed: 52,
    ),
    BattleCreature(
      id: 'enemy_044',
      name: 'Hexweaver Witch',
      imagePath: 'assets/images/enemies/hexweaver_witch.png',
      element: 'Dark',
      rarity: 'Epic',
      maxHp: 3600,
      currentHp: 3600,
      attack: 390,
      defense: 190,
      speed: 96,
    ),
    BattleCreature(
      id: 'enemy_045',
      name: 'Soul Reaper',
      imagePath: 'assets/images/enemies/soul_reaper.png',
      element: 'Dark',
      rarity: 'Legendary',
      maxHp: 5000,
      currentHp: 5000,
      attack: 440,
      defense: 260,
      speed: 76,
    ),
    BattleCreature(
      id: 'enemy_046',
      name: 'Dread Pumpkin King',
      imagePath: 'assets/images/enemies/dread_pumpkin_king.png',
      element: 'Dark',
      rarity: 'Legendary',
      maxHp: 4700,
      currentHp: 4700,
      attack: 460,
      defense: 240,
      speed: 104,
    ),
  ];

  // ============================================================
  // ETERNAL AUTUMN
  // ============================================================

  static const List<BattleCreature> eternalAutumnEnemies = [
    BattleCreature(
      id: 'enemy_047',
      name: 'Maple Fox',
      imagePath: 'assets/images/enemies/maple_fox.png',
      element: 'Nature',
      rarity: 'Common',
      maxHp: 2000,
      currentHp: 2000,
      attack: 235,
      defense: 100,
      speed: 88,
    ),
    BattleCreature(
      id: 'enemy_048',
      name: 'Pumpkin Golem',
      imagePath: 'assets/images/enemies/pumpkin_golem.png',
      element: 'Earth',
      rarity: 'Common',
      maxHp: 2500,
      currentHp: 2500,
      attack: 220,
      defense: 150,
      speed: 50,
    ),
    BattleCreature(
      id: 'enemy_049',
      name: 'Autumn Spirit',
      imagePath: 'assets/images/enemies/autumn_spirit.png',
      element: 'Wind',
      rarity: 'Uncommon',
      maxHp: 2450,
      currentHp: 2450,
      attack: 275,
      defense: 135,
      speed: 105,
    ),
    BattleCreature(
      id: 'enemy_050',
      name: 'Golden Owl',
      imagePath: 'assets/images/enemies/golden_owl.png',
      element: 'Light',
      rarity: 'Uncommon',
      maxHp: 2300,
      currentHp: 2300,
      attack: 290,
      defense: 125,
      speed: 112,
    ),
    BattleCreature(
      id: 'enemy_051',
      name: 'Acorn Knight',
      imagePath: 'assets/images/enemies/acorn_knight.png',
      element: 'Earth',
      rarity: 'Rare',
      maxHp: 3250,
      currentHp: 3250,
      attack: 335,
      defense: 185,
      speed: 76,
    ),
    BattleCreature(
      id: 'enemy_052',
      name: 'Amber Stag',
      imagePath: 'assets/images/enemies/amber_stag.png',
      element: 'Nature',
      rarity: 'Rare',
      maxHp: 3100,
      currentHp: 3100,
      attack: 350,
      defense: 165,
      speed: 100,
    ),
    BattleCreature(
      id: 'enemy_053',
      name: 'Leafblade Lynx',
      imagePath: 'assets/images/enemies/leafblade_lynx.png',
      element: 'Wind',
      rarity: 'Epic',
      maxHp: 3850,
      currentHp: 3850,
      attack: 405,
      defense: 195,
      speed: 118,
    ),
    BattleCreature(
      id: 'enemy_054',
      name: 'Blooming Mushroom',
      imagePath: 'assets/images/enemies/blooming_mushroom.png',
      element: 'Nature',
      rarity: 'Epic',
      maxHp: 4200,
      currentHp: 4200,
      attack: 380,
      defense: 245,
      speed: 62,
    ),
    BattleCreature(
      id: 'enemy_055',
      name: 'Harvest Treant',
      imagePath: 'assets/images/enemies/harvest_treant.png',
      element: 'Earth',
      rarity: 'Legendary',
      maxHp: 5200,
      currentHp: 5200,
      attack: 470,
      defense: 285,
      speed: 72,
    ),
    BattleCreature(
      id: 'enemy_056',
      name: 'Crimson Wind Fox',
      imagePath: 'assets/images/enemies/crimson_wind_fox.png',
      element: 'Fire',
      rarity: 'Legendary',
      maxHp: 4900,
      currentHp: 4900,
      attack: 495,
      defense: 250,
      speed: 125,
    ),
  ];

  // ============================================================
  // REGION HELPERS
  // ============================================================

  static List<BattleCreature> getEnemiesForRegion(String regionId) {
    switch (regionId) {
      case 'forest_outskirts':
        return forestEnemies;

      case 'ashen_volcano':
        return ashenVolcanoEnemies;

      case 'frozen_abyss':
        return frozenAbyssEnemies;

      case 'abyssal_realm':
        return abyssalRealmEnemies;

      case 'the_cursed_hollow':
        return cursedHollowEnemies;

      case 'eternal_autumn':
        return eternalAutumnEnemies;

      default:
        throw ArgumentError('Region tidak dikenal: $regionId');
    }
  }

  static List<BattleCreature> getAllEnemies() {
    return [
      ...forestEnemies,
      ...ashenVolcanoEnemies,
      ...frozenAbyssEnemies,
      ...abyssalRealmEnemies,
      ...cursedHollowEnemies,
      ...eternalAutumnEnemies,
    ];
  }

  static BattleCreature? findById(String id) {
    for (final enemy in getAllEnemies()) {
      if (enemy.id == id) {
        return enemy;
      }
    }

    return null;
  }

  static List<BattleCreature> getRandomEnemies(
    int count, {
    String regionId = 'forest_outskirts',
  }) {
    final enemies = List<BattleCreature>.from(getEnemiesForRegion(regionId));

    enemies.shuffle();

    final selectedCount = count.clamp(1, 3);

    return enemies.take(selectedCount).toList();
  }
}
