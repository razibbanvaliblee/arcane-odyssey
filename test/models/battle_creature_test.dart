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
}
