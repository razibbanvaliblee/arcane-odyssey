import '../models/battle_creature.dart';
import '../models/battle_model.dart';
import '../models/battle_skill.dart';
import '../models/battle_status_effect.dart';
import '../data/boss_data.dart';

class BattleService {
  static BattleModel reduceBossSkillCooldowns({
    required BattleModel battle,
    required String bossId,
  }) {
    final boss = BossData.findById(bossId);

    if (boss == null || battle.bossSkillCooldowns.isEmpty) {
      return battle;
    }

    // Ambil seluruh ID skill milik boss tersebut.
    final bossSkillIds = boss.phases
        .expand((phase) => phase.skills)
        .map((skill) => skill.id)
        .toSet();

    final updatedCooldowns = {...battle.bossSkillCooldowns};

    var hasChanged = false;

    for (final skillId in bossSkillIds) {
      final cooldown = updatedCooldowns[skillId] ?? 0;

      if (cooldown > 0) {
        updatedCooldowns[skillId] = cooldown - 1;
        hasChanged = true;
      }
    }

    if (!hasChanged) return battle;

    return battle.copyWith(bossSkillCooldowns: updatedCooldowns);
  }

  /// Menghitung Attack setelah buff/debuff.
  static int getEffectiveAttack({
    required BattleModel battle,
    required BattleCreature creature,
  }) {
    return _getEffectiveStat(
      battle: battle,
      creature: creature,
      stat: SkillStat.attack,
      baseValue: creature.attack,
    );
  }

  /// Menghitung Defense setelah buff/debuff.
  static int getEffectiveDefense({
    required BattleModel battle,
    required BattleCreature creature,
  }) {
    return _getEffectiveStat(
      battle: battle,
      creature: creature,
      stat: SkillStat.defense,
      baseValue: creature.defense,
    );
  }

  /// Menghitung Speed setelah buff/debuff.
  static int getEffectiveSpeed({
    required BattleModel battle,
    required BattleCreature creature,
  }) {
    return _getEffectiveStat(
      battle: battle,
      creature: creature,
      stat: SkillStat.speed,
      baseValue: creature.speed,
    );
  }

  static int _getEffectiveStat({
    required BattleModel battle,
    required BattleCreature creature,
    required SkillStat stat,
    required int baseValue,
  }) {
    final modifiers = battle.statusEffects
        .where(
          (effect) =>
              effect.effectType == BattleEffectType.statModifier &&
              effect.targetCreatureId == creature.id &&
              effect.affectedStat == stat &&
              effect.remainingTurns > 0,
        )
        .fold<double>(0, (total, effect) => total + effect.statMultiplier);

    // Statistik tidak bisa turun di bawah 20%
    // atau naik melebihi 300% dari nilai dasarnya.
    final multiplier = (1 + modifiers).clamp(0.2, 3.0);

    return (baseValue * multiplier).round().clamp(1, 999999);
  }

  /// Menghitung damage serangan.
  static int calculateDamage({
    required BattleCreature attacker,
    required BattleCreature defender,
    double skillMultiplier = 1.0,
    BattleModel? battle,
    double defenseIgnoreRatio = 0.0,
    double bonusDamageAgainstMarked = 0.0,
    String? requiredMarkId,
  }) {
    final attack = battle == null
        ? attacker.attack
        : getEffectiveAttack(battle: battle, creature: attacker);

    final defense = battle == null
        ? defender.defense
        : getEffectiveDefense(battle: battle, creature: defender);

    final elementMultiplier = _getElementMultiplier(
      attacker.element,
      defender.element,
    );

    final defenseMultiplier = defender.isDefending ? 0.5 : 1.0;

    // Defense Ignore hanya mengurangi kontribusi Defense target.
    final ignoredDefense = defense * (1 - defenseIgnoreRatio.clamp(0.0, 1.0));

    // Bonus damage hanya aktif jika target memiliki Mark yang sesuai.
    var markMultiplier = 1.0;

    if (battle != null &&
        requiredMarkId != null &&
        bonusDamageAgainstMarked > 0) {
      final hasRequiredMark = battle.statusEffects.any(
        (effect) =>
            effect.targetCreatureId == defender.id &&
            effect.effectType == BattleEffectType.mark &&
            effect.effectKey == requiredMarkId &&
            effect.remainingTurns > 0,
      );

      if (hasRequiredMark) {
        markMultiplier += bonusDamageAgainstMarked;
      }
    }

    // Damage Reduction dari status effect target.
    var damageReduction = 0.0;

    if (battle != null) {
      damageReduction = battle.statusEffects
          .where(
            (effect) =>
                effect.targetCreatureId == defender.id &&
                effect.effectType == BattleEffectType.damageReduction &&
                effect.remainingTurns > 0,
          )
          .fold<double>(
            0.0,
            (total, effect) => total + effect.damageReductionRatio,
          )
          .clamp(0.0, 0.75);
    }

    final rawDamage =
        attack * skillMultiplier * elementMultiplier * markMultiplier;

    final damage =
        (rawDamage - ignoredDefense * 0.5) *
        defenseMultiplier *
        (1 - damageReduction);

    return damage.round().clamp(1, 999999);
  }

