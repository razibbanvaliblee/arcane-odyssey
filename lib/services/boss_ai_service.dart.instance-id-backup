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

  BossAIService({Random? random}) : _random = random ?? Random();

  BossTurnResult executeTurn({
    required BattleModel battle,
    required BossDefinition boss,
  }) {
    final bossCreature = battle.enemyTeam
        .where((creature) => creature.id == boss.id)
        .firstOrNull;

    final currentHp = bossCreature?.currentHp ?? boss.creature.currentHp;

    final storedPhaseNumber = battle.bossPhaseNumbers[boss.id];

    final phase = storedPhaseNumber == null
        ? boss.getPhaseForHp(currentHp)
        : boss.phases.firstWhere(
            (phase) => phase.phaseNumber == storedPhaseNumber,
            orElse: () => boss.getPhaseForHp(currentHp),
          );

    if (battle.isFinished || bossCreature == null || !bossCreature.isAlive) {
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

    targets.sort((a, b) => a.currentHp.compareTo(b.currentHp));

    final target = targets.first;

    // Cari skill yang cooldown-nya sudah selesai.
    final availableSkills = phase.skills.where((skill) {
      if ((battle.bossSkillCooldowns[skill.id] ?? 0) > 0) {
        return false;
      }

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
        useBossCooldown: true,
      );
    }).toList();

    if (availableSkills.isNotEmpty) {
      final skill = availableSkills[_random.nextInt(availableSkills.length)];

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
        useBossCooldown: true,
      );

      if (!identical(updatedBattle, battle)) {
        return BossTurnResult(
          battle: updatedBattle,
          phase: phase,
          actionName: skill.name,
        );
      }
    }

    // Jika tidak ada skill tersedia, gunakan serangan biasa.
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

  BattleSkill _applyPhaseMultiplier(BattleSkill skill, double multiplier) {
    if (skill.type != SkillType.damage) return skill;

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
      selfHealDamageRatio: skill.selfHealDamageRatio,
      cooldown: skill.cooldown,
      essenceCost: skill.essenceCost,
    );
  }
}
