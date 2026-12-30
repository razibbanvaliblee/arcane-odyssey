import 'package:flutter_test/flutter_test.dart';
import 'package:arcane_odyssey/services/creature_progression_service.dart';

void main() {
  group('CreatureProgressionService', () {
    group('requiredExpForNextLevel', () {
      test('Level 1 membutuhkan 11 EXP', () {
        expect(CreatureProgressionService.requiredExpForNextLevel(1), 11);
      });

      test('Level 149 membutuhkan 159 EXP', () {
        expect(CreatureProgressionService.requiredExpForNextLevel(149), 159);
      });

      test('Level 150 membutuhkan 160 EXP', () {
        expect(CreatureProgressionService.requiredExpForNextLevel(150), 160);
      });

      test('Level 199 membutuhkan 209 EXP', () {
        expect(CreatureProgressionService.requiredExpForNextLevel(199), 209);
      });

      test('Level 200 tidak membutuhkan EXP lagi', () {
        expect(CreatureProgressionService.requiredExpForNextLevel(200), 0);
      });

      test('Level 250 tidak membutuhkan EXP lagi', () {
        expect(CreatureProgressionService.requiredExpForNextLevel(250), 0);
      });
    });

    group('statMultiplier', () {
      test('Level 1 memiliki multiplier 1.0x', () {
        expect(CreatureProgressionService.statMultiplier(1), 1.0);
      });

      test('Level 150 memiliki multiplier 2.5x', () {
        expect(CreatureProgressionService.statMultiplier(150), 2.5);
      });

      test('Level 200 memiliki multiplier 3.0x', () {
        expect(CreatureProgressionService.statMultiplier(200), 3.0);
      });

      test('Level 201 memiliki multiplier 3.06x', () {
        expect(CreatureProgressionService.statMultiplier(201), 3.06);
      });

      test('Level 250 memiliki multiplier 6.0x', () {
        expect(CreatureProgressionService.statMultiplier(250), 6.0);
      });

      test('Level di bawah minimum menggunakan Level 1', () {
        expect(CreatureProgressionService.statMultiplier(0), 1.0);
      });

      test('Level di atas maksimum menggunakan Level 250', () {
        expect(CreatureProgressionService.statMultiplier(251), 6.0);
      });
    });

    group('scaleStat', () {
      test('Stat tidak berubah pada Level 1', () {
        expect(CreatureProgressionService.scaleStat(1300, 1), 1300);
      });

      test('Stat menjadi 2.5x pada Level 150', () {
        expect(CreatureProgressionService.scaleStat(1300, 150), 3250);
      });

      test('Stat menjadi 3.0x pada Level 200', () {
        expect(CreatureProgressionService.scaleStat(1300, 200), 3900);
      });

      test('Stat menjadi 6.0x pada Level 250', () {
        expect(CreatureProgressionService.scaleStat(1300, 250), 7800);
      });
    });

    group('addExp', () {
      test('EXP cukup untuk naik level', () {
        final result = CreatureProgressionService.addExp(
          currentLevel: 1,
          currentExp: 0,
          gainedExp: 11,
        );

        expect(result.level, 2);
        expect(result.exp, 0);
      });

      test('EXP tersisa dibawa ke level berikutnya', () {
        final result = CreatureProgressionService.addExp(
          currentLevel: 1,
          currentExp: 0,
          gainedExp: 25,
        );

        expect(result.level, 3);
        expect(result.exp, 2);
      });

      test('Bisa naik beberapa level sekaligus', () {
        final result = CreatureProgressionService.addExp(
          currentLevel: 1,
          currentExp: 0,
          gainedExp: 36,
        );

        expect(result.level, 4);
        expect(result.exp, 0);
      });

      test('Level 200 tidak menerima EXP tambahan', () {
        final result = CreatureProgressionService.addExp(
          currentLevel: 200,
          currentExp: 0,
          gainedExp: 500,
        );

        expect(result.level, 200);
        expect(result.exp, 0);
      });

      test('Level 250 tidak menerima EXP tambahan', () {
        final result = CreatureProgressionService.addExp(
          currentLevel: 250,
          currentExp: 0,
          gainedExp: 500,
        );

        expect(result.level, 250);
        expect(result.exp, 0);
      });

      test('Level 150 masih bisa naik hingga Level 151', () {
        final result = CreatureProgressionService.addExp(
          currentLevel: 150,
          currentExp: 0,
          gainedExp: 160,
        );

        expect(result.level, 151);
        expect(result.exp, 0);
      });

      test('EXP bisa menaikkan creature hingga Level 200', () {
        final result = CreatureProgressionService.addExp(
          currentLevel: 199,
          currentExp: 0,
          gainedExp: 209,
        );

        expect(result.level, 200);
        expect(result.exp, 0);
      });

      test('EXP tidak bisa menaikkan Level 200 menjadi 201', () {
        final result = CreatureProgressionService.addExp(
          currentLevel: 200,
          currentExp: 0,
          gainedExp: 10000,
        );

        expect(result.level, 200);
        expect(result.exp, 0);
      });
    });
  });
}