  /// Bonus elemen sebesar 20%.
  static double _getElementMultiplier(
    String attackerElement,
    String defenderElement,
  ) {
    const advantages = {
      'Fire': ['Nature', 'Ice'],
      'Water': ['Fire', 'Earth'],
      'Nature': ['Water', 'Earth'],
      'Earth': ['Lightning'],
      'Lightning': ['Water', 'Wind'],
      'Ice': ['Nature', 'Wind'],
      'Light': ['Dark'],
      'Dark': ['Light'],
    };

    if (advantages[attackerElement]?.contains(defenderElement) ?? false) {
      return 1.2;
    }

    return 1.0;
  }

  /// Mengambil urutan giliran berdasarkan SPD efektif.
  static List<BattleCreature> getTurnOrder(BattleModel battle) {
    final allCreatures = [
      ...battle.livingPlayerTeam,
      ...battle.livingEnemyTeam,
    ];

    allCreatures.sort((a, b) {
      final speedA = getEffectiveSpeed(battle: battle, creature: a);

      final speedB = getEffectiveSpeed(battle: battle, creature: b);

      final speedComparison = speedB.compareTo(speedA);

      if (speedComparison != 0) return speedComparison;

      return a.id.compareTo(b.id);
    });

    return allCreatures;
  }

  /// Melakukan serangan biasa.
  static BattleModel attack({
    required BattleModel battle,
    required String attackerId,
    required String defenderId,
    double damageMultiplier = 1.0,
  }) {
    if (battle.isFinished) return battle;

    final attacker = _findCreature(battle, attackerId);
    final defender = _findCreature(battle, defenderId);

    if (attacker == null || defender == null) return battle;
    if (!attacker.isAlive || !defender.isAlive) return battle;
    if (_isSameTeam(battle, attackerId, defenderId)) return battle;

    final damage = calculateDamage(
      attacker: attacker,
      defender: defender,
      skillMultiplier: damageMultiplier,
      battle: battle,
    );

    final damageResult = _applyDamageWithShield(
      battle: battle,
      targetId: defenderId,
      damage: damage,
    );

    final updatedBattle = damageResult.battle;

    return _updateStatus(
      updatedBattle,
      '${attacker.name} menyerang ${defender.name} sebesar '
      '$damage damage!',
    );
  }

  /// Melakukan pertahanan.
  static BattleModel defend({
    required BattleModel battle,
    required String creatureId,
  }) {
    if (battle.isFinished) return battle;

    final creature = _findCreature(battle, creatureId);

    if (creature == null || !creature.isAlive) return battle;

    final updatedCreature = creature.copyWith(isDefending: true);
    final updatedBattle = _replaceCreature(battle, updatedCreature);

    return _updateStatus(
      updatedBattle,
      '${creature.name} bersiap bertahan! Damage berikutnya berkurang 50%.',
    );
  }

  /// Memeriksa apakah skill dapat digunakan.

