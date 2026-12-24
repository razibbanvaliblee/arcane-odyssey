import 'dart:math';

import '../data/boss_raid_data.dart';
import '../models/battle_creature.dart';
import '../models/battle_model.dart';
import '../models/item_model.dart';
import '../models/rarity_model.dart';
import 'battle_service.dart';

class BossRaidBattleResult {
  final BattleModel battle;
  final String actionName;
  final int bossTurnNumber;
  final bool isSpecialAttack;
  final int totalDamage;
  final int lifesteal;

  const BossRaidBattleResult({
    required this.battle,
    required this.actionName,
    required this.bossTurnNumber,
    required this.isSpecialAttack,
    required this.totalDamage,
    required this.lifesteal,
  });
}

class BossRaidBattleService {
  static const String bossId = 'boss_raid_world_devourer';

  final Random _random;

  BossRaidBattleService({Random? random}) : _random = random ?? Random();

  /// Membuat The World Devourer sesuai statistik level Boss Raid.
  BattleCreature createBossCreature(int level) {
    final raidLevel = BossRaidData.getLevel(level);

    if (raidLevel == null) {
      throw ArgumentError.value(level, 'level', 'Invalid Boss Raid level.');
    }

    final creature = Creature(
      id: bossId,
      name: BossRaidData.bossName,
      description: BossRaidData.bossTitle,
      rarity: Rarity.celestial,
      element: BossRaidData.bossElement,
      power: 15000,
      imagePath: 'assets/images/bosses/world_devourer.png',
      baseHp: raidLevel.maxHp,
      baseAtk: raidLevel.attack,
      baseDef: raidLevel.defense,
      baseSpd: raidLevel.speed,
    );

    return BattleCreature.fromCreature(creature);
  }

  /// Memeriksa apakah giliran boss berikutnya menggunakan
  /// Essence Devourer.
  bool willUseSpecialAttack(int nextBossTurnNumber) {
    return nextBossTurnNumber > 0 &&
        nextBossTurnNumber % BossRaidData.specialAttackInterval == 0;
  }

  /// Menjalankan satu giliran The World Devourer.
  ///
  /// Giliran 1: Void Claw
  /// Giliran 2: Void Claw
  /// Giliran 3: Essence Devourer
  /// Pola berulang setiap 3 giliran boss.
  BossRaidBattleResult executeTurn({
    required BattleModel battle,
    required int bossTurnNumber,
  }) {
    if (battle.isFinished) {
      return BossRaidBattleResult(
        battle: battle,
        actionName: 'No Action',
        bossTurnNumber: bossTurnNumber,
        isSpecialAttack: false,
        totalDamage: 0,
        lifesteal: 0,
      );
    }

    final boss = battle.enemyTeam
        .where((creature) => creature.id == bossId)
        .firstOrNull;

    if (boss == null || !boss.isAlive) {
      return BossRaidBattleResult(
        battle: battle,
        actionName: 'No Action',
        bossTurnNumber: bossTurnNumber,
        isSpecialAttack: false,
        totalDamage: 0,
        lifesteal: 0,
      );
    }

    final nextBossTurn = bossTurnNumber + 1;

    if (willUseSpecialAttack(nextBossTurn)) {
      return _executeEssenceDevourer(
        battle: battle,
        boss: boss,
        bossTurnNumber: nextBossTurn,
      );
    }

    return _executeVoidClaw(
      battle: battle,
      boss: boss,
      bossTurnNumber: nextBossTurn,
    );
  }

  /// Void Claw menyerang satu anggota tim secara acak.
  BossRaidBattleResult _executeVoidClaw({
    required BattleModel battle,
    required BattleCreature boss,
    required int bossTurnNumber,
  }) {
    final targets = battle.livingPlayerTeam;

    if (targets.isEmpty) {
      return BossRaidBattleResult(
        battle: battle,
        actionName: 'No Target',
        bossTurnNumber: bossTurnNumber,
        isSpecialAttack: false,
        totalDamage: 0,
        lifesteal: 0,
      );
    }

    final target = targets[_random.nextInt(targets.length)];

    final updatedBattle = BattleService.attack(
      battle: battle,
      attackerId: boss.id,
      defenderId: target.id,
      damageMultiplier: 1.0,
    );

    final resultBattle = updatedBattle.copyWith(
      battleLogs: [
        ...updatedBattle.battleLogs,
        '[THE WORLD DEVOURER]',
        'Used ${BossRaidData.basicAttackName}!',
      ],
    );

    return BossRaidBattleResult(
      battle: resultBattle,
      actionName: BossRaidData.basicAttackName,
      bossTurnNumber: bossTurnNumber,
      isSpecialAttack: false,
      totalDamage:
          target.currentHp -
          (resultBattle.playerTeam
                  .where((creature) => creature.id == target.id)
                  .firstOrNull
                  ?.currentHp ??
              target.currentHp),
      lifesteal: 0,
    );
  }

