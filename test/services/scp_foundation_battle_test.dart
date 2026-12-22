import 'package:flutter_test/flutter_test.dart';

import 'package:arcane_odyssey/data/creature_skill_data.dart';
import 'package:arcane_odyssey/models/battle_creature.dart';
import 'package:arcane_odyssey/models/battle_model.dart';
import 'package:arcane_odyssey/models/battle_skill.dart';
import 'package:arcane_odyssey/models/battle_status_effect.dart';
import 'package:arcane_odyssey/services/battle_service.dart';

BattleCreature makeCreature({
  required String id,
  required String name,
  int hp = 1000,
  int? currentHp,
  int attack = 200,
  int defense = 100,
  int speed = 50,
}) {
  return BattleCreature(
    id: id,
    name: name,
    imagePath: '',
    element: 'Fire',
    rarity: 'Divine',
    maxHp: hp,
    currentHp: currentHp ?? hp,
    attack: attack,
    defense: defense,
    speed: speed,
  );
}

bool hasStatEffect(
  BattleModel battle, {
  required String targetId,
  required SkillStat stat,
  required double multiplier,
}) {
  return battle.statusEffects.any(
    (effect) =>
        effect.targetCreatureId == targetId &&
        effect.effectType == BattleEffectType.statModifier &&
        effect.affectedStat == stat &&
        effect.statMultiplier == multiplier,
  );
}

bool hasMark(BattleModel battle, String targetId, String markId) {
  return battle.statusEffects.any(
    (effect) =>
        effect.targetCreatureId == targetId &&
        effect.effectType == BattleEffectType.mark &&
        effect.effectKey == markId,
  );
}

