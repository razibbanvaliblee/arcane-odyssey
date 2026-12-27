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

    test('Frozen Abyss contains 10 enemies', () {
      expect(EnemyData.frozenAbyssEnemies.length, 10);
    });

    test('Abyssal Realm contains 10 enemies', () {
      expect(EnemyData.abyssalRealmEnemies.length, 10);
    });

    test('Abyssal Realm has correct rarity distribution', () {
      final enemies = EnemyData.abyssalRealmEnemies;

      expect(enemies.where((enemy) => enemy.rarity == 'Uncommon').length, 0);
      expect(enemies.where((enemy) => enemy.rarity == 'Rare').length, 2);
      expect(enemies.where((enemy) => enemy.rarity == 'Epic').length, 2);
      expect(enemies.where((enemy) => enemy.rarity == 'Legendary').length, 2);
      expect(enemies.where((enemy) => enemy.rarity == 'Mythical').length, 2);
      expect(enemies.where((enemy) => enemy.rarity == 'Divine').length, 2);
    });

    test('Abyssal Realm has correct enemy IDs', () {
      final expectedIds = List.generate(
        10,
        (index) => 'enemy_${(index + 27).toString().padLeft(3, '0')}',
      );

      final actualIds = EnemyData.abyssalRealmEnemies
          .map((enemy) => enemy.id)
          .toList();

      expect(actualIds, expectedIds);
    });

    test('Abyssal Realm enemies have correct configuration', () {
      final enemies = EnemyData.abyssalRealmEnemies;

      expect(enemies[0].name, 'Voidfang Stalker');
      expect(enemies[0].element, 'Dark');
      expect(enemies[0].rarity, 'Rare');
      expect(enemies[0].maxHp, 850);
      expect(enemies[0].attack, 105);
      expect(enemies[0].defense, 42);
      expect(enemies[0].speed, 42);

      expect(enemies[1].name, 'Dreadflame Hound');
      expect(enemies[1].element, 'Fire');
      expect(enemies[1].maxHp, 920);

      expect(enemies[2].name, 'Abyssal Dreadknight');
      expect(enemies[2].element, 'Dark');
      expect(enemies[2].maxHp, 1200);

      expect(enemies[3].name, 'Glacial Banshee');
      expect(enemies[3].element, 'Ice');
      expect(enemies[3].maxHp, 1100);

      expect(enemies[4].name, 'Voidscale Ravager');
      expect(enemies[4].rarity, 'Legendary');
      expect(enemies[4].maxHp, 1550);

      expect(enemies[5].name, 'Fallen Seraph');
      expect(enemies[5].element, 'Light');
      expect(enemies[5].maxHp, 1450);

      expect(enemies[6].name, 'Umbral Behemoth');
      expect(enemies[6].rarity, 'Mythical');
      expect(enemies[6].maxHp, 1950);

      expect(enemies[7].name, 'Netherflame Phoenix');
      expect(enemies[7].element, 'Fire');
      expect(enemies[7].maxHp, 1800);

      expect(enemies[8].name, 'Oblivion Sovereign');
      expect(enemies[8].rarity, 'Divine');
      expect(enemies[8].maxHp, 2500);

      expect(enemies[9].name, 'Luminae, Eternal Radiance');
      expect(enemies[9].element, 'Light');
      expect(enemies[9].maxHp, 2350);
      expect(enemies[9].attack, 230);
      expect(enemies[9].defense, 120);
      expect(enemies[9].speed, 52);
    });

    test('Ashen Volcano enemies all use Fire element', () {
      for (final enemy in EnemyData.ashenVolcanoEnemies) {
        expect(enemy.element, 'Fire');
      }
    });

    test('Region returns the correct enemy roster', () {
      expect(EnemyData.getEnemiesForRegion('forest_outskirts').length, 6);
      expect(EnemyData.getEnemiesForRegion('ashen_volcano').length, 10);
      expect(EnemyData.getEnemiesForRegion('frozen_abyss').length, 10);
      expect(EnemyData.getEnemiesForRegion('abyssal_realm').length, 10);
      expect(EnemyData.getEnemiesForRegion('the_cursed_hollow').length, 10);
      expect(EnemyData.getEnemiesForRegion('eternal_autumn').length, 10);
      expect(EnemyData.getEnemiesForRegion('shattered_nexus').length, 10);
      expect(EnemyData.getEnemiesForRegion('ashen_dominion').length, 10);
      expect(EnemyData.getEnemiesForRegion('abyssal_kingdom').length, 10);
    });

    test('Random Abyssal Realm enemies come from correct region', () {
      final enemies = EnemyData.getRandomEnemies(3, regionId: 'abyssal_realm');

      expect(enemies.length, 3);

      for (final enemy in enemies) {
        expect(
          EnemyData.abyssalRealmEnemies.any(
            (abyssalEnemy) => abyssalEnemy.id == enemy.id,
          ),
          isTrue,
        );
      }
    });

    test('Random Ashen Volcano enemies come from correct region', () {
      final enemies = EnemyData.getRandomEnemies(2, regionId: 'ashen_volcano');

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
      final enemies = EnemyData.getRandomEnemies(3, regionId: 'ashen_volcano');

      final uniqueIds = enemies.map((enemy) => enemy.id).toSet();

      expect(uniqueIds.length, enemies.length);
    });

    test('getAllEnemies contains 86 enemies', () {
      expect(EnemyData.getAllEnemies().length, 86);
    });

    test('findById finds enemies from all regions', () {
      expect(EnemyData.findById('enemy_001')?.name, 'Mossling');
      expect(EnemyData.findById('enemy_007')?.name, 'Cinderling');
      expect(EnemyData.findById('enemy_016')?.name, 'Infernal Sentinel');
      expect(EnemyData.findById('enemy_017')?.name, 'Icehorn Beast');
      expect(EnemyData.findById('enemy_026')?.name, 'Cryogenic Leviathan');
      expect(EnemyData.findById('enemy_027')?.name, 'Voidfang Stalker');

      expect(
        EnemyData.findById('enemy_036')?.name,
        'Luminae, Eternal Radiance',
      );
      expect(EnemyData.findById('enemy_047')?.name, 'Maple Fox');
      expect(EnemyData.findById('enemy_056')?.name, 'Crimson Wind Fox');
      expect(EnemyData.findById('enemy_057')?.name, 'Shardling');
      expect(EnemyData.findById('enemy_066')?.name, 'Reality Devourer');
      expect(EnemyData.findById('enemy_067')?.name, 'Cinder Wolf');
      expect(EnemyData.findById('enemy_076')?.name, 'Crimson Phoenix');
      expect(EnemyData.findById('enemy_077')?.name, 'Abyssal Wraith');
      expect(EnemyData.findById('enemy_086')?.name, 'Abyssal Executioner');
    });

    test('Eternal Autumn contains 10 enemies', () {
      final enemies = EnemyData.getEnemiesForRegion('eternal_autumn');

      expect(enemies.length, 10);
      expect(enemies.first.id, 'enemy_047');
      expect(enemies.last.id, 'enemy_056');

      final uniqueIds = enemies.map((enemy) => enemy.id).toSet();
      expect(uniqueIds.length, 10);
    });

    test('Shattered Nexus contains 10 enemies with correct IDs', () {
      final enemies = EnemyData.shatteredNexusEnemies;

      expect(enemies.length, 10);

      final expectedIds = List.generate(
        10,
        (index) => 'enemy_${(index + 57).toString().padLeft(3, '0')}',
      );

      expect(enemies.map((enemy) => enemy.id).toList(), expectedIds);
    });

    test('Random Shattered Nexus enemies come from correct region', () {
      final enemies = EnemyData.getRandomEnemies(
        3,
        regionId: 'shattered_nexus',
      );

      expect(enemies.length, 3);

      for (final enemy in enemies) {
        expect(
          EnemyData.shatteredNexusEnemies.any(
            (nexusEnemy) => nexusEnemy.id == enemy.id,
          ),
          isTrue,
        );
      }
    });

    test('Ashen Dominion contains 10 enemies with correct IDs', () {
      final enemies = EnemyData.ashenDominionEnemies;

      expect(enemies.length, 10);

      final expectedIds = List.generate(
        10,
        (index) => 'enemy_${(index + 67).toString().padLeft(3, '0')}',
      );

      expect(enemies.map((enemy) => enemy.id).toList(), expectedIds);
    });

    test('Ashen Dominion has correct enemy configuration', () {
      final enemies = EnemyData.ashenDominionEnemies;

      expect(enemies[0].name, 'Cinder Wolf');
      expect(enemies[0].element, 'Fire');
      expect(enemies[0].rarity, 'Common');
      expect(enemies[0].maxHp, 3200);
      expect(enemies[0].attack, 330);
      expect(enemies[0].defense, 120);
      expect(enemies[0].speed, 125);

      expect(enemies[1].name, 'Magma Golem');
      expect(enemies[1].element, 'Earth');
      expect(enemies[1].maxHp, 3600);

      expect(enemies[2].name, 'Ashen Harpy');
      expect(enemies[2].element, 'Wind');
      expect(enemies[2].rarity, 'Uncommon');

      expect(enemies[3].name, 'Obsidian Knight');
      expect(enemies[3].element, 'Dark');

      expect(enemies[4].name, 'Ember Scorpion');
      expect(enemies[4].rarity, 'Rare');

      expect(enemies[5].name, 'Volcanic Stag');
      expect(enemies[5].element, 'Earth');

      expect(enemies[6].name, 'Infernal Mantis');
      expect(enemies[6].rarity, 'Epic');

      expect(enemies[7].name, 'Ash Wraith');
      expect(enemies[7].element, 'Dark');

      expect(enemies[8].name, 'Molten Behemoth');
      expect(enemies[8].rarity, 'Legendary');

      expect(enemies[9].name, 'Crimson Phoenix');
      expect(enemies[9].rarity, 'Mythical');
      expect(enemies[9].maxHp, 9000);
      expect(enemies[9].attack, 680);
      expect(enemies[9].defense, 300);
      expect(enemies[9].speed, 155);
    });

    test('Random Ashen Dominion enemies come from correct region', () {
      final enemies = EnemyData.getRandomEnemies(3, regionId: 'ashen_dominion');

      expect(enemies.length, 3);

      for (final enemy in enemies) {
        expect(
          EnemyData.ashenDominionEnemies.any(
            (ashenEnemy) => ashenEnemy.id == enemy.id,
          ),
          isTrue,
        );
      }
    });
    // ============================================================
    // ABYSSAL KINGDOM
    // ============================================================

    test('Abyssal Kingdom contains 10 enemies with correct IDs', () {
      final enemies = EnemyData.abyssalKingdomEnemies;

      expect(enemies.length, 10);

      final expectedIds = List.generate(
        10,
        (index) => 'enemy_${(index + 77).toString().padLeft(3, '0')}',
      );

      expect(enemies.map((enemy) => enemy.id).toList(), expectedIds);
    });

    test('Abyssal Kingdom has correct enemy configuration', () {
      final enemies = EnemyData.abyssalKingdomEnemies;

      expect(enemies[0].name, 'Abyssal Wraith');
      expect(enemies[0].element, 'Dark');
      expect(enemies[0].rarity, 'Common');
      expect(enemies[0].maxHp, 3800);

      expect(enemies[1].name, 'Dreadclaw');
      expect(enemies[1].element, 'Water');

      expect(enemies[2].name, 'Drowned Knight');
      expect(enemies[2].element, 'Dark');

      expect(enemies[3].name, 'Void Eel');
      expect(enemies[3].element, 'Water');

      expect(enemies[4].name, 'Abyssal Jellyfiend');
      expect(enemies[4].rarity, 'Rare');

      expect(enemies[5].name, 'Sunken Golem');
      expect(enemies[5].element, 'Earth');

      expect(enemies[6].name, 'Abyssal Ravager');
      expect(enemies[6].rarity, 'Epic');

      expect(enemies[7].name, 'Mourning Siren');
      expect(enemies[7].element, 'Water');

      expect(enemies[8].name, 'Abyssal Serpent');
      expect(enemies[8].rarity, 'Legendary');

      expect(enemies[9].name, 'Abyssal Executioner');
      expect(enemies[9].rarity, 'Mythical');
      expect(enemies[9].maxHp, 9500);
      expect(enemies[9].attack, 820);
      expect(enemies[9].defense, 400);
      expect(enemies[9].speed, 125);
    });

    test('Random Abyssal Kingdom enemies come from correct region', () {
      final enemies = EnemyData.getRandomEnemies(
        3,
        regionId: 'abyssal_kingdom',
      );

      expect(enemies.length, 3);

      for (final enemy in enemies) {
        expect(
          EnemyData.abyssalKingdomEnemies.any(
            (abyssalEnemy) => abyssalEnemy.id == enemy.id,
          ),
          isTrue,
        );
      }
    });
    test('Unknown Region throws ArgumentError', () {
      expect(
        () => EnemyData.getEnemiesForRegion('unknown_region'),
        throwsArgumentError,
      );
    });
  });
}
