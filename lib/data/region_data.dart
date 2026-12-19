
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
      nextRegionId: null,
      normalEnemyCount: 10,
      winsRequiredForBoss: 10,
      imagePath: 'assets/images/regions/abyssal_realm.png',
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
