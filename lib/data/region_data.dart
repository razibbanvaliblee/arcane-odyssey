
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
      normalEnemyCount: 10,
      winsRequiredForBoss: 10,
      imagePath: 'assets/images/regions/forest_outskirts.png',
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
