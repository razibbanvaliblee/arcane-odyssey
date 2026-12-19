
import 'dart:math';

import '../models/battle_model.dart';
import '../models/battle_skill.dart';
import '../models/boss_model.dart';
import 'battle_service.dart';

class BossTurnResult {
  final BattleModel battle;
  final BossPhase phase;
  final String actionName;

  const BossTurnResult({
    required this.battle,
    required this.phase,
    required this.actionName,
  });
}

class BossAIService {
  final Random _random;

  BossAIService({Random? random})
      : _random = random ?? Random();

  BossTurnResult executeTurn({
    required BattleModel battle,
    required BossDefinition boss,
  }) {
    final bossCreature = battle.enemyTeam
        .where((creature) => creature.id == boss.id)
        .firstOrNull;

    final phase = boss.getPhaseForHp(
      bossCreature?.currentHp ?? boss.creature.currentHp,
    );

    if (battle.isFinished || bossCreature == null ||
        !bossCreature.isAlive) {
      return BossTurnResult(
        battle: battle,
        phase: phase,
        actionName: 'No Action',
      );
    }

    final targets = battle.livingPlayerTeam;

    if (targets.isEmpty) {
      return BossTurnResult(
        battle: battle,
        phase: phase,
        actionName: 'No Target',
      );
    }

    targets.sort(
      (a, b) => a.currentHp.compareTo(b.currentHp),
    );

    final target = targets.first;

    // Boss mencoba menggunakan skill ketika cooldown tersedia.
    if (bossCreature.signatureCooldown <= 0) {
      final availableSkills = phase.skills.where((skill) {
        final targetId = _getTargetId(
          skill: skill,
          bossId: boss.id,
          targetId: target.id,
        );

        return BattleService.canUseSkill(
          battle: battle,
          attackerId: boss.id,
          targetId: targetId,
          skill: skill,
          availableEssence: 0,
        );
      }).toList();

      if (availableSkills.isNotEmpty) {
        final skill = availableSkills[
          _random.nextInt(availableSkills.length)
        ];

        final effectiveSkill = _applyPhaseMultiplier(
          skill,
          phase.attackMultiplier,
        );

        final targetId = _getTargetId(
          skill: skill,
          bossId: boss.id,
          targetId: target.id,
        );

        final updatedBattle = BattleService.useSkill(
          battle: battle,
          attackerId: boss.id,
          targetId: targetId,
          skill: effectiveSkill,
          availableEssence: 0,
        );

        if (!identical(updatedBattle, battle)) {
          return BossTurnResult(
            battle: updatedBattle,
            phase: phase,
            actionName: skill.name,
          );
        }
      }
    }

    // Jika skill cooldown, Boss menggunakan serangan biasa.
    final updatedBattle = BattleService.attack(
      battle: battle,
      attackerId: boss.id,
      defenderId: target.id,
      damageMultiplier: phase.attackMultiplier,
    );

    return BossTurnResult(
      battle: updatedBattle,
      phase: phase,
      actionName: 'Basic Attack',
    );
  }

  String _getTargetId({
    required BattleSkill skill,
    required String bossId,
    required String targetId,
  }) {
    switch (skill.target) {
      case SkillTarget.singleEnemy:
        return targetId;

      case SkillTarget.allEnemies:
      case SkillTarget.self:
      case SkillTarget.singleAlly:
      case SkillTarget.allAllies:
        return bossId;
    }
  }

  BattleSkill _applyPhaseMultiplier(
    BattleSkill skill,
    double multiplier,
  ) {
    if (skill.type != SkillType.damage) {
      return skill;
    }

    return BattleSkill(
      id: skill.id,
      name: skill.name,
      description: skill.description,
      type: skill.type,
      target: skill.target,
      powerMultiplier: skill.powerMultiplier * multiplier,
      affectedStat: skill.affectedStat,
      statMultiplier: skill.statMultiplier,
      effectDuration: skill.effectDuration,
      cooldown: skill.cooldown,
      essenceCost: skill.essenceCost,
    );
  }
}
