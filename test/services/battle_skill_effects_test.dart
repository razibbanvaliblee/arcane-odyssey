import 'package:flutter_test/flutter_test.dart';
import 'package:arcane_odyssey/models/battle_creature.dart';
import 'package:arcane_odyssey/models/battle_model.dart';
import 'package:arcane_odyssey/models/battle_skill.dart';
import 'package:arcane_odyssey/models/battle_status_effect.dart';
import 'package:arcane_odyssey/services/battle_service.dart';

BattleCreature makeEffectCreature({
  required String id,
  required String name,
  required String element,
  required int hp,
  required int attack,
  required int defense,
  required int speed,
  int? currentHp,
}) {
  return BattleCreature(
    id: id,
    name: name,
    imagePath: '',
    element: element,
    rarity: 'Rare',
    maxHp: hp,
    currentHp: currentHp ?? hp,
    attack: attack,
    defense: defense,
    speed: speed,
  );
}

void main() {
  late BattleCreature player;
  late BattleCreature enemy;

  setUp(() {
    player = makeEffectCreature(
      id: 'player_001',
      name: 'Flame Dragon',
      element: 'Fire',
      hp: 400,
      attack: 100,
      defense: 30,
      speed: 40,
    );

    enemy = makeEffectCreature(
      id: 'enemy_001',
      name: 'Shadow Beast',
      element: 'Fire',
      hp: 300,
      attack: 40,
      defense: 20,
      speed: 20,
    );
  });

  group('Defense Ignore', () {
    test('Mengabaikan 50% Defense target', () {
      final damage = BattleService.calculateDamage(
        attacker: player,
        defender: enemy,
        defenseIgnoreRatio: 0.50,
      );

      // 100 - (20 x 50% x 0.5) = 95.
      expect(damage, 95);
    });

    test('Defense Ignore 100% mengabaikan seluruh kontribusi Defense', () {
      final damage = BattleService.calculateDamage(
        attacker: player,
        defender: enemy,
        defenseIgnoreRatio: 1.0,
      );

      expect(damage, 100);
    });
  });

  group('Mark System', () {
    test('Mark yang sesuai meningkatkan damage', () {
      final markedBattle = BattleModel(
        playerTeam: [player],
        enemyTeam: [enemy],
        statusEffects: [
          BattleStatusEffect(
            id: 'mark_001',
            targetCreatureId: enemy.id,
            sourceCreatureId: player.id,
            skillName: 'Mark Test',
            effectType: BattleEffectType.mark,
            type: SkillType.debuff,
            effectKey: 'scarlet_mark',
            remainingTurns: 2,
          ),
        ],
      );

      final damage = BattleService.calculateDamage(
        attacker: player,
        defender: enemy,
        battle: markedBattle,
        bonusDamageAgainstMarked: 0.50,
        requiredMarkId: 'scarlet_mark',
      );

      // (100 x 1.5) - (20 x 0.5) = 140.
      expect(damage, 140);
    });

    test('Mark berbeda tidak memberikan bonus damage', () {
      final markedBattle = BattleModel(
        playerTeam: [player],
        enemyTeam: [enemy],
        statusEffects: [
          BattleStatusEffect(
            id: 'mark_002',
            targetCreatureId: enemy.id,
            sourceCreatureId: player.id,
            skillName: 'Mark Test',
            effectType: BattleEffectType.mark,
            type: SkillType.debuff,
            effectKey: 'other_mark',
            remainingTurns: 2,
          ),
        ],
      );

      final damage = BattleService.calculateDamage(
        attacker: player,
        defender: enemy,
        battle: markedBattle,
        bonusDamageAgainstMarked: 0.50,
        requiredMarkId: 'scarlet_mark',
      );

      expect(damage, 90);
    });

    test('Skill dapat menerapkan Mark kepada musuh', () {
      const skill = BattleSkill(
        id: 'mark_skill',
        name: 'Crimson Mark',
        description: 'Memberikan tanda kepada musuh.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 1.0,
        applyMark: true,
        markId: 'crimson_mark',
        markDuration: 2,
      );

      final battle = BattleModel(playerTeam: [player], enemyTeam: [enemy]);

      final result = BattleService.useSkill(
        battle: battle,
        attackerId: player.id,
        targetId: enemy.id,
        skill: skill,
      );

      expect(
        result.statusEffects.any(
          (effect) =>
              effect.effectType == BattleEffectType.mark &&
              effect.effectKey == 'crimson_mark' &&
              effect.targetCreatureId == enemy.id,
        ),
        isTrue,
      );
    });
  });

  group('Damage Reduction', () {
    test('Mengurangi damage yang diterima sebesar 25%', () {
      const skill = BattleSkill(
        id: 'protection_skill',
        name: 'Divine Protection',
        description: 'Mengurangi damage yang diterima.',
        type: SkillType.heal,
        target: SkillTarget.self,
        healMaxHpRatio: 0.10,
        damageReductionRatio: 0.25,
        damageReductionDuration: 2,
      );

      final battle = BattleModel(playerTeam: [player], enemyTeam: [enemy]);

      final protectedBattle = BattleService.useSkill(
        battle: battle,
        attackerId: player.id,
        targetId: player.id,
        skill: skill,
      );

      final damage = BattleService.calculateDamage(
        attacker: enemy,
        defender: player,
        battle: protectedBattle,
      );

      // (40 - 30 x 0.5) x 0.75 = 18.75.
      expect(damage, 19);
    });

    test('Damage Reduction dibatasi maksimal 75%', () {
      final battle = BattleModel(
        playerTeam: [player],
        enemyTeam: [enemy],
        statusEffects: [
          BattleStatusEffect(
            id: 'reduction_001',
            targetCreatureId: player.id,
            sourceCreatureId: enemy.id,
            skillName: 'Protection A',
            effectType: BattleEffectType.damageReduction,
            type: SkillType.buff,
            damageReductionRatio: 0.50,
            remainingTurns: 2,
          ),
          BattleStatusEffect(
            id: 'reduction_002',
            targetCreatureId: player.id,
            sourceCreatureId: enemy.id,
            skillName: 'Protection B',
            effectType: BattleEffectType.damageReduction,
            type: SkillType.buff,
            damageReductionRatio: 0.50,
            remainingTurns: 2,
          ),
        ],
      );

      final damage = BattleService.calculateDamage(
        attacker: enemy,
        defender: player,
        battle: battle,
      );

      // Damage dasar 25, setelah reduksi maksimal 75% = 6.25.
      expect(damage, 6);
    });
  });

  group('Additional Stat Effects', () {
    test('Satu skill dapat memberikan beberapa debuff sekaligus', () {
      const skill = BattleSkill(
        id: 'multi_debuff',
        name: 'Narrative Corruption',
        description: 'Melemahkan beberapa statistik musuh.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 1.0,
        additionalStatEffects: [
          SkillStatEffect(
            stat: SkillStat.attack,
            multiplier: -0.20,
            duration: 2,
          ),
          SkillStatEffect(
            stat: SkillStat.speed,
            multiplier: -0.15,
            duration: 2,
          ),
        ],
      );

      final battle = BattleModel(playerTeam: [player], enemyTeam: [enemy]);

      final result = BattleService.useSkill(
        battle: battle,
        attackerId: player.id,
        targetId: enemy.id,
        skill: skill,
      );

      expect(
        BattleService.getEffectiveAttack(
          battle: result,
          creature: result.enemyTeam.first,
        ),
        32,
      );

      expect(
        BattleService.getEffectiveSpeed(
          battle: result,
          creature: result.enemyTeam.first,
        ),
        17,
      );

      expect(result.statusEffects.length, 2);
    });

    test('Self Stat Effects hanya mengenai pengguna skill', () {
      const skill = BattleSkill(
        id: 'self_buff',
        name: 'Adaptive Evolution',
        description: 'Meningkatkan Defense sendiri.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 1.0,
        selfStatEffects: [
          SkillStatEffect(
            stat: SkillStat.defense,
            multiplier: 0.25,
            duration: 2,
          ),
        ],
      );

      final battle = BattleModel(playerTeam: [player], enemyTeam: [enemy]);

      final result = BattleService.useSkill(
        battle: battle,
        attackerId: player.id,
        targetId: enemy.id,
        skill: skill,
      );

      expect(
        BattleService.getEffectiveDefense(
          battle: result,
          creature: result.playerTeam.first,
        ),
        38,
      );

      expect(
        BattleService.getEffectiveDefense(
          battle: result,
          creature: result.enemyTeam.first,
        ),
        20,
      );
    });
  });

  group('Healing by Max HP', () {
    test('Healing menggunakan persentase Max HP target', () {
      final woundedPlayer = player.copyWith(currentHp: 200);

      const skill = BattleSkill(
        id: 'max_hp_heal',
        name: 'Divine Intervention',
        description: 'Memulihkan 25% Max HP.',
        type: SkillType.heal,
        target: SkillTarget.self,
        healMaxHpRatio: 0.25,
      );

      final battle = BattleModel(
        playerTeam: [woundedPlayer],
        enemyTeam: [enemy],
      );

      final result = BattleService.useSkill(
        battle: battle,
        attackerId: player.id,
        targetId: player.id,
        skill: skill,
      );

      expect(result.playerTeam.first.currentHp, 300);
    });

    test('Healing tidak melebihi Max HP', () {
      final woundedPlayer = player.copyWith(currentHp: 390);

      const skill = BattleSkill(
        id: 'large_heal',
        name: 'Greater Miracle',
        description: 'Memulihkan 50% Max HP.',
        type: SkillType.heal,
        target: SkillTarget.self,
        healMaxHpRatio: 0.50,
      );

      final battle = BattleModel(
        playerTeam: [woundedPlayer],
        enemyTeam: [enemy],
      );

      final result = BattleService.useSkill(
        battle: battle,
        attackerId: player.id,
        targetId: player.id,
        skill: skill,
      );

      expect(result.playerTeam.first.currentHp, 400);
    });
  });

  group('Debuff Removal', () {
    test('Menghapus debuff tanpa menghapus Mark', () {
      final battle = BattleModel(
        playerTeam: [player],
        enemyTeam: [enemy],
        statusEffects: [
          BattleStatusEffect(
            id: 'attack_debuff',
            targetCreatureId: player.id,
            sourceCreatureId: enemy.id,
            skillName: 'Weakness',
            type: SkillType.debuff,
            affectedStat: SkillStat.attack,
            statMultiplier: -0.20,
            remainingTurns: 2,
          ),
          BattleStatusEffect(
            id: 'speed_debuff',
            targetCreatureId: player.id,
            sourceCreatureId: enemy.id,
            skillName: 'Slow',
            type: SkillType.debuff,
            affectedStat: SkillStat.speed,
            statMultiplier: -0.15,
            remainingTurns: 2,
          ),
          BattleStatusEffect(
            id: 'player_mark',
            targetCreatureId: player.id,
            sourceCreatureId: enemy.id,
            skillName: 'Mark',
            effectType: BattleEffectType.mark,
            type: SkillType.debuff,
            effectKey: 'enemy_mark',
            remainingTurns: 2,
          ),
        ],
      );

      const skill = BattleSkill(
        id: 'cleanse_skill',
        name: 'Divine Cleansing',
        description: 'Menghapus satu debuff.',
        type: SkillType.heal,
        target: SkillTarget.self,
        healMaxHpRatio: 0.10,
        removeDebuffCount: 1,
      );

      final result = BattleService.useSkill(
        battle: battle,
        attackerId: player.id,
        targetId: player.id,
        skill: skill,
      );

      expect(
        result.statusEffects
            .where((effect) => effect.effectType == BattleEffectType.mark)
            .length,
        1,
      );

      expect(
        result.statusEffects
            .where(
              (effect) =>
                  effect.effectType == BattleEffectType.statModifier &&
                  effect.type == SkillType.debuff,
            )
            .length,
        1,
      );
    });
  });
}
