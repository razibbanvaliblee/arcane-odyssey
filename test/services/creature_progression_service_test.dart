
import 'package:flutter_test/flutter_test.dart';
import 'package:arcane_odyssey/services/creature_progression_service.dart';

void main() {
  group('CreatureProgressionService', () {
    group('requiredExpForNextLevel', () {
      test('Level 1 membutuhkan 11 EXP', () {
        expect(
          CreatureProgressionService.requiredExpForNextLevel(1),
          11,
        );
      });

      test('Level 149 membutuhkan 159 EXP', () {
        expect(
          CreatureProgressionService.requiredExpForNextLevel(149),
          159,
        );
      });

      test('Level 150 tidak membutuhkan EXP lagi', () {
        expect(
          CreatureProgressionService.requiredExpForNextLevel(150),
          0,
        );
      });
    });

    group('statMultiplier', () {
      test('Level 1 memiliki multiplier 1.0x', () {
        expect(
          CreatureProgressionService.statMultiplier(1),
          1.0,
        );
      });

      test('Level 150 memiliki multiplier 2.5x', () {
        expect(
          CreatureProgressionService.statMultiplier(150),
          2.5,
        );
      });
    });

    group('scaleStat', () {
      test('Stat tidak berubah pada Level 1', () {
        expect(
          CreatureProgressionService.scaleStat(1300, 1),
          1300,
        );
      });

      test('Stat menjadi 2.5x pada Level 150', () {
        expect(
          CreatureProgressionService.scaleStat(1300, 150),
          3250,
        );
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

      test('Level 150 tidak menerima EXP tambahan', () {
        final result = CreatureProgressionService.addExp(
          currentLevel: 150,
          currentExp: 0,
          gainedExp: 500,
        );

        expect(result.level, 150);
        expect(result.exp, 0);
      });
    });
  });
}
