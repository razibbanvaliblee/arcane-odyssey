
import '../models/battle_creature.dart';
import '../models/battle_model.dart';
import '../models/battle_skill.dart';

class BattleService {
  /// Menghitung damage serangan.
  static int calculateDamage({
    required BattleCreature attacker,
    required BattleCreature defender,
    double skillMultiplier = 1.0,
  }) {
    final elementMultiplier = _getElementMultiplier(
      attacker.element,
      defender.element,
    );

    final defenseMultiplier = defender.isDefending ? 0.5 : 1.0;

    final rawDamage =
        attacker.attack * skillMultiplier * elementMultiplier;

    final damage = (rawDamage - defender.defense * 0.5) *
        defenseMultiplier;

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

      if (speedComparison != 0) {
        return speedComparison;
      }

      return a.id.compareTo(b.id);
    });

    return allCreatures;
  }

  /// Melakukan serangan biasa.
  static BattleModel attack({
    required BattleModel battle,
    required String attackerId,
    required String defenderId,
  }) {
    if (battle.isFinished) return battle;

    final attacker = _findCreature(battle, attackerId);
    final defender = _findCreature(battle, defenderId);

    if (attacker == null || defender == null) return battle;
    if (!attacker.isAlive || !defender.isAlive) return battle;

    final damage = calculateDamage(
      attacker: attacker,
      defender: defender,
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

    final updatedCreature = creature.copyWith(
      isDefending: true,
    );

    final updatedBattle = _replaceCreature(battle, updatedCreature);

    return _updateStatus(
      updatedBattle,
      '${creature.name} bersiap bertahan! Damage berikutnya berkurang 50%.',
    );
  }

  /// Menggunakan skill terhadap satu target.
  static BattleModel useSkill({
    required BattleModel battle,
    required String attackerId,
    required String targetId,
    required BattleSkill skill,
  }) {
    if (battle.isFinished) return battle;

    final attacker = _findCreature(battle, attackerId);
    final target = _findCreature(battle, targetId);

    if (attacker == null || target == null) return battle;
    if (!attacker.isAlive || !target.isAlive) return battle;
    if (attacker.skillCooldown > 0) return battle;

    if (skill.type == SkillType.damage) {
      final damage = calculateDamage(
        attacker: attacker,
        defender: target,
        skillMultiplier: skill.powerMultiplier,
      );

      final updatedTarget = target.copyWith(
        currentHp: (target.currentHp - damage).clamp(0, target.maxHp),
        isDefending: false,
      );

      final updatedBattle = _replaceCreature(battle, updatedTarget);

      final updatedAttacker = attacker.copyWith(
        skillCooldown: skill.cooldown,
      );

      final battleWithCooldown = _replaceCreature(
        updatedBattle,
        updatedAttacker,
      );

      return _updateStatus(
        battleWithCooldown,
        '${attacker.name} menggunakan ${skill.name} dan memberikan $damage damage kepada ${target.name}!',
      );
    }

    if (skill.type == SkillType.heal) {
      final healAmount = (attacker.attack * skill.powerMultiplier).round();

      final updatedTarget = target.copyWith(
        currentHp: (target.currentHp + healAmount).clamp(0, target.maxHp),
      );

      // Perbarui target terlebih dahulu agar HP hasil heal tidak tertimpa.
      final updatedBattle = _replaceCreature(battle, updatedTarget);

      // Jika attacker dan target adalah creature yang sama,
      // cooldown langsung diterapkan pada data yang sudah diperbarui.
      if (attacker.id == target.id) {
        return _updateStatus(
          _replaceCreature(
            updatedBattle,
            updatedTarget.copyWith(
              skillCooldown: skill.cooldown,
            ),
          ),
          '${attacker.name} menggunakan ${skill.name} dan memulihkan $healAmount HP!',
        );
      }

      final updatedAttacker = attacker.copyWith(
        skillCooldown: skill.cooldown,
      );

      final battleWithCooldown = _replaceCreature(
        updatedBattle,
        updatedAttacker,
      );

      return _updateStatus(
        battleWithCooldown,
        '${attacker.name} menggunakan ${skill.name} dan memulihkan $healAmount HP ${target.name}!',
      );
    }

    return battle;
  }

  /// Mengurangi cooldown seluruh creature.
  static BattleModel reduceCooldowns(BattleModel battle) {
    final updatedPlayers = battle.playerTeam.map((creature) {
      if (creature.skillCooldown <= 0) return creature;

      return creature.copyWith(
        skillCooldown: creature.skillCooldown - 1,
      );
    }).toList();

    final updatedEnemies = battle.enemyTeam.map((creature) {
      if (creature.skillCooldown <= 0) return creature;

      return creature.copyWith(
        skillCooldown: creature.skillCooldown - 1,
      );
    }).toList();

    return battle.copyWith(
      playerTeam: updatedPlayers,
      enemyTeam: updatedEnemies,
    );
  }

  /// Mengganti status pertarungan setelah aksi.
  static BattleModel _updateStatus(
    BattleModel battle,
    String log,
  ) {
    final logs = [
      ...battle.battleLogs,
      log,
    ];

    return battle.copyWith(
      status: battle.calculatedStatus,
      battleLogs: logs,
    );
  }

  /// Mencari creature berdasarkan ID.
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

  /// Memperbarui data creature dalam tim.
  static BattleModel _replaceCreature(
    BattleModel battle,
    BattleCreature updatedCreature,
  ) {
    final updatedPlayers = battle.playerTeam.map((creature) {
      return creature.id == updatedCreature.id
          ? updatedCreature
          : creature;
    }).toList();

    final updatedEnemies = battle.enemyTeam.map((creature) {
      return creature.id == updatedCreature.id
          ? updatedCreature
          : creature;
    }).toList();

    return battle.copyWith(
      playerTeam: updatedPlayers,
      enemyTeam: updatedEnemies,
    );
  }
}
