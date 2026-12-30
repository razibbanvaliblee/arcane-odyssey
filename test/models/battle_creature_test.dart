import 'package:flutter_test/flutter_test.dart';
import 'package:arcane_odyssey/data/item_data.dart';
import 'package:arcane_odyssey/models/battle_creature.dart';

void main() {
  group('BattleCreature.fromCreature - Custom Base Stats', () {
    test('Noelara should use approved custom base stats', () {
      final creature = ItemData.creatures.firstWhere(
        (c) => c.id == 'creature_031',
      );

      final battleCreature = BattleCreature.fromCreature(creature);

      expect(battleCreature.maxHp, 1300);
      expect(battleCreature.currentHp, 1300);
      expect(battleCreature.attack, 260);
      expect(battleCreature.defense, 111);
      expect(battleCreature.speed, 44);
    });

    test('Frosthorn should use approved custom base stats', () {
      final creature = ItemData.creatures.firstWhere(
        (c) => c.id == 'creature_032',
      );

      final battleCreature = BattleCreature.fromCreature(creature);

      expect(battleCreature.maxHp, 1300);
      expect(battleCreature.currentHp, 1300);
      expect(battleCreature.attack, 260);
      expect(battleCreature.defense, 111);
      expect(battleCreature.speed, 44);
    });

    test('Krampus should use approved custom base stats', () {
      final creature = ItemData.creatures.firstWhere(
        (c) => c.id == 'creature_033',
      );

      final battleCreature = BattleCreature.fromCreature(creature);

      expect(battleCreature.maxHp, 1500);
      expect(battleCreature.currentHp, 1500);
      expect(battleCreature.attack, 300);
      expect(battleCreature.defense, 128);
      expect(battleCreature.speed, 51);
    });
  });

  group('BattleCreature.fromCreature - Custom Base Stats', () {
    test('Aetherion should use approved buffed base stats', () {
      final creature = ItemData.creatures.firstWhere(
        (c) => c.id == 'creature_030',
      );

      final battleCreature = BattleCreature.fromCreature(creature);

      expect(battleCreature.maxHp, 1650);
      expect(battleCreature.currentHp, 1650);
      expect(battleCreature.attack, 350);
      expect(battleCreature.defense, 150);
      expect(battleCreature.speed, 39);
    });
  });

  group('BattleCreature.fromCreature - Level 250 Scaling', () {
    test('Creature Level 200 memiliki stat 3.0x Base Stats', () {
      final creature = ItemData.creatures.firstWhere(
        (c) => c.id == 'creature_031',
      );

      final battleCreature = BattleCreature.fromCreature(creature, level: 200);

      expect(battleCreature.maxHp, 3900);
      expect(battleCreature.currentHp, 3900);
      expect(battleCreature.attack, 780);
      expect(battleCreature.defense, 333);
      expect(battleCreature.speed, 132);
    });

    test('Creature Level 250 memiliki stat 6.0x Base Stats', () {
      final creature = ItemData.creatures.firstWhere(
        (c) => c.id == 'creature_031',
      );

      final battleCreature = BattleCreature.fromCreature(creature, level: 250);

      expect(battleCreature.maxHp, 7800);
      expect(battleCreature.currentHp, 7800);
      expect(battleCreature.attack, 1560);
      expect(battleCreature.defense, 666);
      expect(battleCreature.speed, 264);
    });

    test('Level di atas 250 dibatasi ke Level 250', () {
      final creature = ItemData.creatures.firstWhere(
        (c) => c.id == 'creature_031',
      );

      final battleCreature = BattleCreature.fromCreature(creature, level: 300);

      expect(battleCreature.maxHp, 7800);
      expect(battleCreature.attack, 1560);
      expect(battleCreature.defense, 666);
      expect(battleCreature.speed, 264);
    });
  });
}