  /// Memeriksa apakah skill dapat digunakan.
  /// Mendukung skill dengan beberapa efek sekaligus.
  static bool canUseSkill({
    required BattleModel battle,
    required String attackerId,
    required String targetId,
    required BattleSkill skill,
    int availableEssence = 0,
    bool useBossCooldown = false,
  }) {
    if (battle.isFinished) return false;

    final attacker = _findCreature(battle, attackerId);

    if (attacker == null || !attacker.isAlive) return false;

    // Validasi Essence dan cooldown.
    if (availableEssence < skill.essenceCost) return false;

    if (useBossCooldown) {
      if ((battle.bossSkillCooldowns[skill.id] ?? 0) > 0) {
        return false;
      }
    } else {
      // Azariel menggunakan cooldown individual untuk setiap skill.
      if (attacker.id == 'eternal_001') {
        if ((attacker.skillCooldowns[skill.id] ?? 0) > 0) {
          return false;
        }
      } else {
        // Creature lain tetap menggunakan sistem cooldown lama.
        if (skill.essenceCost > 0) {
          if (attacker.ultimateCooldown > 0) return false;
        } else {
          if (attacker.signatureCooldown > 0) return false;
        }
      }
    }

    if (skill.cooldown < 0 || skill.essenceCost < 0) {
      return false;
    }
    // VALIDATE TAUNT
    if (skill.applyTaunt) {
      if (skill.tauntDuration <= 0) return false;

      if (skill.target != SkillTarget.singleEnemy &&
          skill.target != SkillTarget.allEnemies) {
        return false;
      }
    }
    // Validasi multiplier damage dan healing.
    if (skill.type == SkillType.damage && skill.powerMultiplier <= 0) {
      return false;
    }

    if (skill.type == SkillType.heal &&
        skill.powerMultiplier <= 0 &&
        skill.healMaxHpRatio <= 0) {
      return false;
    }

    // Validasi legacy stat effect.
    if (skill.type == SkillType.buff || skill.type == SkillType.debuff) {
      if (skill.affectedStat == null ||
          skill.statMultiplier == 0 ||
          skill.effectDuration <= 0) {
        return false;
      }
    }
    if (skill.shieldMaxHpRatio < 0 || skill.shieldMaxHpRatio > 1) {
      return false;
    }

    if (skill.shieldMaxHpRatio > 0 && skill.shieldDuration <= 0) {
      return false;
    }
    // Damage skill masih boleh menggunakan legacy debuff.
    if (skill.type == SkillType.damage && skill.affectedStat != null) {
      if (skill.statMultiplier == 0 || skill.effectDuration <= 0) {
        return false;
      }
    }

    // Validasi efek stat tambahan.
    for (final effect in [
      ...skill.selfStatEffects,
      ...skill.additionalStatEffects,
    ]) {
      if (effect.multiplier == 0 || effect.duration <= 0) {
        return false;
      }
    }

    // Validasi Mark.
    if (skill.applyMark) {
      if (skill.markId == null ||
          skill.markId!.isEmpty ||
          skill.markDuration <= 0) {
        return false;
      }
    }

    if (skill.bonusDamageAgainstMarked > 0 &&
        (skill.requiredMarkId == null || skill.requiredMarkId!.isEmpty)) {
      return false;
    }

    // Validasi Defense Ignore.
    if (skill.defenseIgnoreRatio < 0 || skill.defenseIgnoreRatio > 1) {
      return false;
    }

    // Validasi Damage Reduction.
    if (skill.damageReductionRatio < 0 || skill.damageReductionRatio > 1) {
      return false;
    }

    if (skill.damageReductionRatio > 0 && skill.damageReductionDuration <= 0) {
      return false;
    }

    // Validasi healing, lifesteal, dan debuff removal.
    if (skill.healMaxHpRatio < 0 ||
        skill.healMaxHpRatio > 1 ||
        skill.selfHealDamageRatio < 0 ||
        skill.alliesHealMultiplier < 0 ||
        skill.removeDebuffCount < 0) {
      return false;
    }

    // Healing seluruh sekutu hanya dapat digunakan oleh skill damage.
    if (skill.alliesHealMultiplier > 0 && skill.type != SkillType.damage) {
      return false;
    }

    // Skill harus mempunyai target yang valid.
    final targets = _getSkillTargets(
      battle: battle,
      attackerId: attackerId,
      targetId: targetId,
      skill: skill,
    );

    if (targets.isEmpty) return false;

    // Menentukan sisi target berdasarkan SkillTarget.
    switch (skill.target) {
      case SkillTarget.singleEnemy:
      case SkillTarget.allEnemies:
        return targets.every(
          (target) => !_isSameTeam(battle, attackerId, target.id),
        );

      case SkillTarget.self:
      case SkillTarget.singleAlly:
      case SkillTarget.allAllies:
        return targets.every(
          (target) => _isSameTeam(battle, attackerId, target.id),
        );
    }
  }

  /// Menentukan target berdasarkan jenis skill.
  static List<BattleCreature> _getSkillTargets({
    required BattleModel battle,
    required String attackerId,
    required String targetId,
    required BattleSkill skill,
  }) {
    final attacker = _findCreature(battle, attackerId);

    if (attacker == null || !attacker.isAlive) return [];

    final sameTeam = _isPlayerCreature(battle, attackerId);

    final List<BattleCreature> allies = sameTeam
        ? battle.livingPlayerTeam
        : battle.livingEnemyTeam;

    final List<BattleCreature> enemies = sameTeam
        ? battle.livingEnemyTeam
        : battle.livingPlayerTeam;

    switch (skill.target) {
      case SkillTarget.singleEnemy:
        return enemies.where((c) => c.id == targetId).toList();

      case SkillTarget.allEnemies:
        return enemies;

      case SkillTarget.self:
        return [attacker];

      case SkillTarget.singleAlly:
        return allies.where((c) => c.id == targetId).toList();

      case SkillTarget.allAllies:
        return allies;
    }
  }

  /// Menggunakan skill.
  /// Untuk skill area atau self, targetId dapat diisi attackerId.

