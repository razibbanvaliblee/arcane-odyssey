
import '../data/creature_skill_data.dart';
import '../models/battle_creature.dart';
import '../models/battle_model.dart';
import '../models/battle_skill.dart';
import 'battle_service.dart';

enum AutoBattleActionType {
  attack,
  skill,
  defend,
}

class AutoBattleDecision {
  final AutoBattleActionType type;
  final String actorId;
  final String targetId;
  final BattleSkill? skill;
  final double score;

  const AutoBattleDecision({
    required this.type,
    required this.actorId,
    required this.targetId,
    this.skill,
    required this.score,
  });
}

class AutoBattleService {
  static const double _minimumHealRatio = 0.15;
  static const double _criticalHpRatio = 0.20;

  static AutoBattleDecision? chooseAction({
    required BattleModel battle,
    required String actorId,
    required int availableEssence,
  }) {
    if (battle.isFinished) return null;

    final actor = _findCreature(battle, actorId);

    if (actor == null || !actor.isAlive) return null;

    final isPlayer = battle.playerTeam.any((c) => c.id == actorId);
    if (!isPlayer) return null;

    final enemies = battle.livingEnemyTeam;
    final allies = battle.livingPlayerTeam;

    if (enemies.isEmpty || allies.isEmpty) return null;

    final attackDecision = _chooseAttack(
      battle: battle,
      actor: actor,
      enemies: enemies,
    );

    final skillDecision = _chooseBestSkill(
      battle: battle,
      actor: actor,
      availableEssence: availableEssence,
      allies: allies,
      enemies: enemies,
      attackScore: attackDecision.score,
    );

    if (skillDecision != null &&
        skillDecision.score > attackDecision.score) {
      return skillDecision;
    }

    if (actor.hpPercentage <= _criticalHpRatio &&
        attackDecision.score < actor.attack * 0.5) {
      return AutoBattleDecision(
        type: AutoBattleActionType.defend,
        actorId: actor.id,
        targetId: actor.id,
        score: actor.attack * 0.5,
      );
    }

    return attackDecision;
  }

  static AutoBattleDecision _chooseAttack({
    required BattleModel battle,
    required BattleCreature actor,
    required List<BattleCreature> enemies,
  }) {
    BattleCreature? bestTarget;
    var bestScore = -1.0;

    for (final enemy in enemies) {
      final damage = BattleService.calculateDamage(
        attacker: actor,
        defender: enemy,
        battle: battle,
      );

      final usefulDamage = damage.clamp(0, enemy.currentHp).toDouble();

      // Bonus besar jika serangan dapat mengalahkan musuh.
      final killBonus = damage >= enemy.currentHp
          ? actor.attack * 1.5
          : 0.0;

      final score = usefulDamage + killBonus;

      if (score > bestScore) {
        bestScore = score;
        bestTarget = enemy;
      }
    }

    return AutoBattleDecision(
      type: AutoBattleActionType.attack,
      actorId: actor.id,
      targetId: bestTarget!.id,
      score: bestScore,
    );
  }

  static AutoBattleDecision? _chooseBestSkill({
    required BattleModel battle,
    required BattleCreature actor,
    required int availableEssence,
    required List<BattleCreature> allies,
    required List<BattleCreature> enemies,
    required double attackScore,
  }) {
    final skills = CreatureSkillData.getSkillsForCreature(actor.id);

    AutoBattleDecision? bestDecision;

    for (final skill in skills) {
      final targets = _getCandidates(
        actor: actor,
        skill: skill,
        allies: allies,
        enemies: enemies,
      );

      for (final target in targets) {
        final targetId = _validationTargetId(
          actor: actor,
          skill: skill,
          target: target,
        );

        if (!BattleService.canUseSkill(
          battle: battle,
          attackerId: actor.id,
          targetId: targetId,
          skill: skill,
          availableEssence: availableEssence,
        )) {
          continue;
        }

        final affectedTargets = _affectedTargets(
          actor: actor,
          skill: skill,
          selectedTarget: target,
          allies: allies,
          enemies: enemies,
        );

        if (_hasRedundantEffect(
          battle: battle,
          skill: skill,
          targets: affectedTargets,
        )) {
          continue;
        }

        final score = _calculateSkillScore(
          battle: battle,
          actor: actor,
          skill: skill,
          target: target,
          allies: allies,
          enemies: enemies,
        );

        if (score <= attackScore * 1.05) continue;

        if (bestDecision == null || score > bestDecision.score) {
          bestDecision = AutoBattleDecision(
            type: AutoBattleActionType.skill,
            actorId: actor.id,
            targetId: targetId,
            skill: skill,
            score: score,
          );
        }
      }
    }

    return bestDecision;
  }

  static List<BattleCreature> _getCandidates({
    required BattleCreature actor,
    required BattleSkill skill,
    required List<BattleCreature> allies,
    required List<BattleCreature> enemies,
  }) {
    switch (skill.target) {
      case SkillTarget.singleEnemy:
        return enemies;

      case SkillTarget.singleAlly:
        return allies.where((ally) {
          if (skill.type == SkillType.heal) {
            return ally.currentHp < ally.maxHp;
          }
          return true;
        }).toList();

      case SkillTarget.self:
        return [actor];

      case SkillTarget.allEnemies:
      case SkillTarget.allAllies:
        return [actor];
    }
  }