  /// Essence Devourer menyerang seluruh anggota tim.
  ///
  /// Lifesteal = 20% damage aktual.
  /// Maksimum heal = 5% Max HP boss.
  BossRaidBattleResult _executeEssenceDevourer({
    required BattleModel battle,
    required BattleCreature boss,
    required int bossTurnNumber,
  }) {
    final targets = battle.livingPlayerTeam;

    if (targets.isEmpty) {
      return BossRaidBattleResult(
        battle: battle,
        actionName: 'No Target',
        bossTurnNumber: bossTurnNumber,
        isSpecialAttack: true,
        totalDamage: 0,
        lifesteal: 0,
      );
    }

    var updatedBattle = battle;
    var totalDamage = 0;

    final logs = <String>[
      '[THE WORLD DEVOURER]',
      'Used ${BossRaidData.specialAttackName}!',
    ];

    for (final originalTarget in targets) {
      final currentTarget = updatedBattle.playerTeam
          .where((creature) => creature.id == originalTarget.id)
          .firstOrNull;

      if (currentTarget == null || !currentTarget.isAlive) {
        continue;
      }

      final damage = BattleService.calculateDamage(
        attacker: boss,
        defender: currentTarget,
        skillMultiplier: BossRaidData.specialAttackMultiplier,
        battle: updatedBattle,
      );

      final actualDamage = damage.clamp(0, currentTarget.currentHp);

      final damagedTarget = currentTarget.copyWith(
        currentHp: (currentTarget.currentHp - actualDamage).clamp(
          0,
          currentTarget.maxHp,
        ),
        isDefending: false,
      );

      updatedBattle = _replacePlayerCreature(updatedBattle, damagedTarget);

      totalDamage += actualDamage;

      logs.add('${currentTarget.name} received $actualDamage damage.');
    }

    final maximumLifesteal = (boss.maxHp * BossRaidData.maxLifestealPercentage)
        .round();

    final calculatedLifesteal = (totalDamage * BossRaidData.lifestealPercentage)
        .round();

    final missingBossHp = boss.maxHp - boss.currentHp;

    final actualLifesteal = calculatedLifesteal
        .clamp(0, maximumLifesteal)
        .clamp(0, missingBossHp);

    if (actualLifesteal > 0) {
      final updatedBoss = boss.copyWith(
        currentHp: boss.currentHp + actualLifesteal,
      );

      updatedBattle = _replaceBossCreature(updatedBattle, updatedBoss);

      logs.add('Absorbed $actualLifesteal HP through lifesteal!');
    } else {
      logs.add('No HP restored through lifesteal.');
    }

    final finalStatus = updatedBattle.calculatedStatus;

    updatedBattle = updatedBattle.copyWith(
      status: finalStatus,
      battleLogs: [...updatedBattle.battleLogs, ...logs],
    );

    return BossRaidBattleResult(
      battle: updatedBattle,
      actionName: BossRaidData.specialAttackName,
      bossTurnNumber: bossTurnNumber,
      isSpecialAttack: true,
      totalDamage: totalDamage,
      lifesteal: actualLifesteal,
    );
  }

  BattleModel _replacePlayerCreature(
    BattleModel battle,
    BattleCreature updatedCreature,
  ) {
    return battle.copyWith(
      playerTeam: battle.playerTeam.map((creature) {
        return creature.id == updatedCreature.id ? updatedCreature : creature;
      }).toList(),
    );
  }

  BattleModel _replaceBossCreature(
    BattleModel battle,
    BattleCreature updatedBoss,
  ) {
    return battle.copyWith(
      enemyTeam: battle.enemyTeam.map((creature) {
        return creature.id == updatedBoss.id ? updatedBoss : creature;
      }).toList(),
    );
  }
}