  /// Menggunakan skill dengan dukungan berbagai efek gabungan.
  static BattleModel useSkill({
    required BattleModel battle,
    required String attackerId,
    required String targetId,
    required BattleSkill skill,
    int availableEssence = 0,
    bool useBossCooldown = false,
  }) {
    if (!canUseSkill(
      battle: battle,
      attackerId: attackerId,
      targetId: targetId,
      skill: skill,
      availableEssence: availableEssence,
      useBossCooldown: useBossCooldown,
    )) {
      return battle;
    }

    final targets = _getSkillTargets(
      battle: battle,
      attackerId: attackerId,
      targetId: targetId,
      skill: skill,
    );

    final isUltimate = skill.essenceCost > 0;

    var updatedBattle = battle;
    final logs = <String>[];
    var totalDamageDealt = 0;

    // Memproses setiap target.
    for (final target in targets) {
      var currentTarget = _findCreature(updatedBattle, target.id);

      if (currentTarget == null || !currentTarget.isAlive) {
        continue;
      }

      final currentAttacker = _findCreature(updatedBattle, attackerId);

      if (currentAttacker == null || !currentAttacker.isAlive) {
        break;
      }

      // DAMAGE
      if (skill.type == SkillType.damage) {
        final damage = calculateDamage(
          attacker: currentAttacker,
          defender: currentTarget,
          skillMultiplier: skill.powerMultiplier,
          battle: updatedBattle,
          defenseIgnoreRatio: skill.defenseIgnoreRatio,
          bonusDamageAgainstMarked: skill.bonusDamageAgainstMarked,
          requiredMarkId: skill.requiredMarkId,
        );

        final damageResult = _applyDamageWithShield(
          battle: updatedBattle,
          targetId: currentTarget.id,
          damage: damage,
        );

        updatedBattle = damageResult.battle;

        currentTarget =
            _findCreature(updatedBattle, currentTarget.id) ?? currentTarget;

        totalDamageDealt += damageResult.hpDamage;

        logs.add(
          '${currentAttacker.name} menggunakan ${skill.name} kepada '
          '${currentTarget.name}, menghasilkan $damage damage '
          '(HP berkurang ${damageResult.hpDamage}, '
          'Shield menyerap ${damageResult.absorbed})!',
        );
      }
      // APPLY TAUNT
      // Taunt hanya diterapkan jika target masih hidup setelah menerima damage.
      if (skill.applyTaunt && currentTarget.isAlive) {
        final tauntDuration =
            (skill.tauntDuration - currentTarget.debuffDurationReduction)
                .clamp(1, skill.tauntDuration)
                .toInt();

        final tauntEffect = BattleStatusEffect(
          id: '${skill.id}_${currentTarget.id}_taunt',
          targetCreatureId: currentTarget.id,
          sourceCreatureId: attackerId,
          skillName: skill.name,
          effectType: BattleEffectType.taunt,
          type: SkillType.debuff,
          remainingTurns: tauntDuration,
        );

        updatedBattle = _addOrRefreshEffect(
          battle: updatedBattle,
          effect: tauntEffect,
        );

        logs.add(
          '${currentTarget.name} terkena Taunt dari '
          '${currentAttacker.name} selama $tauntDuration giliran!',
        );
      }
      // HEAL
      if (skill.type == SkillType.heal) {
        final healAmount = skill.healMaxHpRatio > 0
            ? (currentTarget.maxHp * skill.healMaxHpRatio).round()
            : (getEffectiveAttack(
                        battle: updatedBattle,
                        creature: currentAttacker,
                      ) *
                      skill.powerMultiplier)
                  .round();

        final actualHeal = (currentTarget.maxHp - currentTarget.currentHp)
            .clamp(0, healAmount)
            .toInt();

        currentTarget = currentTarget.copyWith(
          currentHp: (currentTarget.currentHp + healAmount).clamp(
            0,
            currentTarget.maxHp,
          ),
        );

        updatedBattle = _replaceCreature(updatedBattle, currentTarget);

        logs.add(
          '${currentAttacker.name} menggunakan ${skill.name} dan '
          'memulihkan $actualHeal HP ${currentTarget.name}!',
        );
      }

      // LEGACY BUFF / DEBUFF
      if ((skill.type == SkillType.buff || skill.type == SkillType.debuff) &&
          skill.affectedStat != null) {
        final isDebuff = skill.type == SkillType.debuff;

        final effect = BattleStatusEffect(
          id:
              '${skill.id}_${currentTarget.id}_${battle.turnNumber}_'
              '${updatedBattle.statusEffects.length}',
          targetCreatureId: currentTarget.id,
          sourceCreatureId: attackerId,
          skillName: skill.name,
          type: skill.type,
          affectedStat: skill.affectedStat,
          statMultiplier: skill.statMultiplier,
          remainingTurns: _getEffectDuration(
            skill: skill,
            target: currentTarget,
            isDebuff: isDebuff,
          ),
        );

        updatedBattle = _addOrRefreshEffect(
          battle: updatedBattle,
          effect: effect,
        );

        final percentage = (skill.statMultiplier.abs() * 100).round();

        logs.add(
          '${skill.name} membuat ${skill.affectedStat!.name} '
          '${isDebuff ? 'menurun' : 'meningkat'} $percentage% pada '
          '${currentTarget.name}!',
        );
      }

      // LEGACY DEBUFF PADA DAMAGE SKILL
      if (skill.type == SkillType.damage &&
          skill.affectedStat != null &&
          currentTarget.isAlive) {
        final effect = BattleStatusEffect(
          id:
              '${skill.id}_${currentTarget.id}_${battle.turnNumber}_'
              '${updatedBattle.statusEffects.length}',
          targetCreatureId: currentTarget.id,
          sourceCreatureId: attackerId,
          skillName: skill.name,
          type: SkillType.debuff,
          affectedStat: skill.affectedStat,
          statMultiplier: skill.statMultiplier,
          remainingTurns: _getEffectDuration(
            skill: skill,
            target: currentTarget,
            isDebuff: true,
          ),
        );

        updatedBattle = _addOrRefreshEffect(
          battle: updatedBattle,
          effect: effect,
        );

        final percentage = (skill.statMultiplier.abs() * 100).round();

        logs.add(
          '${currentTarget.name} terkena debuff '
          '${skill.affectedStat!.name} sebesar $percentage%!',
        );
      }

      // ADDITIONAL STAT EFFECTS
      // Multiplier negatif = debuff.
      // Multiplier positif = buff.
      if (currentTarget.isAlive) {
        for (final statEffect in skill.additionalStatEffects) {
          final isDebuff = statEffect.multiplier < 0;

          final effect = BattleStatusEffect(
            id:
                '${skill.id}_${currentTarget.id}_${statEffect.stat.name}_'
                '${updatedBattle.statusEffects.length}',
            targetCreatureId: currentTarget.id,
            sourceCreatureId: attackerId,
            skillName: skill.name,
            type: isDebuff ? SkillType.debuff : SkillType.buff,
            affectedStat: statEffect.stat,
            statMultiplier: statEffect.multiplier,
            remainingTurns: _getEffectDuration(
              skill: skill,
              target: currentTarget,
              isDebuff: isDebuff,
              customDuration: statEffect.duration,
            ),
          );

          updatedBattle = _addOrRefreshEffect(
            battle: updatedBattle,
            effect: effect,
          );

          final percentage = (statEffect.multiplier.abs() * 100).round();

          logs.add(
            '${currentTarget.name} mengalami '
            '${statEffect.stat.name} '
            '${isDebuff ? 'penurunan' : 'peningkatan'} $percentage% '
            'selama ${statEffect.duration} giliran!',
          );
        }
      }

      // APPLY MARK
      if (skill.applyMark && currentTarget.isAlive) {
        final mark = BattleStatusEffect(
          id: '${skill.id}_${currentTarget.id}_mark',
          targetCreatureId: currentTarget.id,
          sourceCreatureId: attackerId,
          skillName: skill.name,
          effectType: BattleEffectType.mark,
          type: SkillType.debuff,
          effectKey: skill.markId,
          remainingTurns: _getEffectDuration(
            skill: skill,
            target: currentTarget,
            isDebuff: true,
            customDuration: skill.markDuration,
          ),
        );

        updatedBattle = _addOrRefreshEffect(
          battle: updatedBattle,
          effect: mark,
        );

        logs.add('${currentTarget.name} terkena Mark ${skill.markId}!');
      }

      // DAMAGE REDUCTION
      if (skill.damageReductionRatio > 0) {
        final reduction = BattleStatusEffect(
          id: '${skill.id}_${currentTarget.id}_reduction',
          targetCreatureId: currentTarget.id,
          sourceCreatureId: attackerId,
          skillName: skill.name,
          effectType: BattleEffectType.damageReduction,
          type: SkillType.buff,
          damageReductionRatio: skill.damageReductionRatio,
          remainingTurns: skill.damageReductionDuration,
        );

        updatedBattle = _addOrRefreshEffect(
          battle: updatedBattle,
          effect: reduction,
        );

        final percentage = (skill.damageReductionRatio * 100).round();

        logs.add(
          '${currentTarget.name} mendapatkan perlindungan '
          'pengurangan damage $percentage%!',
        );
      }
      // SHIELD
      if (skill.shieldMaxHpRatio > 0 && currentTarget.isAlive) {
        final shieldAmount = (currentTarget.maxHp * skill.shieldMaxHpRatio)
            .round();

        if (shieldAmount > 0) {
          final shieldTargetId = currentTarget.id;

          currentTarget = currentTarget.copyWith(shieldHp: shieldAmount);

          updatedBattle = _replaceCreature(updatedBattle, currentTarget);

          // Satu target hanya memiliki satu Shield aktif.
          final remainingEffects = updatedBattle.statusEffects
              .where(
                (effect) =>
                    effect.targetCreatureId != shieldTargetId ||
                    effect.effectType != BattleEffectType.shield,
              )
              .toList();

          updatedBattle = updatedBattle.copyWith(
            statusEffects: remainingEffects,
          );

          final shieldEffect = BattleStatusEffect(
            id: '${skill.id}_${shieldTargetId}_shield',
            targetCreatureId: shieldTargetId,
            sourceCreatureId: attackerId,
            skillName: skill.name,
            effectType: BattleEffectType.shield,
            type: SkillType.buff,
            remainingTurns: skill.shieldDuration,
          );

          updatedBattle = _addOrRefreshEffect(
            battle: updatedBattle,
            effect: shieldEffect,
          );

          logs.add(
            '${currentTarget.name} mendapatkan Shield $shieldAmount '
            'selama ${skill.shieldDuration} giliran!',
          );
        }
      }
      // REMOVE DEBUFF
      if (skill.removeDebuffCount > 0) {
        final beforeCount = updatedBattle.statusEffects
            .where(
              (effect) =>
                  effect.targetCreatureId == currentTarget!.id &&
                  effect.type == SkillType.debuff &&
                  effect.effectType == BattleEffectType.statModifier,
            )
            .length;

        updatedBattle = _removeDebuffs(
          battle: updatedBattle,
          targetId: currentTarget.id,
          count: skill.removeDebuffCount,
        );

        final removedCount =
            beforeCount -
            updatedBattle.statusEffects
                .where(
                  (effect) =>
                      effect.targetCreatureId == currentTarget!.id &&
                      effect.type == SkillType.debuff &&
                      effect.effectType == BattleEffectType.statModifier,
                )
                .length;

        if (removedCount > 0) {
          logs.add(
            '${currentTarget.name} terbebas dari '
            '$removedCount debuff!',
          );
        }
      }
    }
    // HEAL SELURUH SEKUTU SETELAH DAMAGE
    if (skill.alliesHealMultiplier > 0 &&
        skill.type == SkillType.damage &&
        totalDamageDealt > 0) {
      final currentAttacker = _findCreature(updatedBattle, attackerId);

      if (currentAttacker != null && currentAttacker.isAlive) {
        final healAmount =
            (getEffectiveAttack(
                      battle: updatedBattle,
                      creature: currentAttacker,
                    ) *
                    skill.alliesHealMultiplier)
                .round();

        final isPlayerAttacker = _isPlayerCreature(updatedBattle, attackerId);

        final allies = isPlayerAttacker
            ? updatedBattle.livingPlayerTeam
            : updatedBattle.livingEnemyTeam;

        for (final ally in allies) {
          final currentAlly = _findCreature(updatedBattle, ally.id);

          if (currentAlly == null || !currentAlly.isAlive) {
            continue;
          }

          final actualHeal = (currentAlly.maxHp - currentAlly.currentHp)
              .clamp(0, healAmount)
              .toInt();

          if (actualHeal <= 0) continue;

          final healedAlly = currentAlly.copyWith(
            currentHp: currentAlly.currentHp + actualHeal,
          );

          updatedBattle = _replaceCreature(updatedBattle, healedAlly);

          logs.add(
            '${currentAttacker.name} memulihkan '
            '$actualHeal HP ${currentAlly.name} '
            'melalui ${skill.name}!',
          );
        }
      }
    }
    // SELF STAT EFFECTS
    final updatedAttacker = _findCreature(updatedBattle, attackerId);

    if (updatedAttacker != null && updatedAttacker.isAlive) {
      for (final statEffect in skill.selfStatEffects) {
        final isDebuff = statEffect.multiplier < 0;

        final effect = BattleStatusEffect(
          id: '${skill.id}_${attackerId}_self_${statEffect.stat.name}',
          targetCreatureId: attackerId,
          sourceCreatureId: attackerId,
          skillName: skill.name,
          type: isDebuff ? SkillType.debuff : SkillType.buff,
          affectedStat: statEffect.stat,
          statMultiplier: statEffect.multiplier,
          remainingTurns: _getEffectDuration(
            skill: skill,
            target: updatedAttacker,
            isDebuff: isDebuff,
            customDuration: statEffect.duration,
          ),
        );

        updatedBattle = _addOrRefreshEffect(
          battle: updatedBattle,
          effect: effect,
        );

        final percentage = (statEffect.multiplier.abs() * 100).round();

        logs.add(
          '${updatedAttacker.name} mendapatkan '
          '${statEffect.stat.name} '
          '${isDebuff ? 'penurunan' : 'peningkatan'} $percentage%!',
        );
      }
    }

    // LIFESTEAL
    if (skill.selfHealDamageRatio > 0 && totalDamageDealt > 0) {
      final currentAttacker = _findCreature(updatedBattle, attackerId);

      if (currentAttacker != null && currentAttacker.isAlive) {
        final healAmount = (totalDamageDealt * skill.selfHealDamageRatio)
            .round();

        final actualHeal = (currentAttacker.maxHp - currentAttacker.currentHp)
            .clamp(0, healAmount)
            .toInt();

        if (actualHeal > 0) {
          final healedAttacker = currentAttacker.copyWith(
            currentHp: currentAttacker.currentHp + actualHeal,
          );

          updatedBattle = _replaceCreature(updatedBattle, healedAttacker);

          logs.add(
            '${currentAttacker.name} memulihkan '
            '$actualHeal HP dari damage yang diberikan!',
          );
        }
      }
    }

    // COOLDOWN
    if (useBossCooldown) {
      updatedBattle = updatedBattle.copyWith(
        bossSkillCooldowns: {
          ...updatedBattle.bossSkillCooldowns,
          skill.id: skill.cooldown,
        },
      );
    } else {
      final currentAttacker = _findCreature(updatedBattle, attackerId);

      if (currentAttacker != null) {
        BattleCreature cooldownAttacker;

        if (currentAttacker.id == 'eternal_001') {
          // Simpan cooldown berdasarkan ID skill Azariel.
          final updatedSkillCooldowns = {
            ...currentAttacker.skillCooldowns,
            skill.id: skill.cooldown,
          };

          cooldownAttacker = currentAttacker.copyWith(
            skillCooldowns: updatedSkillCooldowns,
          );
        } else {
          // Creature lain tetap menggunakan signature/ultimate.
          cooldownAttacker = currentAttacker.copyWith(
            signatureCooldown: isUltimate ? null : skill.cooldown,
            ultimateCooldown: isUltimate ? skill.cooldown : null,
          );
        }

        updatedBattle = _replaceCreature(updatedBattle, cooldownAttacker);
      }
    }

    for (final log in logs) {
      updatedBattle = _updateStatus(updatedBattle, log);
    }

    return updatedBattle;
  }

