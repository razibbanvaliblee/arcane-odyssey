
import '../models/battle_creature.dart';
import '../models/battle_model.dart';
import '../models/battle_skill.dart';
import '../models/battle_status_effect.dart';

class BattleService {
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

  static int _getEffectiveStat({
    required BattleModel battle,
    required BattleCreature creature,
    required SkillStat stat,
    required int baseValue,
  }) {
    final modifiers = battle.statusEffects
        .where(
          (effect) =>
              effect.targetCreatureId == creature.id &&
              effect.affectedStat == stat &&
              effect.remainingTurns > 0,
        )
        .fold<double>(
          0,
          (total, effect) => total + effect.statMultiplier,
        );

    // Beberapa efek dijumlahkan. Statistik tidak bisa turun di bawah 20%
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

    final rawDamage =
        attack * skillMultiplier * elementMultiplier;

    final damage =
        (rawDamage - defense * 0.5) * defenseMultiplier;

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

  /// Mengambil urutan giliran berdasarkan SPD.
  static List<BattleCreature> getTurnOrder(BattleModel battle) {
    final allCreatures = [
      ...battle.livingPlayerTeam,
      ...battle.livingEnemyTeam,
    ];

    allCreatures.sort((a, b) {
      final speedComparison = b.speed.compareTo(a.speed);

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

    final newDefender = defender.copyWith(
      currentHp: (defender.currentHp - damage).clamp(0, defender.maxHp),
      isDefending: false,
    );

    final updatedBattle = _replaceCreature(battle, newDefender);

    return _updateStatus(
      updatedBattle,
      '${attacker.name} menyerang ${defender.name} sebesar $damage damage!',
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
  static bool canUseSkill({
    required BattleModel battle,
    required String attackerId,
    required String targetId,
    required BattleSkill skill,
    int availableEssence = 0,
  }) {
    if (battle.isFinished) return false;

    final attacker = _findCreature(battle, attackerId);

    if (attacker == null || !attacker.isAlive) return false;
    if (availableEssence < skill.essenceCost) return false;

    if (skill.essenceCost > 0) {
      if (attacker.ultimateCooldown > 0) return false;
    } else {
      if (attacker.signatureCooldown > 0) return false;
    }

    if (skill.cooldown < 0 || skill.essenceCost < 0) return false;

    if (skill.type == SkillType.buff ||
        skill.type == SkillType.debuff) {
      if (skill.affectedStat == null ||
          skill.statMultiplier == 0 ||
          skill.effectDuration <= 0) {
        return false;
      }
    }

    final targets = _getSkillTargets(
      battle: battle,
      attackerId: attackerId,
      targetId: targetId,
      skill: skill,
    );

    if (targets.isEmpty) return false;

    if (skill.type == SkillType.damage ||
        skill.type == SkillType.debuff) {
      return targets.every(
        (target) => !_isSameTeam(battle, attackerId, target.id),
      );
    }

    if (skill.type == SkillType.heal ||
        skill.type == SkillType.buff) {
      return targets.every(
        (target) => _isSameTeam(battle, attackerId, target.id),
      );
    }

    return false;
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

    List<BattleCreature> allies = sameTeam
        ? battle.livingPlayerTeam
        : battle.livingEnemyTeam;

    List<BattleCreature> enemies = sameTeam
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
  static BattleModel useSkill({
    required BattleModel battle,
    required String attackerId,
    required String targetId,
    required BattleSkill skill,
    int availableEssence = 0,
  }) {
    if (!canUseSkill(
      battle: battle,
      attackerId: attackerId,
      targetId: targetId,
      skill: skill,
      availableEssence: availableEssence,
    )) {
      return battle;
    }

    final attacker = _findCreature(battle, attackerId)!;
    final targets = _getSkillTargets(
      battle: battle,
      attackerId: attackerId,
      targetId: targetId,
      skill: skill,
    );

    final isUltimate = skill.essenceCost > 0;
    var updatedBattle = battle;
    final logs = <String>[];

    for (final target in targets) {
      final currentTarget = _findCreature(updatedBattle, target.id);

      if (currentTarget == null || !currentTarget.isAlive) continue;

      if (skill.type == SkillType.damage) {
        final currentAttacker =
            _findCreature(updatedBattle, attackerId)!;

        final damage = calculateDamage(
          attacker: currentAttacker,
          defender: currentTarget,
          skillMultiplier: skill.powerMultiplier,
          battle: updatedBattle,
        );

        final updatedTarget = currentTarget.copyWith(
          currentHp: (currentTarget.currentHp - damage)
              .clamp(0, currentTarget.maxHp),
          isDefending: false,
        );

        updatedBattle = _replaceCreature(updatedBattle, updatedTarget);

        logs.add(
          '${currentAttacker.name} menggunakan ${skill.name} kepada '
          '${currentTarget.name}, menghasilkan $damage damage!',
        );
      } else if (skill.type == SkillType.heal) {
        final effectiveAttack = getEffectiveAttack(
          battle: updatedBattle,
          creature: attacker,
        );

        final healAmount =
            (effectiveAttack * skill.powerMultiplier).round();

        final actualHeal = (currentTarget.maxHp - currentTarget.currentHp)
            .clamp(0, healAmount);

        final updatedTarget = currentTarget.copyWith(
          currentHp: (currentTarget.currentHp + healAmount)
              .clamp(0, currentTarget.maxHp),
        );

        updatedBattle = _replaceCreature(updatedBattle, updatedTarget);

        logs.add(
          '${attacker.name} menggunakan ${skill.name} dan memulihkan '
          '$actualHeal HP ${currentTarget.name}!',
        );
      } else if (skill.type == SkillType.buff ||
          skill.type == SkillType.debuff) {
        final effect = BattleStatusEffect(
          id: '${skill.id}_${currentTarget.id}_'
              '${battle.turnNumber}_${updatedBattle.statusEffects.length}',
          targetCreatureId: currentTarget.id,
          sourceCreatureId: attackerId,
          skillName: skill.name,
          type: skill.type,
          affectedStat: skill.affectedStat!,
          statMultiplier: skill.statMultiplier,
          remainingTurns: skill.effectDuration,
        );

        updatedBattle = updatedBattle.copyWith(
          statusEffects: [
            ...updatedBattle.statusEffects,
            effect,
          ],
        );

        final percentage = (skill.statMultiplier.abs() * 100).round();

        logs.add(
          '${attacker.name} menggunakan ${skill.name} pada '
          '${currentTarget.name}. ${skill.affectedStat!.name} '
          '${skill.type == SkillType.buff ? 'meningkat' : 'menurun'} '
          '$percentage% selama ${skill.effectDuration} giliran!',
        );
      }
    }

    final currentAttacker = _findCreature(updatedBattle, attackerId)!;

    final updatedAttacker = currentAttacker.copyWith(
      signatureCooldown: isUltimate ? null : skill.cooldown,
      ultimateCooldown: isUltimate ? skill.cooldown : null,
    );

    updatedBattle = _replaceCreature(updatedBattle, updatedAttacker);

    for (final log in logs) {
      updatedBattle = _updateStatus(updatedBattle, log);
    }

    return updatedBattle;
  }

  /// Mengurangi cooldown saat creature mendapat giliran.
  static BattleModel reduceCooldownForCreature({
    required BattleModel battle,
    required String creatureId,
  }) {
    final creature = _findCreature(battle, creatureId);

    if (creature == null || !creature.isAlive) return battle;

    if (creature.signatureCooldown <= 0 &&
        creature.ultimateCooldown <= 0) {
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

    for (final effect in battle.statusEffects) {
      if (effect.targetCreatureId != creatureId) {
        updatedEffects.add(effect);
        continue;
      }

      final remaining = effect.remainingTurns - 1;

      if (remaining > 0) {
        updatedEffects.add(effect.copyWith(remainingTurns: remaining));
      }
    }

    return battle.copyWith(statusEffects: updatedEffects);
  }

  static bool _isPlayerCreature(BattleModel battle, String creatureId) {
    return battle.playerTeam.any((creature) => creature.id == creatureId);
  }

  static bool _isSameTeam(
    BattleModel battle,
    String firstId,
    String secondId,
  ) {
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
    for (final creature in [
      ...battle.playerTeam,
      ...battle.enemyTeam,
    ]) {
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
