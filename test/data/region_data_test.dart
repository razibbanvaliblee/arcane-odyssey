import 'package:flutter_test/flutter_test.dart';
import 'package:arcane_odyssey/data/region_data.dart';

void main() {
  group('RegionData', () {
    test('Contains all nine regions', () {
      expect(RegionData.getAll().length, 9);
      expect(RegionData.findById('forest_outskirts'), isNotNull);
      expect(RegionData.findById('ashen_volcano'), isNotNull);
      expect(RegionData.findById('frozen_abyss'), isNotNull);
      expect(RegionData.findById('abyssal_realm'), isNotNull);
      expect(RegionData.findById('the_cursed_hollow'), isNotNull);
      expect(RegionData.findById('eternal_autumn'), isNotNull);
      expect(RegionData.findById('shattered_nexus'), isNotNull);
      expect(RegionData.findById('ashen_dominion'), isNotNull);
      expect(RegionData.findById('abyssal_kingdom'), isNotNull);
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

    test('Frozen Abyss has correct configuration', () {
      final region = RegionData.findById('frozen_abyss')!;

      expect(region.name, 'Frozen Abyss');
      expect(region.difficulty, 'Hard');
      expect(region.bossId, 'boss_frozen_001');
      expect(region.bossName, 'Frostbound Dragon');
      expect(region.nextRegionId, 'abyssal_realm');
      expect(region.normalEnemyCount, 10);
      expect(region.winsRequiredForBoss, 10);
    });

    test('Abyssal Realm has correct configuration', () {
      final region = RegionData.findById('abyssal_realm')!;

      expect(region.name, 'Abyssal Realm');
      expect(region.difficulty, 'Extreme');
      expect(region.bossId, 'boss_abyssal_001');
      expect(region.bossName, 'Abyssal Overlord');
      expect(region.nextRegionId, 'the_cursed_hollow');
      expect(region.normalEnemyCount, 10);
      expect(region.winsRequiredForBoss, 10);
    });

    test('The Cursed Hollow has correct configuration', () {
      final region = RegionData.findById('the_cursed_hollow')!;

      expect(region.name, 'The Cursed Hollow');
      expect(region.difficulty, 'Nightmare');
      expect(region.bossId, 'boss_cursed_001');
      expect(region.bossName, 'The Eternal Reaper');
      expect(region.nextRegionId, 'eternal_autumn');
      expect(region.normalEnemyCount, 10);
      expect(region.winsRequiredForBoss, 10);
      expect(region.imagePath, 'assets/images/regions/the_cursed_hollow.png');
    });

    test('Eternal Autumn has correct configuration', () {
      final region = RegionData.findById('eternal_autumn')!;

      expect(region.name, 'Eternal Autumn');
      expect(region.difficulty, 'Nightmare+');
      expect(region.bossId, 'boss_autumn_001');
      expect(region.bossName, 'Sylvarion');
      expect(region.nextRegionId, 'shattered_nexus');
      expect(region.normalEnemyCount, 10);
      expect(region.winsRequiredForBoss, 10);
      expect(region.imagePath, 'assets/images/regions/eternal_autumn.png');
    });

    test('Shattered Nexus has correct configuration', () {
      final region = RegionData.findById('shattered_nexus')!;

      expect(region.name, 'Shattered Nexus');
      expect(region.difficulty, 'Transcendent');
      expect(region.bossId, 'boss_nexus_001');
      expect(region.bossName, 'Nexarion');
      expect(region.nextRegionId, 'ashen_dominion');
      expect(region.normalEnemyCount, 10);
      expect(region.winsRequiredForBoss, 10);
      expect(region.imagePath, 'assets/images/regions/shattered_nexus.png');
    });

    test('Ashen Dominion has correct configuration', () {
      final region = RegionData.findById('ashen_dominion')!;

      expect(region.name, 'Ashen Dominion');
      expect(region.difficulty, 'Cataclysm');
      expect(region.bossId, 'boss_ashen_001');
      expect(region.bossName, 'Vulkaroth');
      expect(region.nextRegionId, 'abyssal_kingdom');
      expect(region.normalEnemyCount, 10);
      expect(region.winsRequiredForBoss, 10);
      expect(region.imagePath, 'assets/images/regions/ashen_dominion.png');
    });

    test('Abyssal Kingdom has correct configuration', () {
      final region = RegionData.findById('abyssal_kingdom')!;

      expect(region.name, 'Abyssal Kingdom');
      expect(region.difficulty, 'Abyssal');
      expect(region.bossId, 'boss_kingdom_001');
      expect(region.bossName, 'Abyssal Sovereign');
      expect(region.nextRegionId, isNull);
      expect(region.normalEnemyCount, 10);
      expect(region.winsRequiredForBoss, 10);
      expect(region.imagePath, 'assets/images/regions/abyssal_kingdom.png');
    });

    test('Unknown Region returns null', () {
      expect(RegionData.findById('unknown_region'), isNull);
    });

    test('getAll returns an unmodifiable list', () {
      expect(
        () => RegionData.getAll().add(RegionData.findById('forest_outskirts')!),
        throwsUnsupportedError,
      );
    });
  });
}
