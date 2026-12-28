import '../data/creature_skill_data.dart';
import '../models/battle_creature.dart';
import '../models/battle_model.dart';
import '../models/battle_skill.dart';
import '../models/battle_status_effect.dart';
import 'battle_service.dart';

enum AutoBattleActionType { attack, skill, defend }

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

    final isPlayer = battle.playerTeam.any(
      (creature) => creature.id == actorId,
    );

    if (!isPlayer) return null;

    final enemies = battle.livingEnemyTeam;
    final allies = battle.livingPlayerTeam;

    final knockedOutAllies = battle.playerTeam
        .where((creature) => !creature.isAlive)
        .toList();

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
      knockedOutAllies: knockedOutAllies,
      enemies: enemies,
      attackScore: attackDecision.score,
    );

    if (skillDecision != null && skillDecision.score > attackDecision.score) {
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
      final killBonus = damage >= enemy.currentHp ? actor.attack * 1.5 : 0.0;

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
    required List<BattleCreature> knockedOutAllies,
    required List<BattleCreature> enemies,
    required double attackScore,
  }) {
    final skills = CreatureSkillData.getSkillsForCreature(actor.id);

    AutoBattleDecision? bestDecision;

    for (final skill in skills) {
      final candidates = _getCandidates(
        actor: actor,
        skill: skill,
        allies: allies,
        knockedOutAllies: knockedOutAllies,
        enemies: enemies,
      );

      for (final target in candidates) {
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
          knockedOutAllies: knockedOutAllies,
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
          knockedOutAllies: knockedOutAllies,
          enemies: enemies,
        );

        // Skill harus memiliki nilai lebih tinggi daripada serangan biasa.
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
    required List<BattleCreature> knockedOutAllies,
    required List<BattleCreature> enemies,
  }) {
    switch (skill.target) {
      case SkillTarget.singleEnemy:
        return enemies;

      case SkillTarget.singleAlly:
        // Prioritaskan sekutu KO untuk skill yang memiliki Revive.
        if (skill.reviveHpRatio > 0 && knockedOutAllies.isNotEmpty) {
          return knockedOutAllies;
        }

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
    required List<BattleCreature> knockedOutAllies,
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
        if (skill.reviveHpRatio > 0 && knockedOutAllies.isNotEmpty) {
          // Ultimate hanya menghidupkan satu sekutu KO.
          return [...allies, knockedOutAllies.first];
        }

        return allies;
    }
  }

  static double _calculateSkillScore({
    required BattleModel battle,
    required BattleCreature actor,
    required BattleSkill skill,
    required BattleCreature target,
    required List<BattleCreature> allies,
    required List<BattleCreature> knockedOutAllies,
    required List<BattleCreature> enemies,
  }) {
    final affectedTargets = _affectedTargets(
      actor: actor,
      skill: skill,
      selectedTarget: target,
      allies: allies,
      knockedOutAllies: knockedOutAllies,
      enemies: enemies,
    );

    final additionalEffectScore = _additionalStatEffectScore(
      battle: battle,
      actor: actor,
      skill: skill,
      targets: affectedTargets,
    );

    switch (skill.type) {
      case SkillType.damage:
        return _damageScore(
              battle: battle,
              actor: actor,
              skill: skill,
              target: target,
              enemies: enemies,
            ) +
            additionalEffectScore;

      case SkillType.heal:
        return _healScore(
              battle: battle,
              actor: actor,
              skill: skill,
              target: target,
              allies: allies,
              knockedOutAllies: knockedOutAllies,
            ) +
            additionalEffectScore;

      case SkillType.buff:
      case SkillType.debuff:
        return _effectScore(skill: skill, targets: affectedTargets) +
            additionalEffectScore;
    }
  }

  static double _damageScore({
    required BattleModel battle,
    required BattleCreature actor,
    required BattleSkill skill,
    required BattleCreature target,
    required List<BattleCreature> enemies,
  }) {
    final targets = skill.target == SkillTarget.allEnemies ? enemies : [target];

    var totalScore = 0.0;

    for (final enemy in targets) {
      final damage = BattleService.calculateDamage(
        attacker: actor,
        defender: enemy,
        skillMultiplier: skill.powerMultiplier,
        defenseIgnoreRatio: skill.defenseIgnoreRatio,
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

  /// Menghitung nilai healing, Revive, dan Regeneration.
  static double _healScore({
    required BattleModel battle,
    required BattleCreature actor,
    required BattleSkill skill,
    required BattleCreature target,
    required List<BattleCreature> allies,
    required List<BattleCreature> knockedOutAllies,
  }) {
    final targets = skill.target == SkillTarget.allAllies
        ? [
            ...allies,
            if (skill.reviveHpRatio > 0 && knockedOutAllies.isNotEmpty)
              knockedOutAllies.first,
          ]
        : [target];

    final effectiveAttack = BattleService.getEffectiveAttack(
      battle: battle,
      creature: actor,
    );

    var totalScore = 0.0;

    for (final ally in targets) {
      final wasKnockedOut = !ally.isAlive;

      if (wasKnockedOut && skill.reviveHpRatio <= 0) {
        continue;
      }

      // Perkirakan HP setelah Revive.
      final currentHp = wasKnockedOut
          ? (ally.maxHp * skill.reviveHpRatio)
                .round()
                .clamp(1, ally.maxHp)
                .toInt()
          : ally.currentHp;

      // Revive mendapat prioritas tambahan karena
      // mengembalikan creature yang KO ke dalam pertempuran.
      if (wasKnockedOut) {
        totalScore += currentHp * 1.5;
      }

      final missingHp = ally.maxHp - currentHp;

      if (missingHp <= 0) continue;

      final missingRatio = missingHp / ally.maxHp;

      // Healing berdasarkan persentase Max HP atau multiplier ATK.
      final healAmount = skill.healMaxHpRatio > 0
          ? (ally.maxHp * skill.healMaxHpRatio).round()
          : (effectiveAttack * skill.powerMultiplier).round();

      final actualHeal = missingRatio >= _minimumHealRatio
          ? missingHp.clamp(0, healAmount).toInt()
          : 0;

      totalScore += actualHeal * (1.0 + missingRatio);

      // Hitung potensi healing dari Regeneration.
      final remainingMissingHp = missingHp - actualHeal;

      if (skill.regenerationMaxHpRatio > 0 &&
          skill.regenerationDuration > 0 &&
          remainingMissingHp > 0) {
        final alreadyRegenerating = battle.statusEffects.any(
          (effect) =>
              effect.targetCreatureId == ally.id &&
              effect.sourceCreatureId == actor.id &&
              effect.effectType == BattleEffectType.regeneration &&
              effect.skillName == skill.name &&
              effect.remainingTurns > 0,
        );

        if (!alreadyRegenerating) {
          final totalRegeneration =
              (ally.maxHp *
                      skill.regenerationMaxHpRatio *
                      skill.regenerationDuration)
                  .round();

          final actualRegeneration = remainingMissingHp
              .clamp(0, totalRegeneration)
              .toInt();

          totalScore += actualRegeneration * (1.0 + missingRatio) * 0.75;
        }
      }
    }

    return totalScore;
  }

  /// Menghitung nilai buff atau debuff legacy.
  static double _effectScore({
    required BattleSkill skill,
    required List<BattleCreature> targets,
  }) {
    final affectedStat = skill.affectedStat;
    final multiplier = skill.statMultiplier.abs();

    if (affectedStat == null || multiplier <= 0) {
      return 0;
    }

    var totalScore = 0.0;

    for (final target in targets) {
      final statValue = _getStatValue(target, affectedStat);

      totalScore += statValue * multiplier;
    }

    return totalScore;
  }

  /// Menghitung nilai stat effect tambahan dan self stat effect.
  static double _additionalStatEffectScore({
    required BattleModel battle,
    required BattleCreature actor,
    required BattleSkill skill,
    required List<BattleCreature> targets,
  }) {
    var totalScore = 0.0;

    // Stat effect tambahan pada target.
    for (final statEffect in skill.additionalStatEffects) {
      for (final target in targets) {
        if (_hasActiveStatEffect(
          battle: battle,
          target: target,
          stat: statEffect.stat,
          multiplier: statEffect.multiplier,
        )) {
          continue;
        }

        final statValue = _getStatValue(target, statEffect.stat);

        totalScore += statValue * statEffect.multiplier.abs();
      }
    }

    // Stat effect tambahan pada diri sendiri.
    for (final statEffect in skill.selfStatEffects) {
      if (_hasActiveStatEffect(
        battle: battle,
        target: actor,
        stat: statEffect.stat,
        multiplier: statEffect.multiplier,
      )) {
        continue;
      }

      final statValue = _getStatValue(actor, statEffect.stat);

      totalScore += statValue * statEffect.multiplier.abs();
    }

    return totalScore;
  }

  /// Memeriksa apakah target sudah mempunyai stat effect sejenis.
  static bool _hasActiveStatEffect({
    required BattleModel battle,
    required BattleCreature target,
    required SkillStat stat,
    required double multiplier,
  }) {
    final expectedType = multiplier < 0 ? SkillType.debuff : SkillType.buff;

    return battle.statusEffects.any(
      (effect) =>
          effect.targetCreatureId == target.id &&
          effect.effectType == BattleEffectType.statModifier &&
          effect.type == expectedType &&
          effect.affectedStat == stat &&
          effect.remainingTurns > 0,
    );
  }

  static int _getStatValue(BattleCreature creature, SkillStat stat) {
    switch (stat) {
      case SkillStat.attack:
        return creature.attack;

      case SkillStat.defense:
        return creature.defense;

      case SkillStat.speed:
        return creature.speed;
    }
  }

  /// Memeriksa apakah efek buff/debuff sudah aktif pada seluruh target.
  static bool _hasRedundantEffect({
    required BattleModel battle,
    required BattleSkill skill,
    required List<BattleCreature> targets,
  }) {
    if (skill.type != SkillType.buff && skill.type != SkillType.debuff) {
      return false;
    }

    if (targets.isEmpty) return true;

    final affectedStat = skill.affectedStat;

    if (affectedStat == null) return false;

    return targets.every((target) {
      return battle.statusEffects.any((effect) {
        return effect.targetCreatureId == target.id &&
            effect.effectType == BattleEffectType.statModifier &&
            effect.type == skill.type &&
            effect.affectedStat == affectedStat &&
            effect.remainingTurns > 0;
      });
    });
  }

  static BattleCreature? _findCreature(BattleModel battle, String id) {
    for (final creature in [...battle.playerTeam, ...battle.enemyTeam]) {
      if (creature.id == id) return creature;
    }

    return null;
  }
}