  /// Menghitung durasi efek dengan mempertimbangkan passive debuff.
  static int _getEffectDuration({
    required BattleSkill skill,
    required BattleCreature target,
    required bool isDebuff,
    int? customDuration,
  }) {
    final duration = customDuration ?? skill.effectDuration;

    if (!isDebuff) return duration;
    if (duration <= 0) return 0;

    return (duration - target.debuffDurationReduction)
        .clamp(1, duration)
        .toInt();
  }

  /// Menghapus sejumlah debuff stat modifier dari target.
  static BattleModel _removeDebuffs({
    required BattleModel battle,
    required String targetId,
    required int count,
  }) {
    if (count <= 0) return battle;

    final debuffs = battle.statusEffects
        .where(
          (effect) =>
              effect.targetCreatureId == targetId &&
              effect.type == SkillType.debuff &&
              effect.effectType == BattleEffectType.statModifier,
        )
        .toList();

    if (debuffs.isEmpty) return battle;

    final removeIds = debuffs.take(count).map((effect) => effect.id).toSet();

    return battle.copyWith(
      statusEffects: battle.statusEffects
          .where((effect) => !removeIds.contains(effect.id))
          .toList(),
    );
  }

  static ({BattleModel battle, int hpDamage, int absorbed})
  _applyDamageWithShield({
    required BattleModel battle,
    required String targetId,
    required int damage,
  }) {
    final target = _findCreature(battle, targetId);

    if (target == null || !target.isAlive || damage <= 0) {
      return (battle: battle, hpDamage: 0, absorbed: 0);
    }

    final absorbed = damage.clamp(0, target.shieldHp).toInt();
    final remainingDamage = damage - absorbed;

    final hpDamage = remainingDamage.clamp(0, target.currentHp).toInt();

    final updatedTarget = target.copyWith(
      currentHp: target.currentHp - hpDamage,
      shieldHp: target.shieldHp - absorbed,
      isDefending: false,
    );

    var updatedBattle = _replaceCreature(battle, updatedTarget);

    // Hapus efek Shield ketika kapasitasnya habis.
    if (updatedTarget.shieldHp <= 0 && absorbed > 0) {
      updatedBattle = updatedBattle.copyWith(
        statusEffects: updatedBattle.statusEffects
            .where(
              (effect) =>
                  effect.targetCreatureId != targetId ||
                  effect.effectType != BattleEffectType.shield,
            )
            .toList(),
      );
    }

    return (battle: updatedBattle, hpDamage: hpDamage, absorbed: absorbed);
  }

