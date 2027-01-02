
import 'dart:math';

import '../models/battle_model.dart';
import '../models/battle_skill.dart';
import '../data/creature_skill_data.dart';
import 'auto_battle_service.dart';
import 'battle_service.dart';

enum BattleRankAILevel {
  basic,
  strategic,
  advanced,
}

class BattleRankBotAIService {

  static const int initialEssence = 1000;

  /// Menentukan tingkat kecerdasan berdasarkan rank bot.
  static BattleRankAILevel getAILevel(int tier) {
    if (tier <= 5) {
      return BattleRankAILevel.basic;
    }

    if (tier <= 11) {
      return BattleRankAILevel.strategic;
    }

    return BattleRankAILevel.advanced;
  }


  /// Menghasilkan keputusan aksi bot.
  static AutoBattleDecision chooseAction({
  required BattleModel battle,
  required String actorId,
  required int botTier,
  required int availableEssence,
  Random? random,
}) {
  final rng = random ?? Random();
    final actor = battle.enemyTeam.firstWhere(
      (creature) => creature.id == actorId,
    );

    final livingTargets = battle.playerTeam
        .where((creature) => creature.currentHp > 0)
        .toList();

    final livingAllies = battle.enemyTeam
        .where((creature) => creature.currentHp > 0)
        .toList();

    if (livingTargets.isEmpty) {
      return AutoBattleDecision(
        type: AutoBattleActionType.attack,
        actorId: actorId,
        targetId: actorId,
        score: 0,
      );
    }

    final aiLevel = getAILevel(botTier);

    final candidates = <AutoBattleDecision>[];

    // Basic Attack selalu menjadi pilihan dasar.
    for (final target in livingTargets) {
      candidates.add(
        AutoBattleDecision(
          type: AutoBattleActionType.attack,
          actorId: actorId,
          targetId: target.id,
          score: _calculateAttackScore(
            actor: actor,
            target: target,
            aiLevel: aiLevel,
          ),
        ),
      );
    }

    // Skill dari data creature yang sebenarnya.
    final skills = CreatureSkillData.getSkillsForCreature(
      actor.id,
    );

    for (final skill in skills) {
      if (skill.essenceCost > availableEssence) {
        continue;
      }

      final isUltimate = skill.essenceCost > 0;

      final cooldown = isUltimate
          ? actor.ultimateCooldown
          : actor.signatureCooldown;

      if (cooldown > 0) {
        continue;
      }

      final target = _selectSkillTarget(
        skill: skill,
        enemies: livingTargets,
        allies: livingAllies,
        actorId: actorId,
        aiLevel: aiLevel,
      );

      if (target == null) {
        continue;
      }

      if (!BattleService.canUseSkill(
        battle: battle,
        attackerId: actorId,
        targetId: target.id,
        skill: skill,
        availableEssence: availableEssence,
      )) {
        continue;
      }

      final score = _calculateSkillScore(
        skill: skill,
        actor: actor,
        target: target,
        enemies: livingTargets,
        allies: livingAllies,
        aiLevel: aiLevel,
      );

      candidates.add(
        AutoBattleDecision(
          type: AutoBattleActionType.skill,
          actorId: actorId,
          targetId: target.id,
          skill: skill,
          score: score,
        ),
      );
    }

    if (candidates.isEmpty) {
      final target = _selectLowestHpTarget(livingTargets);

      return AutoBattleDecision(
        type: AutoBattleActionType.attack,
        actorId: actorId,
        targetId: target.id,
        score: 1,
      );
    }

    candidates.sort(
      (a, b) => b.score.compareTo(a.score),
    );

    // AI Basic memiliki variasi keputusan lebih besar.
    // AI tingkat tinggi lebih konsisten memilih aksi terbaik.
    if (aiLevel == BattleRankAILevel.basic &&
        candidates.length > 1 &&
        rng.nextDouble() < 0.25) {
      return candidates[1];
    }

    if (aiLevel == BattleRankAILevel.strategic &&
        candidates.length > 1 &&
        rng.nextDouble() < 0.10) {
      return candidates[1];
    }

    return candidates.first;
  }

  static dynamic _selectSkillTarget({
    required BattleSkill skill,
    required List<dynamic> enemies,
    required List<dynamic> allies,
    required String actorId,
    required BattleRankAILevel aiLevel,
  }) {
    switch (skill.target) {
      case SkillTarget.singleEnemy:
      case SkillTarget.allEnemies:
        if (enemies.isEmpty) return null;

        return _selectLowestHpTarget(enemies);

      case SkillTarget.singleAlly:
      case SkillTarget.allAllies:
        if (allies.isEmpty) return null;

        if (skill.type == SkillType.heal) {
          return _selectLowestHpTarget(allies);
        }

        return allies.firstWhere(
          (creature) => creature.id == actorId,
        );

      case SkillTarget.self:
        return allies.firstWhere(
          (creature) => creature.id == actorId,
        );
    }
  }

  static dynamic _selectLowestHpTarget(List<dynamic> creatures) {
    final sorted = List<dynamic>.from(creatures);

    sorted.sort((a, b) {
      final aRatio = a.currentHp / a.maxHp;
      final bRatio = b.currentHp / b.maxHp;

      return aRatio.compareTo(bRatio);
    });

    return sorted.first;
  }

  static double _calculateAttackScore({
    required dynamic actor,
    required dynamic target,
    required BattleRankAILevel aiLevel,
  }) {
    final hpRatio = target.currentHp / target.maxHp;

    double score = 50;

    if (hpRatio <= 0.25) {
      score += 20;
    } else if (hpRatio <= 0.50) {
      score += 10;
    }

    if (aiLevel == BattleRankAILevel.basic) {
      return score + Random().nextDouble() * 15;
    }

    if (aiLevel == BattleRankAILevel.advanced) {
      score += (1 - hpRatio) * 20;
    }

    return score;
  }

  static double _calculateSkillScore({
    required BattleSkill skill,
    required dynamic actor,
    required dynamic target,
    required List<dynamic> enemies,
    required List<dynamic> allies,
    required BattleRankAILevel aiLevel,
  }) {
    double score = 55;

    switch (skill.type) {
      case SkillType.damage:
        final hpRatio = target.currentHp / target.maxHp;

        score += 15;

        if (hpRatio <= 0.30) {
          score += 20;
        }

        if (skill.target == SkillTarget.allEnemies) {
          score += enemies.length * 8;
        }

        break;

      case SkillType.heal:
        final hpRatio = target.currentHp / target.maxHp;

        score += (1 - hpRatio) * 45;

        if (hpRatio >= 0.90) {
          score -= 30;
        }

        break;

      case SkillType.buff:
        score += 15;

        if (skill.target == SkillTarget.allAllies) {
          score += allies.length * 5;
        }

        break;

      case SkillType.debuff:
        score += 12;

        if (skill.target == SkillTarget.allEnemies) {
          score += enemies.length * 6;
        }

        break;
    }

    if (skill.essenceCost > 0) {
      score += 5;
    }

    switch (aiLevel) {
      case BattleRankAILevel.basic:
        score = 45 + Random().nextDouble() * 35;
        break;

      case BattleRankAILevel.strategic:
        break;

      case BattleRankAILevel.advanced:
        score += 12;
        break;
    }

    return score;
  }
}
