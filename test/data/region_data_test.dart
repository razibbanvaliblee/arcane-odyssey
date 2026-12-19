
import 'package:flutter_test/flutter_test.dart';
import 'package:arcane_odyssey/data/region_data.dart';

void main() {
  group('RegionData', () {
    test('Contains Forest Outskirts and Ashen Volcano', () {
      expect(RegionData.getAll().length, 2);
      expect(RegionData.findById('forest_outskirts'), isNotNull);
      expect(RegionData.findById('ashen_volcano'), isNotNull);
    });

    test('Forest Outskirts has correct configuration', () {
      final region = RegionData.findById('forest_outskirts')!;

      expect(region.name, 'Forest Outskirts');
      expect(region.difficulty, 'Easy');
      expect(region.bossId, 'boss_forest_001');
      expect(region.bossName, 'Ancient Treant');
      expect(region.nextRegionId, 'ashen_volcano');
      expect(region.normalEnemyCount, 6);
      expect(region.winsRequiredForBoss, 10);
    });

    test('Ashen Volcano has correct configuration', () {
      final region = RegionData.findById('ashen_volcano')!;

      expect(region.name, 'Ashen Volcano');
      expect(region.difficulty, 'Medium');
      expect(region.bossId, 'boss_volcano_001');
      expect(region.bossName, 'Infernal Colossus');
      expect(region.nextRegionId, 'frozen_abyss');
      expect(region.normalEnemyCount, 10);
      expect(region.winsRequiredForBoss, 10);
    });

    test('Unknown Region returns null', () {
      expect(RegionData.findById('unknown_region'), isNull);
    });

    test('getAll returns an unmodifiable list', () {
      expect(
        () => RegionData.getAll().add(
          RegionData.findById('forest_outskirts')!,
        ),
        throwsUnsupportedError,
      );
    });
  });
}