  static String _validationTargetId({
    required BattleCreature actor,
    required BattleSkill skill,
    required BattleCreature target,
  }) {
    switch (skill.target) {
      case SkillTarget.singleEnemy:
      case SkillTarget.singleAlly:
        return target.id;

      case SkillTarget.self:
      case SkillTarget.allEnemies:
      case SkillTarget.allAllies:
        return actor.id;
    }
  }

  static List<BattleCreature> _affectedTargets({
    required BattleCreature actor,
    required BattleSkill skill,
    required BattleCreature selectedTarget,
    required List<BattleCreature> allies,
    required List<BattleCreature> enemies,
  }) {
    switch (skill.target) {
      case SkillTarget.singleEnemy:
      case SkillTarget.singleAlly:
        return [selectedTarget];

      case SkillTarget.self:
        return [actor];

      case SkillTarget.allEnemies:
        return enemies;

      case SkillTarget.allAllies:
        return allies;
    }
  }

  static double _calculateSkillScore({
    required BattleModel battle,
    required BattleCreature actor,
    required BattleSkill skill,
    required BattleCreature target,
    required List<BattleCreature> allies,
    required List<BattleCreature> enemies,
  }) {
    switch (skill.type) {
      case SkillType.damage:
        return _damageScore(
          battle: battle,
          actor: actor,
          skill: skill,
          target: target,
          enemies: enemies,
        );

      case SkillType.heal:
        return _healScore(
          actor: actor,
          skill: skill,
          target: target,
          allies: allies,
        );

      case SkillType.buff:
      case SkillType.debuff:
        return _effectScore(
          skill: skill,
          targets: _affectedTargets(
            actor: actor,
            skill: skill,
            selectedTarget: target,
            allies: allies,
            enemies: enemies,
          ),
        );
    }
  }

  static double _damageScore({
    required BattleModel battle,
    required BattleCreature actor,
    required BattleSkill skill,
    required BattleCreature target,
    required List<BattleCreature> enemies,
  }) {
    final targets = skill.target == SkillTarget.allEnemies
        ? enemies
        : [target];

    var totalScore = 0.0;

    for (final enemy in targets) {
      final damage = BattleService.calculateDamage(
        attacker: actor,
        defender: enemy,
        skillMultiplier: skill.powerMultiplier,
        battle: battle,
      );

      final usefulDamage = damage.clamp(0, enemy.currentHp).toDouble();

      totalScore += usefulDamage;

      if (damage >= enemy.currentHp) {
        totalScore += actor.attack * 1.5;
      }

      if (skill.essenceCost > 0 &&
          enemies.length > 1 &&
          enemy.currentHp <= damage * 0.35) {
        totalScore -= damage * 0.25;
      }
    }

    return totalScore;
  }

  static double _healScore({
    required BattleCreature actor,
    required BattleSkill skill,
    required BattleCreature target,
    required List<BattleCreature> allies,
  }) {
    final targets = skill.target == SkillTarget.allAllies
        ? allies
        : [target];

    final healAmount = (actor.attack * skill.powerMultiplier).round();

    var totalScore = 0.0;

    for (final ally in targets) {
      final missingHp = ally.maxHp - ally.currentHp;

      if (missingHp <= 0) continue;

      final missingRatio = missingHp / ally.maxHp;

      if (missingRatio < _minimumHealRatio) continue;

      final actualHeal = missingHp.clamp(0, healAmount);

      totalScore += actualHeal * (1.0 + missingRatio);
    }

    return totalScore;
  }

  static double _effectScore({
    required BattleSkill skill,
    required List<BattleCreature> targets,
  }) {
    final multiplier = skill.statMultiplier.abs();

    if (multiplier <= 0) return 0;

    var totalScore = 0.0;

    for (final target in targets) {
      final statValue = skill.affectedStat == SkillStat.attack
          ? target.attack
          : target.defense;

      totalScore += statValue * multiplier;
    }

    return totalScore;
  }

  static bool _hasRedundantEffect({
    required BattleModel battle,
    required BattleSkill skill,
    required List<BattleCreature> targets,
  }) {
    if (skill.type != SkillType.buff &&
        skill.type != SkillType.debuff) {
      return false;
    }

    if (targets.isEmpty) return true;

    return targets.every((target) {
      return battle.statusEffects.any((effect) {
        return effect.targetCreatureId == target.id &&
            effect.type == skill.type &&
            effect.affectedStat == skill.affectedStat &&
            effect.remainingTurns > 0;
      });
    });
  }

  static BattleCreature? _findCreature(
    BattleModel battle,
    String id,
  ) {
    for (final creature in [
      ...battle.playerTeam,
      ...battle.enemyTeam,
    ]) {
      if (creature.id == id) return creature;
    }

    return null;
  }
}