  /// Memasang atau memperbarui status effect.
  /// Efek dengan jenis dan key yang sama pada target yang sama
  /// akan diperbarui, bukan ditumpuk.

  static BattleModel _addOrRefreshEffect({
    required BattleModel battle,
    required BattleStatusEffect effect,
  }) {
    final existingIndex = battle.statusEffects.indexWhere(
      (existing) =>
          existing.targetCreatureId == effect.targetCreatureId &&
          existing.sourceCreatureId == effect.sourceCreatureId &&
          existing.skillName == effect.skillName &&
          existing.effectType == effect.effectType &&
          existing.affectedStat == effect.affectedStat &&
          existing.effectKey == effect.effectKey,
    );

    final updatedEffects = [...battle.statusEffects];

    if (existingIndex >= 0) {
      updatedEffects[existingIndex] = effect;
    } else {
      updatedEffects.add(effect);
    }

    return battle.copyWith(statusEffects: updatedEffects);
  }

  /// Mengurangi cooldown skill saat creature mendapat giliran.
  static BattleModel reduceCooldownForCreature({
    required BattleModel battle,
    required String creatureId,
  }) {
    final creature = _findCreature(battle, creatureId);

    if (creature == null || !creature.isAlive) return battle;

    // Azariel menggunakan cooldown individual per skill.
    if (creature.id == 'eternal_001') {
      if (creature.skillCooldowns.isEmpty) return battle;

      final updatedSkillCooldowns = {
        for (final entry in creature.skillCooldowns.entries)
          entry.key: entry.value > 0 ? entry.value - 1 : 0,
      };

      final updatedCreature = creature.copyWith(
        skillCooldowns: updatedSkillCooldowns,
      );

      return _replaceCreature(battle, updatedCreature);
    }

    // Creature lainnya menggunakan sistem cooldown lama.
    if (creature.signatureCooldown <= 0 && creature.ultimateCooldown <= 0) {
      return battle;
    }

    final updatedCreature = creature.copyWith(
      signatureCooldown: creature.signatureCooldown > 0
          ? creature.signatureCooldown - 1
          : 0,
      ultimateCooldown: creature.ultimateCooldown > 0
          ? creature.ultimateCooldown - 1
          : 0,
    );

    return _replaceCreature(battle, updatedCreature);
  }