void main() {
  group('SCP Foundation - Battle Integration', () {
    test('SCP-682 Signature memberikan Defense buff kepada dirinya', () {
      final scp = makeCreature(
        id: 'scp_foundation_001',
        name: 'SCP-682',
        defense: 175,
      );
      final enemy = makeCreature(id: 'enemy_001', name: 'Enemy');

      final battle = BattleModel(playerTeam: [scp], enemyTeam: [enemy]);

      final skill = CreatureSkillData.getSignatureSkill('scp_foundation_001')!;

      final result = BattleService.useSkill(
        battle: battle,
        attackerId: scp.id,
        targetId: enemy.id,
        skill: skill,
      );

      expect(
        hasStatEffect(
          result,
          targetId: scp.id,
          stat: SkillStat.defense,
          multiplier: 0.25,
        ),
        isTrue,
      );

      expect(result.playerTeam.first.signatureCooldown, 2);
      expect(result.enemyTeam.first.currentHp, lessThan(enemy.maxHp));
    });

    test('SCP-682 Ultimate memberikan Defense debuff kepada semua musuh', () {
      final scp = makeCreature(id: 'scp_foundation_001', name: 'SCP-682');
      final enemies = [
        makeCreature(id: 'enemy_001', name: 'Enemy 1'),
        makeCreature(id: 'enemy_002', name: 'Enemy 2'),
      ];

      final battle = BattleModel(playerTeam: [scp], enemyTeam: enemies);

      final skill = CreatureSkillData.getUltimateSkill('scp_foundation_001')!;

      final result = BattleService.useSkill(
        battle: battle,
        attackerId: scp.id,
        targetId: enemies.first.id,
        skill: skill,
        availableEssence: 125,
      );

      for (final enemy in enemies) {
        expect(
          hasStatEffect(
            result,
            targetId: enemy.id,
            stat: SkillStat.defense,
            multiplier: -0.20,
          ),
          isTrue,
        );
      }

      expect(result.playerTeam.first.ultimateCooldown, 4);
    });

    test('SCP-096 Signature memberikan Mark dan Speed buff', () {
      final scp = makeCreature(
        id: 'scp_foundation_002',
        name: 'SCP-096',
        speed: 65,
      );
      final enemy = makeCreature(id: 'enemy_001', name: 'Enemy');

      final battle = BattleModel(playerTeam: [scp], enemyTeam: [enemy]);

      final skill = CreatureSkillData.getSignatureSkill('scp_foundation_002')!;

      final result = BattleService.useSkill(
        battle: battle,
        attackerId: scp.id,
        targetId: enemy.id,
        skill: skill,
      );

      expect(hasMark(result, enemy.id, 'scp096_mark'), isTrue);

      expect(
        hasStatEffect(
          result,
          targetId: scp.id,
          stat: SkillStat.speed,
          multiplier: 0.20,
        ),
        isTrue,
      );
    });

    test('SCP-096 Ultimate mendapatkan bonus terhadap target dengan Mark', () {
      final scp = makeCreature(id: 'scp_foundation_002', name: 'SCP-096');
      final enemy = makeCreature(
        id: 'enemy_001',
        name: 'Marked Enemy',
        hp: 2000,
      );

      final battle = BattleModel(playerTeam: [scp], enemyTeam: [enemy]);

      final signature = CreatureSkillData.getSignatureSkill(
        'scp_foundation_002',
      )!;
      final ultimate = CreatureSkillData.getUltimateSkill(
        'scp_foundation_002',
      )!;

      final markedBattle = BattleService.useSkill(
        battle: battle,
        attackerId: scp.id,
        targetId: enemy.id,
        skill: signature,
      );

      final result = BattleService.useSkill(
        battle: markedBattle,
        attackerId: scp.id,
        targetId: enemy.id,
        skill: ultimate,
        availableEssence: 75,
      );

      expect(hasMark(result, enemy.id, 'scp096_mark'), isTrue);
      expect(result.playerTeam.first.ultimateCooldown, 4);

      final damageWithMark = BattleService.calculateDamage(
        attacker: result.playerTeam.first,
        defender: result.enemyTeam.first,
        battle: markedBattle,
        skillMultiplier: ultimate.powerMultiplier,
        defenseIgnoreRatio: ultimate.defenseIgnoreRatio,
        bonusDamageAgainstMarked: ultimate.bonusDamageAgainstMarked,
        requiredMarkId: ultimate.requiredMarkId,
      );

      final damageWithoutMark = BattleService.calculateDamage(
        attacker: result.playerTeam.first,
        defender: result.enemyTeam.first,
        battle: markedBattle,
        skillMultiplier: ultimate.powerMultiplier,
        defenseIgnoreRatio: ultimate.defenseIgnoreRatio,
      );

      expect(damageWithMark, greaterThan(damageWithoutMark));
    });

    test('SCP-001 Signature memberikan Crimson Mark dan ATK debuff AoE', () {
      final scp = makeCreature(
        id: 'scp_foundation_003',
        name: 'The Scarlet King',
      );
      final enemies = [
        makeCreature(id: 'enemy_001', name: 'Enemy 1'),
        makeCreature(id: 'enemy_002', name: 'Enemy 2'),
      ];

      final battle = BattleModel(playerTeam: [scp], enemyTeam: enemies);

      final skill = CreatureSkillData.getSignatureSkill('scp_foundation_003')!;

      final result = BattleService.useSkill(
        battle: battle,
        attackerId: scp.id,
        targetId: enemies.first.id,
        skill: skill,
      );

      for (final enemy in enemies) {
        expect(hasMark(result, enemy.id, 'scarlet_crimson_mark'), isTrue);

        expect(
          hasStatEffect(
            result,
            targetId: enemy.id,
            stat: SkillStat.attack,
            multiplier: -0.15,
          ),
          isTrue,
        );
      }
    });

    test('SCP-001 Ultimate memanfaatkan Crimson Mark', () {
      final scp = makeCreature(
        id: 'scp_foundation_003',
        name: 'The Scarlet King',
      );
      final enemy = makeCreature(
        id: 'enemy_001',
        name: 'Marked Enemy',
        hp: 2000,
      );

      final battle = BattleModel(playerTeam: [scp], enemyTeam: [enemy]);

      final signature = CreatureSkillData.getSignatureSkill(
        'scp_foundation_003',
      )!;
      final ultimate = CreatureSkillData.getUltimateSkill(
        'scp_foundation_003',
      )!;

      final markedBattle = BattleService.useSkill(
        battle: battle,
        attackerId: scp.id,
        targetId: enemy.id,
        skill: signature,
      );

      final result = BattleService.useSkill(
        battle: markedBattle,
        attackerId: scp.id,
        targetId: enemy.id,
        skill: ultimate,
        availableEssence: 175,
      );

      expect(hasMark(result, enemy.id, 'scarlet_crimson_mark'), isTrue);

      expect(
        hasStatEffect(
          result,
          targetId: enemy.id,
          stat: SkillStat.defense,
          multiplier: -0.20,
        ),
        isTrue,
      );
    });

    test(
      'SCP-343 Signature menyembuhkan dan menghapus debuff semua sekutu',
      () {
        final scp = makeCreature(
          id: 'scp_foundation_004',
          name: 'SCP-343',
          hp: 1550,
          currentHp: 1000,
        );
        final ally = makeCreature(
          id: 'ally_001',
          name: 'Ally',
          hp: 1000,
          currentHp: 400,
        );
        final enemy = makeCreature(id: 'enemy_001', name: 'Enemy');

        final battle = BattleModel(
          playerTeam: [scp, ally],
          enemyTeam: [enemy],
          statusEffects: [
            BattleStatusEffect(
              id: 'debuff_scp',
              targetCreatureId: scp.id,
              sourceCreatureId: enemy.id,
              skillName: 'Weakness',
              type: SkillType.debuff,
              affectedStat: SkillStat.attack,
              statMultiplier: -0.20,
              remainingTurns: 2,
            ),
            BattleStatusEffect(
              id: 'debuff_ally',
              targetCreatureId: ally.id,
              sourceCreatureId: enemy.id,
              skillName: 'Weakness',
              type: SkillType.debuff,
              affectedStat: SkillStat.defense,
              statMultiplier: -0.20,
              remainingTurns: 2,
            ),
          ],
        );

        final skill = CreatureSkillData.getSignatureSkill(
          'scp_foundation_004',
        )!;

        final result = BattleService.useSkill(
          battle: battle,
          attackerId: scp.id,
          targetId: scp.id,
          skill: skill,
        );

        expect(result.playerTeam[0].currentHp, greaterThan(1000));
        expect(result.playerTeam[1].currentHp, greaterThan(400));

        expect(
          result.statusEffects.where(
            (effect) =>
                effect.effectType == BattleEffectType.statModifier &&
                effect.type == SkillType.debuff,
          ),
          isEmpty,
        );
      },
    );

    test(
      'SCP-343 Ultimate memberikan Damage Reduction kepada semua sekutu',
      () {
        final scp = makeCreature(id: 'scp_foundation_004', name: 'SCP-343');
        final ally = makeCreature(id: 'ally_001', name: 'Ally');
        final enemy = makeCreature(id: 'enemy_001', name: 'Enemy');

        final battle = BattleModel(playerTeam: [scp, ally], enemyTeam: [enemy]);

        final skill = CreatureSkillData.getUltimateSkill('scp_foundation_004')!;

        final result = BattleService.useSkill(
          battle: battle,
          attackerId: scp.id,
          targetId: scp.id,
          skill: skill,
          availableEssence: 125,
        );

        for (final creature in [scp, ally]) {
          expect(
            result.statusEffects.any(
              (effect) =>
                  effect.targetCreatureId == creature.id &&
                  effect.effectType == BattleEffectType.damageReduction &&
                  effect.damageReductionRatio == 0.25 &&
                  effect.remainingTurns == 2,
            ),
            isTrue,
          );
        }
      },
    );

    test('SCP-2747 Signature memberikan debuff DEF dan SPD AoE', () {
      final scp = makeCreature(id: 'scp_foundation_005', name: 'SCP-2747');
      final enemies = [
        makeCreature(id: 'enemy_001', name: 'Enemy 1'),
        makeCreature(id: 'enemy_002', name: 'Enemy 2'),
      ];

      final battle = BattleModel(playerTeam: [scp], enemyTeam: enemies);

      final skill = CreatureSkillData.getSignatureSkill('scp_foundation_005')!;

      final result = BattleService.useSkill(
        battle: battle,
        attackerId: scp.id,
        targetId: enemies.first.id,
        skill: skill,
      );

      for (final enemy in enemies) {
        expect(
          hasStatEffect(
            result,
            targetId: enemy.id,
            stat: SkillStat.defense,
            multiplier: -0.20,
          ),
          isTrue,
        );

        expect(
          hasStatEffect(
            result,
            targetId: enemy.id,
            stat: SkillStat.speed,
            multiplier: -0.15,
          ),
          isTrue,
        );
      }
    });

    test('SCP-2747 Ultimate memberikan ATK debuff AoE', () {
      final scp = makeCreature(id: 'scp_foundation_005', name: 'SCP-2747');
      final enemies = [
        makeCreature(id: 'enemy_001', name: 'Enemy 1'),
        makeCreature(id: 'enemy_002', name: 'Enemy 2'),
      ];

      final battle = BattleModel(playerTeam: [scp], enemyTeam: enemies);

      final skill = CreatureSkillData.getUltimateSkill('scp_foundation_005')!;

      final result = BattleService.useSkill(
        battle: battle,
        attackerId: scp.id,
        targetId: enemies.first.id,
        skill: skill,
        availableEssence: 75,
      );

      for (final enemy in enemies) {
        expect(
          hasStatEffect(
            result,
            targetId: enemy.id,
            stat: SkillStat.attack,
            multiplier: -0.20,
          ),
          isTrue,
        );
      }

      expect(result.playerTeam.first.ultimateCooldown, 4);
    });
  });
}
