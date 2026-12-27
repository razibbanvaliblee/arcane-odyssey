import '../models/region_model.dart';

class RegionData {
  static const List<Region> regions = [
    Region(
      id: 'forest_outskirts',
      name: 'Forest Outskirts',
      description:
          'A mysterious forest filled with ancient creatures '
          'and forgotten magic.',
      difficulty: 'Easy',
      bossId: 'boss_forest_001',
      bossName: 'Ancient Treant',
      nextRegionId: 'ashen_volcano',
      normalEnemyCount: 6,
      winsRequiredForBoss: 10,
      imagePath: 'assets/images/regions/forest_outskirts.png',
    ),
    Region(
      id: 'ashen_volcano',
      name: 'Ashen Volcano',
      description:
          'A dangerous volcanic wasteland filled with scorching '
          'magma, ash storms, and powerful fire creatures.',
      difficulty: 'Medium',
      bossId: 'boss_volcano_001',
      bossName: 'Infernal Colossus',
      nextRegionId: 'frozen_abyss',
      normalEnemyCount: 10,
      winsRequiredForBoss: 10,
      imagePath: 'assets/images/regions/ashen_volcano.png',
    ),
    Region(
      id: 'frozen_abyss',
      name: 'Frozen Abyss',
      description:
          'A frozen wasteland buried beneath eternal blizzards, '
          'ancient glaciers, and terrifying ice creatures.',
      difficulty: 'Hard',
      bossId: 'boss_frozen_001',
      bossName: 'Frostbound Dragon',
      nextRegionId: 'abyssal_realm',
      normalEnemyCount: 10,
      winsRequiredForBoss: 10,
      imagePath: 'assets/images/regions/frozen_abyss.png',
    ),
    Region(
      id: 'abyssal_realm',
      name: 'Abyssal Realm',
      description:
          'A terrifying dimension filled with overwhelming void '
          'energy, where darkness consumes creatures of fire, '
          'ice, and light.',
      difficulty: 'Extreme',
      bossId: 'boss_abyssal_001',
      bossName: 'Abyssal Overlord',
      nextRegionId: 'the_cursed_hollow',
      normalEnemyCount: 10,
      winsRequiredForBoss: 10,
      imagePath: 'assets/images/regions/abyssal_realm.png',
    ),
    Region(
      id: 'the_cursed_hollow',
      name: 'The Cursed Hollow',
      description:
          'A haunted land of cursed forests, abandoned villages, '
          'ancient graveyards, and the eternal servants of death.',
      difficulty: 'Nightmare',
      bossId: 'boss_cursed_001',
      bossName: 'The Eternal Reaper',
      nextRegionId: 'eternal_autumn',
      normalEnemyCount: 10,
      winsRequiredForBoss: 10,
      imagePath: 'assets/images/regions/the_cursed_hollow.png',
    ),
    Region(
      id: 'eternal_autumn',
      name: 'Eternal Autumn',
      description:
          'An enchanted forest trapped in eternal autumn, '
          'where ancient nature spirits, golden beasts, '
          'and powerful guardians protect the eternal grove.',
      difficulty: 'Nightmare+',
      bossId: 'boss_autumn_001',
      bossName: 'Sylvarion',
      nextRegionId: 'shattered_nexus',
      normalEnemyCount: 10,
      winsRequiredForBoss: 10,
      imagePath: 'assets/images/regions/eternal_autumn.png',
    ),
    Region(
      id: 'shattered_nexus',
      name: 'Shattered Nexus',
      description:
          'A fractured ancient dimension filled with floating '
          'islands, shattered ruins, and powerful creatures '
          'born from unstable space and time.',
      difficulty: 'Transcendent',
      bossId: 'boss_nexus_001',
      bossName: 'Nexarion',
      nextRegionId: 'ashen_dominion',
      normalEnemyCount: 10,
      winsRequiredForBoss: 10,
      imagePath: 'assets/images/regions/shattered_nexus.png',
    ),
    Region(
      id: 'ashen_dominion',
      name: 'Ashen Dominion',
      description:
          'A fallen volcanic kingdom ruled by ancient fire, '
          'where obsidian fortresses rise above rivers of magma '
          'and endless storms of burning ash.',
      difficulty: 'Cataclysm',
      bossId: 'boss_ashen_001',
      bossName: 'Vulkaroth',
      nextRegionId: 'abyssal_kingdom',
      normalEnemyCount: 10,
      winsRequiredForBoss: 10,
      imagePath: 'assets/images/regions/ashen_dominion.png',
    ),
    Region(
      id: 'abyssal_kingdom',
      name: 'Abyssal Kingdom',
      description:
          'An ancient underwater kingdom buried beneath the '
          'endless abyss, filled with cursed sea creatures, '
          'forgotten ruins, and the power of a drowned monarch.',
      difficulty: 'Abyssal',
      bossId: 'boss_kingdom_001',
      bossName: 'Abyssal Sovereign',
      nextRegionId: null,
      normalEnemyCount: 10,
      winsRequiredForBoss: 10,
      imagePath: 'assets/images/regions/abyssal_kingdom.png',
    ),
  ];

  static Region? findById(String id) {
    for (final region in regions) {
      if (region.id == id) {
        return region;
      }
    }

    return null;
  }

  static List<Region> getAll() {
    return List.unmodifiable(regions);
  }
}