  /// Mengurangi durasi efek setelah creature menyelesaikan gilirannya.
  static BattleModel tickStatusEffectsForCreature({
    required BattleModel battle,
    required String creatureId,
  }) {
    final updatedEffects = <BattleStatusEffect>[];
    final expiredShieldTargets = <String>{};

    for (final effect in battle.statusEffects) {
      if (effect.targetCreatureId != creatureId) {
        updatedEffects.add(effect);
        continue;
      }

      final remaining = effect.remainingTurns - 1;

      if (remaining > 0) {
        updatedEffects.add(effect.copyWith(remainingTurns: remaining));
      } else if (effect.effectType == BattleEffectType.shield) {
        expiredShieldTargets.add(effect.targetCreatureId);
      }
    }

    var updatedBattle = battle.copyWith(statusEffects: updatedEffects);

    // Bersihkan kapasitas Shield setelah durasinya habis.
    for (final targetId in expiredShieldTargets) {
      final hasRemainingShield = updatedBattle.statusEffects.any(
        (effect) =>
            effect.targetCreatureId == targetId &&
            effect.effectType == BattleEffectType.shield &&
            effect.remainingTurns > 0,
      );

      if (hasRemainingShield) continue;

      final target = _findCreature(updatedBattle, targetId);

      if (target != null && target.shieldHp > 0) {
        updatedBattle = _replaceCreature(
          updatedBattle,
          target.copyWith(clearShield: true),
        );
      }
    }

    return updatedBattle;
  }

