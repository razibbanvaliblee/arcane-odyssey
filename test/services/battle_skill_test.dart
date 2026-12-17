
import 'package:flutter_test/flutter_test.dart';
import 'package:arcane_odyssey/models/battle_creature.dart';
import 'package:arcane_odyssey/models/battle_model.dart';
import 'package:arcane_odyssey/models/battle_skill.dart';
import 'package:arcane_odyssey/services/battle_service.dart';

BattleCreature makeCreature({
  required String id,
  required String name,
  required String element,
  required int hp,
  required int attack,
  required int defense,
  required int speed,
}) {
  return BattleCreature(
    id: id,
    name: name,
    imagePath: '',
    element: element,
    rarity: 'Rare',
    maxHp: hp,
    currentHp: hp,
    attack: attack,
    defense: defense,
    speed: speed,
  );
}

void main() {
  late BattleCreature player;
  late BattleCreature enemy;
  late BattleCreature secondEnemy;

  setUp(() {
    player = makeCreature(
      id: 'player_001',
      name: 'Flame Dragon',
      element: 'Fire',
      hp: 400,
      attack: 100,
      defense: 30,
      speed: 40,
    );

    enemy = makeCreature(
      id: 'enemy_001',
      name: 'Forest Guardian',
      element: 'Nature',
      hp: 300,
      attack: 40,
      defense: 20,
      speed: 20,
    );

    secondEnemy = makeCreature(
      id: 'enemy_002',
      name: 'Ancient Treant',
      element: 'Nature',
      hp: 350,
      attack: 50,
      defense: 25,
      speed: 15,
    );
  });

  group('Battle Skill - Buff', () {
    test('Attack Buff meningkatkan Attack efektif sebesar 30%', () {
      const skill = BattleSkill(
        id: 'buff_001',
        name: 'Flame Awakening',
        description: 'Meningkatkan kekuatan api.',
        type: SkillType.buff,
        target: SkillTarget.self,
        affectedStat: SkillStat.attack,
        statMultiplier: 0.30,
        effectDuration: 2,
        cooldown: 2,
      );

      final battle = BattleModel(
        playerTeam: [player],
        enemyTeam: [enemy],
      );

      final result = BattleService.useSkill(
        battle: battle,
        attackerId: player.id,
        targetId: player.id,
        skill: skill,
      );

      expect(
        BattleService.getEffectiveAttack(
          battle: result,
          creature: result.playerTeam.first,
        ),
        130,
      );

      // Attack dasar tidak berubah.
      expect(result.playerTeam.first.attack, 100);
    });

    test('Defense Buff meningkatkan Defense efektif sebesar 30%', () {
      const skill = BattleSkill(
        id: 'buff_002',
        name: 'Stone Armor',
        description: 'Memperkuat pertahanan.',
        type: SkillType.buff,
        target: SkillTarget.self,
        affectedStat: SkillStat.defense,
        statMultiplier: 0.30,
        effectDuration: 2,
        cooldown: 2,
      );

      final battle = BattleModel(
        playerTeam: [player],
        enemyTeam: [enemy],
      );

      final result = BattleService.useSkill(
        battle: battle,
        attackerId: player.id,
        targetId: player.id,
        skill: skill,
      );

      expect(
        BattleService.getEffectiveDefense(
          battle: result,
          creature: result.playerTeam.first,
        ),
        39,
      );

      expect(result.playerTeam.first.defense, 30);
    });
  });

  group('Battle Skill - Debuff', () {
    test('Attack Debuff mengurangi Attack efektif sebesar 25%', () {
      const skill = BattleSkill(
        id: 'debuff_001',
        name: 'Shadow Weakening',
        description: 'Melemahkan kekuatan musuh.',
        type: SkillType.debuff,
        target: SkillTarget.singleEnemy,
        affectedStat: SkillStat.attack,
        statMultiplier: -0.25,
        effectDuration: 2,
        cooldown: 2,
      );

      final battle = BattleModel(
        playerTeam: [player],
        enemyTeam: [enemy],
      );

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
        30,
      );

      expect(result.enemyTeam.first.attack, 40);
    });
  });

  group('Battle Skill - Area Damage', () {
    test('Area Damage menyerang seluruh musuh', () {
      const skill = BattleSkill(
        id: 'area_001',
        name: 'Infernal Cataclysm',
        description: 'Membakar seluruh musuh.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 1.0,
        cooldown: 3,
      );

      final battle = BattleModel(
        playerTeam: [player],
        enemyTeam: [enemy, secondEnemy],
      );

      final result = BattleService.useSkill(
        battle: battle,
        attackerId: player.id,
        targetId: player.id,
        skill: skill,
      );

      // Damage Fire vs Nature:
      // (100 x 1.2) - (20 x 0.5) = 110.
      expect(result.enemyTeam[0].currentHp, 190);
      expect(result.enemyTeam[1].currentHp, 242);
      expect(result.playerTeam.first.signatureCooldown, 3);
    });
  });

  group('Battle Skill - Status Effect Duration', () {
    test('Efek bertahan selama dua giliran target', () {
      const skill = BattleSkill(
        id: 'buff_duration',
        name: 'Eternal Flame',
        description: 'Meningkatkan Attack sementara.',
        type: SkillType.buff,
        target: SkillTarget.self,
        affectedStat: SkillStat.attack,
        statMultiplier: 0.30,
        effectDuration: 2,
        cooldown: 2,
      );

      final battle = BattleModel(
        playerTeam: [player],
        enemyTeam: [enemy],
      );

      final applied = BattleService.useSkill(
        battle: battle,
        attackerId: player.id,
        targetId: player.id,
        skill: skill,
      );

      expect(applied.statusEffects.length, 1);
      expect(applied.statusEffects.first.remainingTurns, 2);

      final afterFirstTurn =
          BattleService.tickStatusEffectsForCreature(
        battle: applied,
        creatureId: player.id,
      );

      expect(afterFirstTurn.statusEffects.length, 1);
      expect(afterFirstTurn.statusEffects.first.remainingTurns, 1);

      expect(
        BattleService.getEffectiveAttack(
          battle: afterFirstTurn,
          creature: player,
        ),
        130,
      );

      final afterSecondTurn =
          BattleService.tickStatusEffectsForCreature(
        battle: afterFirstTurn,
        creatureId: player.id,
      );

      expect(afterSecondTurn.statusEffects, isEmpty);

      expect(
        BattleService.getEffectiveAttack(
          battle: afterSecondTurn,
          creature: player,
        ),
        100,
      );
    });

    test('Efek creature lain tidak berkurang saat target berbeda giliran', () {
      const skill = BattleSkill(
        id: 'buff_other',
        name: 'Guardian Aura',
        description: 'Meningkatkan Defense.',
        type: SkillType.buff,
        target: SkillTarget.self,
        affectedStat: SkillStat.defense,
        statMultiplier: 0.30,
        effectDuration: 2,
        cooldown: 2,
      );

      final battle = BattleModel(
        playerTeam: [player],
        enemyTeam: [enemy],
      );

      final applied = BattleService.useSkill(
        battle: battle,
        attackerId: player.id,
        targetId: player.id,
        skill: skill,
      );

      final result = BattleService.tickStatusEffectsForCreature(
        battle: applied,
        creatureId: enemy.id,
      );

      expect(result.statusEffects.first.remainingTurns, 2);
    });
  });
}
