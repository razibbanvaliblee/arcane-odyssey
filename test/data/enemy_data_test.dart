
import 'package:flutter_test/flutter_test.dart';
import 'package:arcane_odyssey/data/enemy_data.dart';

void main() {
  group('EnemyData', () {
    test('Forest Outskirts contains 6 enemies', () {
      expect(EnemyData.forestEnemies.length, 6);
    });

    test('Ashen Volcano contains 10 enemies', () {
      expect(EnemyData.ashenVolcanoEnemies.length, 10);
    });

    test('Ashen Volcano enemies all use Fire element', () {
      for (final enemy in EnemyData.ashenVolcanoEnemies) {
        expect(enemy.element, 'Fire');
      }
    });

    test('Region returns the correct enemy roster', () {
      expect(
        EnemyData.getEnemiesForRegion('forest_outskirts').length,
        6,
      );

      expect(
        EnemyData.getEnemiesForRegion('ashen_volcano').length,
        10,
      );
    });

    test('Random Ashen Volcano enemies come from correct region', () {
      final enemies = EnemyData.getRandomEnemies(
        2,
        regionId: 'ashen_volcano',
      );

      expect(enemies.length, 2);

      for (final enemy in enemies) {
        expect(
          EnemyData.ashenVolcanoEnemies.any(
            (volcanoEnemy) => volcanoEnemy.id == enemy.id,
          ),
          isTrue,
        );
      }
    });

    test('Random enemies contain no duplicates', () {
      final enemies = EnemyData.getRandomEnemies(
        3,
        regionId: 'ashen_volcano',
      );

      final uniqueIds = enemies.map((enemy) => enemy.id).toSet();

      expect(uniqueIds.length, enemies.length);
    });

    test('findById finds enemies from both regions', () {
      expect(EnemyData.findById('enemy_001')?.name, 'Mossling');
      expect(EnemyData.findById('enemy_007')?.name, 'Cinderling');
      expect(EnemyData.findById('enemy_016')?.name, 'Infernal Sentinel');
    });

    test('Unknown Region throws ArgumentError', () {
      expect(
        () => EnemyData.getEnemiesForRegion('unknown_region'),
        throwsArgumentError,
      );
    });
  });
}