  static bool _isPlayerCreature(BattleModel battle, String creatureId) {
    return battle.playerTeam.any((creature) => creature.id == creatureId);
  }

  static bool _isSameTeam(BattleModel battle, String firstId, String secondId) {
    return _isPlayerCreature(battle, firstId) ==
        _isPlayerCreature(battle, secondId);
  }

  static BattleModel _updateStatus(BattleModel battle, String log) {
    return battle.copyWith(
      status: battle.calculatedStatus,
      battleLogs: [...battle.battleLogs, log],
    );
  }

  static BattleCreature? _findCreature(BattleModel battle, String id) {
    for (final creature in [...battle.playerTeam, ...battle.enemyTeam]) {
      if (creature.id == id) return creature;
    }

    return null;
  }

  static BattleModel _replaceCreature(
    BattleModel battle,
    BattleCreature updatedCreature,
  ) {
    final updatedPlayers = battle.playerTeam.map((creature) {
      return creature.id == updatedCreature.id ? updatedCreature : creature;
    }).toList();

    final updatedEnemies = battle.enemyTeam.map((creature) {
      return creature.id == updatedCreature.id ? updatedCreature : creature;
    }).toList();

    return battle.copyWith(
      playerTeam: updatedPlayers,
      enemyTeam: updatedEnemies,
    );
  }
}
